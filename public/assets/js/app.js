(() => {
    const siteHeader = document.querySelector('[data-site-header]');
    const navToggle = document.querySelector('.nav-toggle');
    const navLinks = document.querySelector('#primary-navigation');

    const updateHeaderState = () => {
        siteHeader?.classList.toggle('is-scrolled', window.scrollY > 12);
    };

    updateHeaderState();
    window.addEventListener('scroll', updateHeaderState, { passive: true });

    if (navToggle && navLinks) {
        const closeMenu = () => {
            navToggle.setAttribute('aria-expanded', 'false');
            navLinks.classList.remove('is-open');
        };

        navToggle.addEventListener('click', () => {
            const isOpen = navToggle.getAttribute('aria-expanded') === 'true';
            navToggle.setAttribute('aria-expanded', String(!isOpen));
            navLinks.classList.toggle('is-open', !isOpen);
        });

        navLinks.querySelectorAll('a').forEach((link) => {
            link.addEventListener('click', closeMenu);
        });

        document.addEventListener('keydown', (event) => {
            if (event.key === 'Escape') {
                closeMenu();
                navToggle.focus();
            }
        });
    }

    // Forms with data-confirm ask before submitting, e.g. deleting an interest.
    document.addEventListener('submit', (event) => {
        const form = event.target instanceof HTMLFormElement ? event.target : null;
        const message = form?.dataset.confirm;
        if (message && !window.confirm(message)) {
            event.preventDefault();
        }
    });

    // Profile photo field: preview the chosen image and catch obvious problems
    // before upload. The server checks everything again.
    document.querySelectorAll('[data-photo-input]').forEach((input) => {
        const field = input.closest('[data-photo-field]');
        const preview = field?.querySelector('[data-photo-preview]');
        const error = field?.querySelector('[data-photo-error]');
        const originalPreview = preview?.innerHTML ?? '';
        let previewUrl = null;

        const showError = (message) => {
            if (error) {
                error.textContent = message;
                error.hidden = message === '';
            }
        };

        input.addEventListener('change', () => {
            const file = input.files?.[0];
            if (previewUrl) {
                URL.revokeObjectURL(previewUrl);
                previewUrl = null;
            }
            showError('');
            if (preview) {
                preview.innerHTML = originalPreview;
            }
            if (!file) {
                return;
            }

            if (!['image/jpeg', 'image/png', 'image/webp'].includes(file.type)) {
                input.value = '';
                showError('Please choose a JPG, PNG or WebP image.');
                return;
            }
            if (file.size > Number(input.dataset.maxBytes || 0)) {
                input.value = '';
                showError('Your photo must be 2 MB or smaller.');
                return;
            }

            if (preview) {
                previewUrl = URL.createObjectURL(file);
                const image = document.createElement('img');
                image.className = 'avatar avatar-xl';
                image.alt = '';
                image.src = previewUrl;
                preview.replaceChildren(image);
            }
        });
    });

    let activeProfileModal = null;
    let activeProfileModalTrigger = null;

    const closeProfileModal = () => {
        if (!activeProfileModal) {
            return;
        }

        activeProfileModal.close();
        activeProfileModal = null;
        activeProfileModalTrigger?.focus();
        activeProfileModalTrigger = null;
    };

    document.addEventListener('click', (event) => {
        const targetElement = event.target instanceof Element ? event.target : null;
        const trigger = targetElement?.closest('[data-profile-modal-trigger]');
        if (trigger) {
            const target = trigger.getAttribute('data-modal-target');
            const dialog = target ? document.querySelector(target) : null;
            if (typeof HTMLDialogElement === 'undefined'
                || !(dialog instanceof HTMLDialogElement)
                || typeof dialog.showModal !== 'function') {
                return;
            }

            event.preventDefault();
            // Start the modal a quarter of the way toward the card that opened it,
            // so the profile reads as coming out of that card (and returns there on close).
            const origin = (trigger.closest('.card') || trigger).getBoundingClientRect();
            const fromX = ((origin.left + origin.width / 2) - window.innerWidth / 2) * 0.25;
            const fromY = ((origin.top + origin.height / 2) - window.innerHeight / 2) * 0.25;
            dialog.style.setProperty('--modal-from-x', `${Math.round(fromX)}px`);
            dialog.style.setProperty('--modal-from-y', `${Math.round(fromY)}px`);
            activeProfileModal = dialog;
            activeProfileModalTrigger = trigger;
            dialog.showModal();
            dialog.querySelector('[data-profile-modal-close]')?.focus();
            return;
        }

        if (targetElement?.closest('[data-profile-modal-close]')) {
            closeProfileModal();
            return;
        }

        if (activeProfileModal && event.target === activeProfileModal) {
            closeProfileModal();
        }
    });

    document.addEventListener('keydown', (event) => {
        if (event.key === 'Escape' && activeProfileModal) {
            event.preventDefault();
            closeProfileModal();
        }
    });

    // Filtered results replace the cards, so listen on a stable ancestor.
    if (window.fetch) {
        document.addEventListener('submit', async (event) => {
            const form = event.target;
            if (!(form instanceof HTMLFormElement) || !form.matches('[data-async-form="save-profile"]')) {
                return;
            }

            event.preventDefault();

            if (form.dataset.pending === 'true') {
                return;
            }

            const button = form.querySelector('button[type="submit"]');
            const actionInput = form.querySelector('input[name="action"]');
            const status = form.querySelector('[data-async-status]');
            const card = form.closest('[data-profile-card]');
            const originalButtonText = button?.textContent ?? '';

            form.dataset.pending = 'true';
            form.setAttribute('aria-busy', 'true');
            if (button) {
                button.disabled = true;
                button.textContent = 'Saving...';
            }
            if (status) {
                status.className = 'async-status async-status-busy';
                status.textContent = 'Updating...';
            }

            try {
                // The hidden save/unsave input named "action" shadows form.action.
                const response = await fetch(form.getAttribute('action'), {
                    method: form.method || 'POST',
                    body: new FormData(form),
                    credentials: 'same-origin',
                    headers: { Accept: 'application/json' }
                });

                const contentType = response.headers.get('content-type') || '';
                if (!contentType.includes('application/json')) {
                    const destination = new URL(response.url);
                    if (response.status === 401 || destination.pathname.endsWith('/login.php')) {
                        throw new Error('Your session has expired. Please log in again.');
                    }
                    if (response.status === 403) {
                        throw new Error('Could not verify this form. Refresh the page and try again.');
                    }
                    // A server using the HTML response can redirect back to this list.
                    if (response.ok && response.redirected && destination.origin === location.origin
                        && destination.pathname === location.pathname) {
                        window.location.assign(destination.href);
                        return;
                    }
                    throw new Error('Could not confirm the update. Refresh the page to check your saved profiles.');
                }

                const result = await response.json();

                if (!response.ok || !result.ok) {
                    throw new Error(result.message || 'Could not update saved profiles.');
                }

                const saved = result.saved === true;
                if (actionInput) {
                    actionInput.value = saved ? 'unsave' : 'save';
                }
                if (button) {
                    button.textContent = saved ? 'Unsave' : 'Save';
                    button.setAttribute(
                        'aria-label',
                        `${saved ? 'Unsave' : 'Save'} ${card?.querySelector('h2')?.textContent.trim() || 'profile'}`
                    );
                }
                card?.setAttribute('data-saved', String(saved));

                if (status) {
                    status.className = 'async-status async-status-success';
                    status.textContent = result.message;
                }

                if (!saved && window.location.pathname.endsWith('/saved.php') && card) {
                    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
                    const leave = typeof card.animate === 'function'
                        ? card.animate(
                            reduceMotion
                                ? [{ opacity: 1 }, { opacity: 0 }]
                                : [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'scale(0.96)' }],
                            { duration: 220, delay: 450, easing: 'cubic-bezier(0.22, 1, 0.36, 1)', fill: 'forwards' }
                        ).finished
                        : Promise.resolve();
                    // Let the "removed" message register before the card leaves.
                    leave.catch(() => {}).then(() => {
                        const grid = card.parentElement;
                        card.remove();

                        if (grid && !grid.querySelector('[data-profile-card]')) {
                            const empty = document.createElement('p');
                            empty.className = 'muted';
                            empty.textContent = 'You have not saved any profiles yet.';
                            grid.replaceWith(empty);
                        }
                    });
                }
            } catch (error) {
                if (status) {
                    status.className = 'async-status async-status-error';
                    status.textContent = error instanceof Error
                        ? error.message
                        : 'Could not update saved profiles.';
                }
                if (button) {
                    button.textContent = originalButtonText;
                }
            } finally {
                form.dataset.pending = 'false';
                form.removeAttribute('aria-busy');
                if (button) {
                    button.disabled = false;
                }
            }
        });
    }
})();
