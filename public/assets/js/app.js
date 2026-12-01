(() => {
    const navToggle = document.querySelector('.nav-toggle');
    const navLinks = document.querySelector('#primary-navigation');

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

    document.querySelectorAll('form[data-async-form="save-profile"]').forEach((form) => {
        form.addEventListener('submit', async (event) => {
            if (!window.fetch) {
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
                const response = await fetch(form.action, {
                    method: form.method || 'POST',
                    body: new FormData(form),
                    credentials: 'same-origin',
                    headers: { Accept: 'application/json' }
                });

                const contentType = response.headers.get('content-type') || '';
                if (!contentType.includes('application/json')) {
                    const responseUrl = new URL(response.url || form.action, window.location.href);
                    if (responseUrl.pathname.endsWith('/login.php')) {
                        throw new Error('Your session has expired. Please log in again.');
                    }

                    window.location.assign(responseUrl.href);
                    return;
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
                    window.setTimeout(() => {
                        const grid = card.parentElement;
                        card.remove();

                        if (grid && !grid.querySelector('[data-profile-card]')) {
                            const empty = document.createElement('p');
                            empty.className = 'muted';
                            empty.textContent = 'You have not saved any profiles yet.';
                            grid.replaceWith(empty);
                        }
                    }, 250);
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
    });
})();
