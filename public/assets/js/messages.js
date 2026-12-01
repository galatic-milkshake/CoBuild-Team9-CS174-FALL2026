// Periodically retrieves new conversation messages.

document.addEventListener('DOMContentLoaded', () => {
    const conversationCard = document.querySelector('.conversation-card');

    if (!conversationCard) {
        return;
    }

    const conversationId = conversationCard.dataset.conversationId;

    if (!conversationId) {
        return;
    }

    async function loadMessages() {
        try {
            const response = await fetch(
                `api/messages.php?conversation_id=${encodeURIComponent(conversationId)}`,
                {
                    method: 'GET',
                    headers: {
                        'Accept': 'application/json'
                    },
                    cache: 'no-store'
                }
            );

            if (!response.ok) {
                return;
            }

            const data = await response.json();

            if (!Array.isArray(data.messages)) {
                return;
            }

            let messageList = conversationCard.querySelector('.message-list');
            const emptyMessage = conversationCard.querySelector('.muted');

            if (!messageList) {
                messageList = document.createElement('ol');
                messageList.className = 'message-list';

                const heading = conversationCard.querySelector('#messages-heading');
                heading.insertAdjacentElement('afterend', messageList);

                if (emptyMessage) {
                    emptyMessage.remove();
                }
            }

            messageList.innerHTML = '';

            data.messages.forEach((message) => {
                const item = document.createElement('li');
                item.className = message.is_mine
                    ? 'message message-mine'
                    : 'message message-theirs';

                const body = document.createElement('p');
                body.className = 'message-body';
                body.textContent = message.body;

                const time = document.createElement('time');
                time.dateTime = message.created_at;
                time.textContent = message.created_at;

                item.append(body, time);
                messageList.appendChild(item);
            });
        } catch (error) {
            console.error('Unable to refresh messages.', error);
        }
    }

    setInterval(loadMessages, 5000);
});