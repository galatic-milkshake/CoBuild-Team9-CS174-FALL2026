(() => {
    const content = document.querySelector('#discovery-content');
    if (!content || !window.fetch) {
        return;
    }

    const clamp = (value, minimum, maximum) => Math.min(Math.max(value, minimum), maximum);
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

    // Swap in new results with a short crossfade where View Transitions exist.
    // Only the region being replaced is named, so the rest of the page stays still.
    const swapWithTransition = (region, update) => {
        if (typeof document.startViewTransition !== 'function' || document.visibilityState !== 'visible') {
            update();
            return;
        }

        region.style.viewTransitionName = 'discovery-swap';
        const transition = document.startViewTransition(update);
        transition.finished.catch(() => {}).finally(() => {
            region.style.viewTransitionName = '';
        });
        transition.updateCallbackDone.catch(() => {});
    };
    const parallaxSchedulers = new Map();

    window.addEventListener('resize', () => {
        parallaxSchedulers.forEach((scheduleParallax) => scheduleParallax());
    });

    const initInterestCarousels = (root, reset = false) => {
        if (reset) {
            parallaxSchedulers.clear();
        }
        root.querySelectorAll('.discovery-interest-section .profile-grid').forEach((carousel) => {
            if (parallaxSchedulers.has(carousel)) {
                return;
            }

            const cards = [...carousel.querySelectorAll('.discovery-card')];
            let frame;

            const updateParallax = () => {
                frame = undefined;
                if (carousel.clientWidth === 0) {
                    return;
                }

                const carouselRect = carousel.getBoundingClientRect();
                const viewportCenter = carouselRect.left + (carouselRect.width / 2);
                const halfViewport = Math.max(carouselRect.width / 2, 1);
                const distances = cards.map((card) => {
                    const cardRect = card.getBoundingClientRect();
                    const parallaxOffset = Number.parseFloat(
                        getComputedStyle(card).getPropertyValue('--parallax-x')
                    ) || 0;
                    const cardCenter = cardRect.left + (cardRect.width / 2) - parallaxOffset;
                    return cardCenter - viewportCenter;
                });
                const centerCardIndex = distances.reduce(
                    (closestIndex, distance, index) => Math.abs(distance) < Math.abs(distances[closestIndex])
                        ? index
                        : closestIndex,
                    0
                );

                cards.forEach((card, index) => {
                    const distance = clamp(distances[index] / halfViewport, -1, 1);
                    // Reduced motion: keep cards still while the carousel scrolls.
                    const parallaxOffset = reduceMotion.matches ? 0 : distance * -14;
                    const isCenterCard = index === centerCardIndex;
                    const scale = isCenterCard && !reduceMotion.matches ? 1.05 : 1;
                    card.style.setProperty('--parallax-x', `${parallaxOffset.toFixed(2)}px`);
                    card.style.setProperty('--card-scale', scale.toFixed(3));
                    card.style.setProperty('--card-z-index', isCenterCard ? '2' : '1');
                });
            };

            const scheduleParallax = () => {
                if (!frame) {
                    frame = window.requestAnimationFrame(updateParallax);
                }
            };

            carousel.addEventListener('scroll', scheduleParallax, { passive: true });
            parallaxSchedulers.set(carousel, scheduleParallax);
            carousel.closest('.discovery-interest-section')?.addEventListener('toggle', scheduleParallax);
            updateParallax();
        });
    };

    initInterestCarousels(content, true);

    let pending;
    content.addEventListener('click', async (event) => {
        const link = event.target.closest('[data-find-more]');
        if (!link || !content.contains(link)) {
            return;
        }

        event.preventDefault();
        if (link.getAttribute('aria-busy') === 'true') {
            return;
        }

        const section = link.closest('.discovery-interest-section');
        if (!section) {
            window.location.assign(link.href);
            return;
        }

        const oldCarousel = section.querySelector('.profile-grid');
        const originalLabel = link.textContent;
        link.setAttribute('aria-busy', 'true');
        link.textContent = 'Loading more…';
        section.setAttribute('aria-busy', 'true');

        try {
            const response = await fetch(link.href, { headers: { 'X-Requested-With': 'fetch' } });
            if (!response.ok) {
                throw new Error('Could not load more discovery results.');
            }

            const documentResponse = new DOMParser().parseFromString(await response.text(), 'text/html');
            const updatedSection = [...documentResponse.querySelectorAll('[data-interest-section]')]
                .find((candidate) => candidate.dataset.interestSection === section.dataset.interestSection);
            if (!updatedSection) {
                window.location.assign(link.href);
                return;
            }

            if (oldCarousel) {
                parallaxSchedulers.delete(oldCarousel);
            }
            const shell = section.closest('.discovery-interest-shell') || section;
            swapWithTransition(shell, () => {
                section.replaceWith(updatedSection);
                updatedSection.open = true;
                initInterestCarousels(updatedSection);
            });
            window.history.pushState(null, '', link.href);
        } catch (error) {
            window.location.assign(link.href);
        } finally {
            link.removeAttribute('aria-busy');
            link.textContent = originalLabel;
            section.removeAttribute('aria-busy');
        }
    });

    content.addEventListener('submit', async (event) => {
        if (event.target.id !== 'discovery-filters') {
            return;
        }

        event.preventDefault();
        pending?.abort();
        const request = new AbortController();
        pending = request;
        const url = new URL(event.target.action);
        for (const [key, value] of new FormData(event.target)) {
            if (value !== '') {
                url.searchParams.set(key, value);
            }
        }

        content.setAttribute('aria-busy', 'true');
        try {
            const response = await fetch(url, { signal: request.signal });
            if (!response.ok && response.status !== 422) {
                throw new Error('Could not load discovery results.');
            }

            const documentResponse = new DOMParser().parseFromString(await response.text(), 'text/html');
            const updated = documentResponse.querySelector('#discovery-content');
            if (!updated) {
                window.location.assign(response.url || url);
                return;
            }

            swapWithTransition(content, () => {
                content.replaceChildren(...updated.childNodes);
                initInterestCarousels(content, true);
                content.querySelector('#discovery-results')?.focus();
            });
            window.history.pushState(null, '', url);
        } catch (error) {
            if (!request.signal.aborted) {
                window.location.assign(url);
            }
        } finally {
            if (pending === request) {
                content.removeAttribute('aria-busy');
            }
        }
    });

    window.addEventListener('popstate', () => window.location.reload());
})();
