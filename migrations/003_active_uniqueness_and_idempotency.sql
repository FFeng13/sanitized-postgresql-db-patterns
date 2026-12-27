-- Uniqueness applies only to live workspace slugs; historical rows may remain.
-- IF NOT EXISTS makes the migration safe to retry after partial deployment.
BEGIN;

CREATE UNIQUE INDEX IF NOT EXISTS uq_workspace_live_slug
    ON workspace (lower(slug))
    WHERE deleted_at IS NULL;

ALTER TABLE message
    ADD COLUMN IF NOT EXISTS request_key TEXT;

CREATE UNIQUE INDEX IF NOT EXISTS uq_message_request_key
    ON message (conversation_id, sender_account_id, request_key)
    WHERE request_key IS NOT NULL;

COMMIT;
