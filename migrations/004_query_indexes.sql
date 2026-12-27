BEGIN;

-- Timeline pagination with a deterministic tie-breaker.
CREATE INDEX IF NOT EXISTS ix_message_conversation_timeline
    ON message (conversation_id, created_at DESC, message_id DESC);

-- Reverse lookup from an account to its conversations.
CREATE INDEX IF NOT EXISTS ix_participant_account_conversation
    ON conversation_participant (account_id, conversation_id);

-- Ignore inactive memberships in the common account-to-workspace lookup.
CREATE INDEX IF NOT EXISTS ix_membership_active_account
    ON workspace_membership (account_id, workspace_id)
    WHERE membership_state = 'active' AND left_at IS NULL;

CREATE INDEX IF NOT EXISTS ix_workspace_owner_live_created
    ON workspace (owner_account_id, created_at DESC)
    WHERE deleted_at IS NULL;

CREATE INDEX IF NOT EXISTS ix_audit_event_workspace_created
    ON audit_event (workspace_id, created_at DESC);

-- Supports containment and key-path searches over structured audit attributes.
CREATE INDEX IF NOT EXISTS ix_audit_event_payload_gin
    ON audit_event USING GIN (event_payload jsonb_path_ops);

COMMIT;
