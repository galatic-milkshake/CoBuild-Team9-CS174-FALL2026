(() => {
    const editor = document.querySelector('[data-interest-editor]');
    const addInterestButton = document.querySelector('[data-add-interest]');

    if (!editor) {
        return;
    }

    const isSingleCard = editor.dataset.singleCard === 'true';

    // Acknowledge added and removed tags/skills. Reduced motion keeps the fade, drops the scale.
    const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
    const settleIn = (element) => {
        if (typeof element.animate !== 'function') {
            return;
        }
        element.animate(
            reduceMotion.matches
                ? [{ opacity: 0 }, { opacity: 1 }]
                : [{ opacity: 0, transform: 'scale(0.85)' }, { opacity: 1, transform: 'none' }],
            { duration: 260, easing: 'cubic-bezier(0.16, 1, 0.3, 1)' }
        );
    };
    const fadeOut = (element) => {
        if (typeof element.animate !== 'function') {
            return Promise.resolve();
        }
        return element.animate(
            reduceMotion.matches
                ? [{ opacity: 1 }, { opacity: 0 }]
                : [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'scale(0.85)' }],
            { duration: 140, easing: 'cubic-bezier(0.22, 1, 0.36, 1)', fill: 'forwards' }
        ).finished.catch(() => {});
    };

    const getCards = () => [...editor.querySelectorAll('[data-interest-card]')];

    const clearCard = (card) => {
        card.querySelectorAll('input').forEach((input) => {
            if (input.type === 'checkbox') {
                input.checked = false;
            } else if (input.type === 'hidden') {
                input.remove();
            } else {
                input.value = '';
            }
        });
        card.querySelectorAll('select').forEach((select) => {
            select.selectedIndex = 0;
        });
        card.querySelectorAll('textarea').forEach((textarea) => {
            textarea.value = '';
        });
        card.querySelector('[data-tag-list]')?.replaceChildren();
        card.querySelectorAll('[data-custom-skill-item]').forEach((skillItem) => skillItem.remove());
        card.querySelectorAll('[data-custom-skill-form]').forEach((skillForm) => {
            skillForm.hidden = true;
        });
        card.querySelectorAll('[data-toggle-custom-skill]').forEach((toggle) => {
            toggle.setAttribute('aria-expanded', 'false');
        });
    };

    const updateCardIdentity = (card, index) => {
        const previousIndex = card.dataset.cardIndex ?? '0';
        const previousPrefix = `interest_cards[${previousIndex}]`;
        const nextPrefix = `interest_cards[${index}]`;

        card.dataset.cardIndex = String(index);
        card.querySelectorAll('[name]').forEach((element) => {
            element.name = element.name.replace(previousPrefix, nextPrefix);
        });
        card.querySelectorAll('[id]').forEach((element) => {
            element.id = element.id.replace(/interest-card-\d+/g, `interest-card-${index}`);
        });
        card.querySelectorAll('[for]').forEach((element) => {
            element.htmlFor = element.htmlFor.replace(/interest-card-\d+/g, `interest-card-${index}`);
        });

        const kicker = card.querySelector('.interest-card-kicker');
        if (kicker) {
            kicker.textContent = `Interest ${String(index + 1).padStart(2, '0')}`;
        }
    };

    const renumberCards = () => {
        getCards().forEach((card, index) => updateCardIdentity(card, index));
    };

    const addTag = (card) => {
        const input = card.querySelector('[data-tag-input]');
        const tagList = card.querySelector('[data-tag-list]');
        // Keep a multi-word tag such as "latte art" as one value.
        const value = input?.value.replace(/\s+/g, ' ').trim();

        if (!input || !tagList || !value) {
            return;
        }

        const exists = [...tagList.querySelectorAll('input[type="hidden"]')]
            .some((tagInput) => tagInput.value.toLowerCase() === value.toLowerCase());
        if (exists) {
            input.value = '';
            return;
        }

        const tag = document.createElement('span');
        tag.className = 'tag tag-editable';

        const label = document.createElement('span');
        label.textContent = value;
        tag.append(label);

        const removeButton = document.createElement('button');
        removeButton.type = 'button';
        removeButton.setAttribute('data-remove-tag', '');
        removeButton.setAttribute('aria-label', `Remove tag ${value}`);
        removeButton.textContent = '×';
        tag.append(removeButton);

        const hiddenInput = document.createElement('input');
        hiddenInput.type = 'hidden';
        hiddenInput.name = `interest_cards[${card.dataset.cardIndex}][tags][]`;
        hiddenInput.value = value;
        tag.append(hiddenInput);

        tagList.append(tag);
        settleIn(tag);
        input.value = '';
    };

    const addCustomSkill = (card, addButton) => {
        const skillEditor = addButton?.closest('[data-custom-skill-editor]');
        const input = skillEditor?.querySelector('[data-custom-skill-input]');
        const skillField = skillEditor?.dataset.skillField;
        const skillGrid = skillField
            ? card.querySelector(`.choice-grid[data-skill-grid="${skillField}"]`)
            : null;
        const value = input?.value.replace(/\s+/g, ' ').trim();

        if (!card || !skillEditor || !input || !skillGrid || !skillField || !value) {
            return;
        }

        const exists = [...skillGrid.querySelectorAll('[data-skill-name]')]
            .some((skillItem) => skillItem.dataset.skillName.toLowerCase() === value.toLowerCase());
        if (exists) {
            input.value = '';
            return;
        }

        const skill = document.createElement('label');
        skill.className = 'choice custom-skill-choice';
        skill.dataset.customSkillItem = '';
        skill.dataset.skillName = value;

        const checkbox = document.createElement('input');
        checkbox.type = 'checkbox';
        checkbox.checked = true;
        checkbox.setAttribute('data-custom-skill-checkbox', '');
        skill.append(checkbox);

        const label = document.createElement('span');
        label.textContent = value;
        skill.append(label);

        const hiddenInput = document.createElement('input');
        hiddenInput.type = 'hidden';
        hiddenInput.name = `interest_cards[${card.dataset.cardIndex}][${skillField}][]`;
        hiddenInput.value = value;
        skill.append(hiddenInput);

        skillGrid.append(skill);
        settleIn(skill);
        input.value = '';

        const form = skillEditor.querySelector('[data-custom-skill-form]');
        const toggle = skillEditor.querySelector('[data-toggle-custom-skill]');
        if (form) {
            form.hidden = true;
        }
        toggle?.setAttribute('aria-expanded', 'false');
    };

    editor.addEventListener('click', (event) => {
        const addTagButton = event.target.closest('[data-add-tag]');
        if (addTagButton) {
            addTag(addTagButton.closest('[data-interest-card]'));
            return;
        }

        const toggleCustomSkillButton = event.target.closest('[data-toggle-custom-skill]');
        if (toggleCustomSkillButton) {
            const skillEditor = toggleCustomSkillButton.closest('[data-custom-skill-editor]');
            const form = skillEditor?.querySelector('[data-custom-skill-form]');
            const input = form?.querySelector('[data-custom-skill-input]');
            if (form) {
                form.hidden = !form.hidden;
                toggleCustomSkillButton.setAttribute('aria-expanded', String(!form.hidden));
                if (!form.hidden) {
                    input?.focus();
                }
            }
            return;
        }

        const addCustomSkillButton = event.target.closest('[data-add-custom-skill]');
        if (addCustomSkillButton) {
            addCustomSkill(addCustomSkillButton.closest('[data-interest-card]'), addCustomSkillButton);
            return;
        }

        // Suggestion chips add a popular tag.
        const suggestTagButton = event.target.closest('[data-suggest-tag]');
        if (suggestTagButton) {
            const card = suggestTagButton.closest('[data-interest-card]');
            const input = card?.querySelector('[data-tag-input]');
            if (input) {
                input.value = suggestTagButton.dataset.suggestTag;
                addTag(card);
            }
            return;
        }

        const removeTagButton = event.target.closest('[data-remove-tag]');
        if (removeTagButton) {
            const tag = removeTagButton.closest('.tag-editable');
            if (tag && !tag.dataset.leaving) {
                tag.dataset.leaving = 'true';
                // Drop the value now so a quick save never includes a tag that is on its way out.
                tag.querySelector('input[type="hidden"]')?.remove();
                fadeOut(tag).then(() => tag.remove());
            }
            return;
        }

        const removeInterestButton = event.target.closest('[data-remove-interest]');
        if (removeInterestButton) {
            const card = removeInterestButton.closest('[data-interest-card]');
            const cards = getCards();
            if (cards.length === 1) {
                clearCard(card);
            } else {
                card?.remove();
                renumberCards();
            }
        }
    });

    editor.addEventListener('keydown', (event) => {
        if (event.key === 'Enter' && event.target.matches('[data-tag-input]')) {
            event.preventDefault();
            addTag(event.target.closest('[data-interest-card]'));
        }
        if (event.key === 'Enter' && event.target.matches('[data-custom-skill-input]')) {
            event.preventDefault();
            const addButton = event.target.closest('[data-custom-skill-editor]')?.querySelector('[data-add-custom-skill]');
            addCustomSkill(event.target.closest('[data-interest-card]'), addButton);
        }
    });

    editor.addEventListener('change', (event) => {
        const checkbox = event.target;
        if (!(checkbox instanceof HTMLInputElement) || !checkbox.matches('[data-custom-skill-checkbox]')) {
            return;
        }

        const skillItem = checkbox.closest('[data-custom-skill-item]');
        const hiddenInput = skillItem?.querySelector('input[type="hidden"]');
        if (checkbox.checked) {
            if (!hiddenInput) {
                const skillEditor = skillItem?.closest('[data-interest-card]')?.querySelector(
                    `[data-custom-skill-editor][data-skill-field="${checkbox.closest('[data-skill-grid]')?.dataset.skillGrid}"]`
                );
                const field = skillEditor?.dataset.skillField;
                const card = skillItem?.closest('[data-interest-card]');
                if (field && card) {
                    const input = document.createElement('input');
                    input.type = 'hidden';
                    input.name = `interest_cards[${card.dataset.cardIndex}][${field}][]`;
                    input.value = skillItem.dataset.skillName ?? '';
                    skillItem.append(input);
                }
            }
        } else {
            hiddenInput?.remove();
        }
    });

    addInterestButton?.addEventListener('click', () => {
        const template = getCards()[0];
        if (!template || getCards().length >= 10) {
            return;
        }

        const card = template.cloneNode(true);
        card.dataset.cardIndex = template.dataset.cardIndex ?? '0';
        updateCardIdentity(card, getCards().length);
        clearCard(card);
        editor.append(card);
        renumberCards();
        card.querySelector('input[type="text"]')?.focus();
    });

    if (!isSingleCard) {
        renumberCards();
    }
})();
