-- Parameters: $1 conversation UUID, $2 sender account UUID,
--             $3 caller-generated request key, $4 message body.
-- The caller must bind typed parameters; no sample records are embedded.
WITH eligible_conversation AS MATERIALIZED (
    SELECT cp.conversation_id
    FROM conversation_participant AS cp
    JOIN conversation AS c
      ON c.conversation_id = cp.conversation_id
    WHERE cp.conversation_id = $1
      AND cp.account_id = $2
      AND c.archived_at IS NULL
    FOR KEY SHARE OF cp, c
)
INSERT INTO message (
    conversation_id,
    sender_account_id,
    request_key,
    body
)
SELECT
    eligible_conversation.conversation_id,
    $2,
    $3,
    $4
FROM eligible_conversation
ON CONFLICT (conversation_id, sender_account_id, request_key)
    WHERE request_key IS NOT NULL
DO UPDATE
    SET request_key = EXCLUDED.request_key
RETURNING
    message_id,
    conversation_id,
    sender_account_id,
    request_key,
    created_at;
