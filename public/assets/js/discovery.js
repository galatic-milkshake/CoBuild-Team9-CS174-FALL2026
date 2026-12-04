(() => {
    // Discover's results, or any other page's carousels (e.g. saved profile folders).
    const content = document.querySelector('#discovery-content, [data-carousel-root]');
    if (!content || !window.fetch) {
        return;
    }

    const clamp = (value, minimum, maximum) => Math.min(Math.max(value, minimum), maximum);
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');

    // Swap in new results with a short crossfade where View Transitions exist.
    // Only the region being replaced is named, so the rest of the page stays still.
    // Resolves once the new content is in the page.
    const swapWithTransition = (region, update) => {
        if (typeof document.startViewTransition !== 'function' || document.visibilityState !== 'visible') {
            update();
            return Promise.resolve();
        }

        region.style.viewTransitionName = 'discovery-swap';
        const transition = document.startViewTransition(update);
        transition.finished.catch(() => {}).finally(() => {
            region.style.viewTransitionName = '';
        });
        return transition.updateCallbackDone.catch(() => {});
    };

    // Glide from where the visitor is, instead of reloading at the top and jumping down.
    const scrollToElement = (element) => {
        element?.scrollIntoView({ behavior: reduceMotion.matches ? 'auto' : 'smooth', block: 'start' });
    };

    // Resolves when a smooth scroll has finished (or after a short fallback delay).
    const scrollToElementAndWait = (element) => new Promise((resolve) => {
        const top = element.getBoundingClientRect().top;
        if (reduceMotion.matches || (top >= 0 && top < window.innerHeight * 0.6)) {
            scrollToElement(element);
            resolve();
            return;
        }
        const done = () => {
            window.removeEventListener('scrollend', done);
            clearTimeout(fallback);
            resolve();
        };
        const fallback = setTimeout(done, 700);
        window.addEventListener('scrollend', done);
        scrollToElement(element);
    });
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

            let frame;

            const updateParallax = () => {
                frame = undefined;
                if (carousel.clientWidth === 0) {
                    return;
                }

                // Read the cards each time: saving or unsaving can remove some.
                const cards = [...carousel.querySelectorAll('.discovery-card')];
                if (cards.length === 0) {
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
                    // Yellow glow on the person in the middle of the carousel.
                    card.classList.toggle('is-centered', isCenterCard);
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

    // Toolbar at the top: the Area and Filters buttons each open their own panel,
    // and opening one closes the other.
    const toolbar = document.getElementById('discover-search');
    toolbar?.addEventListener('click', (event) => {
        const toggle = event.target.closest('[data-toolbar-toggle]');
        const panel = toggle && document.getElementById(toggle.getAttribute('aria-controls'));
        if (!panel) {
            return;
        }
        const opening = panel.hidden;
        toolbar.querySelectorAll('[data-toolbar-toggle]').forEach((other) => {
            const otherPanel = document.getElementById(other.getAttribute('aria-controls'));
            if (otherPanel) {
                otherPanel.hidden = true;
            }
            other.setAttribute('aria-expanded', 'false');
        });
        panel.hidden = !opening;
        toggle.setAttribute('aria-expanded', String(opening));
        if (opening) {
            panel.querySelector('select, input:not([type="hidden"])')?.focus();
        }
    });

    // Tabs: For you / Categories / Search. Switch in place and keep the URL in step,
    // so reloading or sharing the page opens the same tab.
    const tabList = document.querySelector('[data-discover-tabs]');
    const tabs = tabList ? [...tabList.querySelectorAll('[role="tab"]')] : [];
    const showTab = (tab, moveFocus) => {
        tabs.forEach((other) => {
            const selected = other === tab;
            other.setAttribute('aria-selected', String(selected));
            other.tabIndex = selected ? 0 : -1;
            const panel = document.getElementById(other.getAttribute('aria-controls'));
            if (panel) {
                panel.hidden = !selected;
            }
        });
        if (moveFocus) {
            tab.focus();
        }
        const url = new URL(window.location.href);
        url.searchParams.set('tab', tab.dataset.tab);
        url.hash = '';
        window.history.replaceState(null, '', url);
        // Carousels in a panel that was hidden need their centre card worked out again.
        parallaxSchedulers.forEach((scheduleParallax) => scheduleParallax());
    };
    tabList?.addEventListener('click', (event) => {
        const tab = event.target.closest('[role="tab"]');
        if (!tab || event.metaKey || event.ctrlKey || event.shiftKey) {
            return;
        }
        event.preventDefault();
        showTab(tab, false);
    });
    tabList?.addEventListener('keydown', (event) => {
        const index = tabs.indexOf(document.activeElement);
        if (index === -1) {
            return;
        }
        const keys = { ArrowRight: index + 1, ArrowLeft: index - 1, Home: 0, End: tabs.length - 1 };
        if (!(event.key in keys)) {
            return;
        }
        event.preventDefault();
        showTab(tabs[(keys[event.key] + tabs.length) % tabs.length], true);
    });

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

    // The Filters button next to "Results" shows or hides the filter form.
    content.addEventListener('click', (event) => {
        const toggle = event.target.closest('[data-filter-toggle]');
        if (!toggle) {
            return;
        }

        const panel = document.getElementById(toggle.getAttribute('aria-controls'));
        if (!panel) {
            return;
        }

        const opening = panel.hidden;
        panel.hidden = !opening;
        toggle.setAttribute('aria-expanded', String(opening));
        if (opening) {
            panel.querySelector('select, input:not([type="hidden"])')?.focus();
        }
    });

    // Category tiles, the red close button and "Find more in …" load in place.
    let pendingCategory;
    content.addEventListener('click', async (event) => {
        const link = event.target.closest('[data-category-link]');
        if (!link || !content.contains(link) || event.metaKey || event.ctrlKey || event.shiftKey || event.button !== 0) {
            return;
        }

        const section = content.querySelector('#discover-categories');
        if (!section) {
            return;
        }

        event.preventDefault();
        pendingCategory?.abort();
        const request = new AbortController();
        pendingCategory = request;
        const url = new URL(link.href);
        const isOpening = url.searchParams.has('category');
        const previousCategory = new URL(window.location.href).searchParams.get('category');
        section.setAttribute('aria-busy', 'true');

        try {
            const fetchUrl = new URL(url);
            fetchUrl.hash = '';
            const response = await fetch(fetchUrl, { signal: request.signal, headers: { 'X-Requested-With': 'fetch' } });
            if (!response.ok) {
                throw new Error('Could not load the category.');
            }

            const documentResponse = new DOMParser().parseFromString(await response.text(), 'text/html');
            const updated = documentResponse.querySelector('#discover-categories');
            if (!updated) {
                window.location.assign(url);
                return;
            }

            // Closing shortens the page, so glide up to the tiles first; otherwise the
            // browser would snap to the new, shorter bottom of the page.
            if (!isOpening) {
                await scrollToElementAndWait(section);
            }

            await swapWithTransition(section, () => {
                section.querySelectorAll('.profile-grid').forEach((carousel) => parallaxSchedulers.delete(carousel));
                section.replaceWith(updated);
                initInterestCarousels(updated);
            });
            window.history.pushState(null, '', url);

            // Opening a category: glide down to the people and move keyboard focus there.
            // "Find more" in the same category: stay put next to the new cards.
            // Closing: glide back to the tiles only if they are out of view.
            const results = updated.querySelector('#discover-category-results');
            const isSameCategory = isOpening && url.searchParams.get('category') === previousCategory;
            if (isSameCategory) {
                // Nothing to do: the new cards appear where the visitor already is.
            } else if (isOpening && results) {
                const heading = results.querySelector('#discover-category-results-heading');
                heading?.setAttribute('tabindex', '-1');
                heading?.focus({ preventScroll: true });
                scrollToElement(results);
            } else {
                // Return keyboard focus to the tile that was open.
                if (previousCategory && /^[a-z]+$/.test(previousCategory)) {
                    updated.querySelector('.discover-category-' + previousCategory)?.focus({ preventScroll: true });
                }
            }
        } catch (error) {
            if (!request.signal.aborted) {
                window.location.assign(url);
            }
        } finally {
            if (pendingCategory === request) {
                content.querySelector('#discover-categories')?.removeAttribute('aria-busy');
            }
        }
    });

    window.addEventListener('popstate', () => window.location.reload());
})();
