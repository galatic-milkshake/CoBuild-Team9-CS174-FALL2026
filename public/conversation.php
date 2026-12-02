<?php
declare(strict_types=1);

// Displays a conversation and message form for accepted connections only.
require_once __DIR__ . '/../app/bootstrap.php';
require_once __DIR__ . '/../app/repositories/connection_repository.php';
require_once __DIR__ . '/../app/repositories/message_repository.php';
require_once __DIR__ . '/../app/services/connection_service.php';
require_once __DIR__ . '/../app/services/profile_photo_service.php';

$userId = require_login();
$requestedUserValue = $_GET['user_id'] ?? '';
$requestedConversationValue = $_GET['id'] ?? '';

$conversationId = is_string($requestedConversationValue) && ctype_digit($requestedConversationValue)
    ? (int) $requestedConversationValue
    : 0;

$requestedUserId = is_string($requestedUserValue) && ctype_digit($requestedUserValue)
    ? (int) $requestedUserValue
    : 0;

if ($requestedUserId > 0) {
    try {
        $conversationId = get_or_create_connected_conversation(
            $pdo,
            $userId,
            $requestedUserId
        );

        redirect_to('conversation.php?id=' . $conversationId);
    } catch (DomainException | InvalidArgumentException $exception) {
        set_flash_message('error', $exception->getMessage());
        redirect_to('connections.php');
    }
}

$conversation = $conversationId > 0
    ? find_conversation_for_user($pdo, $conversationId, $userId)
    : null;

if (
    $conversation === null
    || !are_connected($pdo, $userId, (int) $conversation['other_user_id'])
) {
    http_response_code(404);
    $pageTitle = 'Conversation not found';

    require __DIR__ . '/../app/views/partials/header.php';
    ?>
    <section class="card" aria-labelledby="conversation-not-found-heading">
        <h1 id="conversation-not-found-heading">Conversation not found</h1>
        <p>This conversation is unavailable or you are not an accepted connection participant.</p>
        <a
            class="button button-secondary"
            href="<?= e(app_url('connections.php')) ?>"
        >
            Back to connections
        </a>
    </section>
    <?php
    require __DIR__ . '/../app/views/partials/footer.php';
    exit;
}

mark_conversation_messages_read($pdo, $conversationId, $userId);

$messages = list_conversation_messages($pdo, $conversationId);

$pageTitle = 'Conversation with ' . (string) $conversation['other_user_name'];

require __DIR__ . '/../app/views/partials/header.php';
?>

<div class="page-header">
    <div class="identity">
        <?= profile_avatar($conversation['other_user_photo'], (string) $conversation['other_user_name'], 'md') ?>
        <h1>Conversation with <?= e($conversation['other_user_name']) ?></h1>
    </div>

    <a
        class="button button-secondary"
        href="<?= e(app_url('connections.php')) ?>"
    >
        Back to connections
    </a>
</div>

<section
    class="card conversation-card"
    aria-labelledby="messages-heading"
    data-conversation-id="<?= (int) $conversation['id'] ?>"
>
    <h2 id="messages-heading">Messages</h2>

    <?php if ($messages === []): ?>
        <p class="muted">No messages yet. Start the conversation below.</p>
    <?php else: ?>
        <ol class="message-list">
            <?php foreach ($messages as $message): ?>
                <?php $isMine = (int) $message['sender_user_id'] === $userId; ?>

                <li class="message <?= $isMine ? 'message-mine' : 'message-theirs' ?>">
                    <p class="message-body"><?= e($message['body']) ?></p>

                    <time datetime="<?= e((string) $message['created_at']) ?>">
                        <?= e((string) $message['created_at']) ?>
                    </time>
                </li>
            <?php endforeach; ?>
        </ol>
    <?php endif; ?>

    <form
        class="form conversation-form"
        action="<?= e(app_url('actions/send-message.php')) ?>"
        method="post"
    >
        <input
            type="hidden"
            name="csrf_token"
            value="<?= e(csrf_token()) ?>"
        >

        <input
            type="hidden"
            name="conversation_id"
            value="<?= (int) $conversation['id'] ?>"
        >

        <div class="field">
            <label for="message-body">Write a message</label>
            <textarea
                id="message-body"
                name="body"
                maxlength="5000"
                required
            ></textarea>
        </div>

        <div class="form-actions">
            <button class="button" type="submit">Send message</button>
        </div>
    </form>
</section>

<?php $pageScripts = ['assets/js/messages.js']; ?>
<?php require __DIR__ . '/../app/views/partials/footer.php'; ?>