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

    // Remove every card for this person inside scope (they can appear in several
    // carousels), then tidy what is left: counts, empty carousels and folders.
    const removeProfileCards = (scope, clickedCard, saved) => {
        const userId = clickedCard.dataset.userId;
        const cards = userId
            ? [...scope.querySelectorAll(`[data-profile-card][data-user-id="${CSS.escape(userId)}"]`)]
            : [clickedCard];
        const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

        cards.forEach((card) => {
            const leave = typeof card.animate === 'function'
                ? card.animate(
                    reduceMotion
                        ? [{ opacity: 1 }, { opacity: 0 }]
                        : [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'scale(0.96)' }],
                    // Let the "saved" or "removed" message register on the clicked card first.
                    { duration: 220, delay: card === clickedCard ? 450 : 0, easing: 'cubic-bezier(0.22, 1, 0.36, 1)', fill: 'forwards' }
                ).finished
                : Promise.resolve();

            leave.catch(() => {}).then(() => {
                const grid = card.parentElement;
                const folder = card.closest('.saved-folder');
                const searchPanel = card.closest('#discover-tab-search');
                card.remove();

                if (searchPanel) {
                    const tabCount = document.querySelector('[data-tab="search"] .discover-tab-count');
                    if (tabCount) {
                        tabCount.textContent = String(Math.max(0, Number(tabCount.textContent) - 1));
                    }
                }

                if (folder) {
                    const left = folder.querySelectorAll('[data-profile-card]').length;
                    const count = folder.querySelector('.saved-folder-count');
                    if (count) {
                        count.textContent = `${left} ${left === 1 ? 'person' : 'people'}`;
                    }
                    if (left === 0) {
                        const folders = folder.parentElement;
                        folder.remove();
                        if (folders && !folders.querySelector('.saved-folder')) {
                            const empty = document.createElement('p');
                            empty.className = 'muted';
                            empty.textContent = 'You haven’t saved any profiles yet.';
                            folders.replaceWith(empty);
                        }
                    }
                    return;
                }

                if (grid && !grid.querySelector('[data-profile-card]')) {
                    const empty = document.createElement('p');
                    empty.className = 'muted';
                    empty.textContent = saved
                        ? 'Everyone here is in your Saved profiles now.'
                        : 'You haven’t saved any profiles yet.';
                    grid.replaceWith(empty);
                } else if (grid) {
                    // Let the carousel pick its new middle card.
                    grid.dispatchEvent(new Event('scroll'));
                }
            });
        });
    };

    // "Save … for which project?" dialog on Discover. Resolves with the chosen
    // projects or groups, or null if the visitor cancels. Without the dialog
    // (other pages, or before the database migration) it resolves straight away.
    const saveGroupsDialog = document.getElementById('save-groups-dialog');
    const askForSaveGroups = (form) => new Promise((resolve) => {
        const defaultInput = form.querySelector('input[data-default-group]');
        if (defaultInput && form.dataset.defaultGroup === undefined) {
            form.dataset.defaultGroup = defaultInput.value;
        }
        const defaultGroup = form.dataset.defaultGroup || '';

        if (!saveGroupsDialog || typeof saveGroupsDialog.showModal !== 'function' || saveGroupsDialog.open) {
            resolve(defaultGroup ? [defaultGroup] : []);
            return;
        }

        const dialogForm = saveGroupsDialog.querySelector('[data-save-groups-form]');
        const list = saveGroupsDialog.querySelector('[data-save-groups-list]');
        const newPanel = saveGroupsDialog.querySelector('[data-save-groups-new]');
        const newInput = saveGroupsDialog.querySelector('[data-save-groups-input]');
        const toggle = saveGroupsDialog.querySelector('[data-save-groups-toggle]');
        const addButton = saveGroupsDialog.querySelector('[data-save-groups-add]');
        const cancelButton = saveGroupsDialog.querySelector('[data-save-groups-cancel]');
        const error = saveGroupsDialog.querySelector('[data-save-groups-error]');
        const name = form.closest('[data-profile-card]')?.querySelector('h2')?.textContent.trim();
        const boxes = () => [...list.querySelectorAll('input[data-save-group]')];
        const tidy = (value) => value.replace(/\s+/g, ' ').trim();

        saveGroupsDialog.querySelector('[data-save-groups-name]').textContent = name || 'this person';
        boxes().forEach((box) => {
            box.checked = defaultGroup !== '' && box.value === defaultGroup;
        });
        newInput.value = '';
        newPanel.hidden = boxes().length > 0;
        toggle.hidden = boxes().length === 0;
        toggle.setAttribute('aria-expanded', String(!newPanel.hidden));
        error.hidden = true;

        const showError = (message) => {
            error.textContent = message;
            error.hidden = false;
        };

        // Add the typed group as a ticked option (or tick the one that already exists).
        const addTypedGroup = () => {
            const label = tidy(newInput.value);
            if (label === '') {
                return false;
            }
            if (label.length > 100) {
                showError('Group names must be 100 characters or fewer.');
                return false;
            }
            const existing = boxes().find((box) => box.value.toLowerCase() === label.toLowerCase());
            if (existing) {
                existing.checked = true;
            } else {
                const option = document.createElement('label');
                option.className = 'save-groups-option';
                const box = document.createElement('input');
                box.type = 'checkbox';
                box.value = label;
                box.checked = true;
                box.dataset.saveGroup = '';
                const text = document.createElement('span');
                text.textContent = label;
                option.append(box, text);
                list.append(option);
            }
            newInput.value = '';
            error.hidden = true;
            return true;
        };

        const onToggle = () => {
            newPanel.hidden = !newPanel.hidden;
            toggle.setAttribute('aria-expanded', String(!newPanel.hidden));
            if (!newPanel.hidden) {
                newInput.focus();
            }
        };
        const onAdd = () => {
            addTypedGroup();
            newInput.focus();
        };
        const onKey = (event) => {
            if (event.key === 'Enter') {
                event.preventDefault();
                addTypedGroup();
            }
        };
        const finish = (result) => {
            toggle.removeEventListener('click', onToggle);
            addButton.removeEventListener('click', onAdd);
            newInput.removeEventListener('keydown', onKey);
            cancelButton.removeEventListener('click', onCancel);
            dialogForm.removeEventListener('submit', onSubmit);
            saveGroupsDialog.removeEventListener('cancel', onCancel);
            if (saveGroupsDialog.open) {
                saveGroupsDialog.close();
            }
            form.querySelector('button[type="submit"]')?.focus();
            resolve(result);
        };
        const onCancel = (event) => {
            event?.preventDefault();
            finish(null);
        };
        const onSubmit = (event) => {
            event.preventDefault();
            addTypedGroup();
            const chosen = boxes().filter((box) => box.checked).map((box) => box.value);
            if (chosen.length === 0) {
                showError('Tick at least one project, or add a new group.');
                return;
            }
            finish(chosen);
        };

        toggle.addEventListener('click', onToggle);
        addButton.addEventListener('click', onAdd);
        newInput.addEventListener('keydown', onKey);
        cancelButton.addEventListener('click', onCancel);
        dialogForm.addEventListener('submit', onSubmit);
        saveGroupsDialog.addEventListener('cancel', onCancel);

        saveGroupsDialog.showModal();
        (boxes().find((box) => box.checked) || boxes()[0] || newInput).focus();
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

            // Saving on Discover asks which projects this person is saved for.
            if (form.hasAttribute('data-ask-groups') && form.querySelector('input[name="action"]')?.value === 'save') {
                const groups = await askForSaveGroups(form);
                if (groups === null) {
                    return;
                }
                form.querySelectorAll('input[name="groups[]"]').forEach((input) => input.remove());
                groups.forEach((group) => {
                    const input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = 'groups[]';
                    input.value = group;
                    form.append(input);
                });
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

                // Discover hides people once they are saved; Saved profiles drops
                // them once they are unsaved. Either way the card leaves at once.
                const removeScope = card && (saved
                    ? form.closest('[data-remove-on-save]')
                    : form.closest('[data-remove-on-unsave]'));
                if (removeScope) {
                    removeProfileCards(removeScope, card, saved);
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
