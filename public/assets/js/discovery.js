(() => {
    const content = document.querySelector('#discovery-content');
    if (!content || !window.fetch) {
        return;
    }

    let pending;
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

            content.replaceChildren(...updated.childNodes);
            window.history.pushState(null, '', url);
            content.querySelector('#discovery-results').focus();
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
