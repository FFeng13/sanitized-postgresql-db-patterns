-- Add lifecycle state without assuming that an ORM created the columns.
BEGIN;

ALTER TABLE app_account
    ADD COLUMN IF NOT EXISTS disabled_at TIMESTAMPTZ,
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

ALTER TABLE workspace
    ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;

ALTER TABLE conversation
    ADD COLUMN IF NOT EXISTS archived_at TIMESTAMPTZ;

CREATE TABLE IF NOT EXISTS audit_event (
    event_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID
        REFERENCES workspace(workspace_id) ON DELETE SET NULL,
    actor_account_id UUID
        REFERENCES app_account(account_id) ON DELETE SET NULL,
    entity_kind TEXT NOT NULL CHECK (char_length(entity_kind) BETWEEN 1 AND 80),
    entity_id UUID,
    event_kind TEXT NOT NULL CHECK (char_length(event_kind) BETWEEN 1 AND 120),
    event_payload JSONB NOT NULL DEFAULT '{}'::JSONB
        CHECK (jsonb_typeof(event_payload) = 'object'),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMIT;
