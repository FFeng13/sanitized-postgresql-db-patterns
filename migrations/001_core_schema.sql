-- Sanitized sample: generic collaboration schema; no production data.
BEGIN;

CREATE TABLE IF NOT EXISTS app_account (
    account_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    display_name TEXT NOT NULL
        CHECK (char_length(btrim(display_name)) BETWEEN 1 AND 120),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS workspace (
    workspace_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_account_id UUID NOT NULL
        REFERENCES app_account(account_id) ON DELETE RESTRICT,
    slug TEXT NOT NULL CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
    title TEXT NOT NULL CHECK (char_length(btrim(title)) BETWEEN 1 AND 160),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS workspace_membership (
    workspace_id UUID NOT NULL
        REFERENCES workspace(workspace_id) ON DELETE CASCADE,
    account_id UUID NOT NULL
        REFERENCES app_account(account_id) ON DELETE CASCADE,
    membership_role TEXT NOT NULL
        CHECK (membership_role IN ('owner', 'editor', 'viewer')),
    membership_state TEXT NOT NULL DEFAULT 'active'
        CHECK (membership_state IN ('active', 'invited', 'suspended')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    left_at TIMESTAMPTZ,
    PRIMARY KEY (workspace_id, account_id),
    CHECK (left_at IS NULL OR left_at >= joined_at)
);

CREATE TABLE IF NOT EXISTS conversation (
    conversation_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workspace_id UUID NOT NULL
        REFERENCES workspace(workspace_id) ON DELETE CASCADE,
    conversation_kind TEXT NOT NULL DEFAULT 'group'
        CHECK (conversation_kind IN ('direct', 'group')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS conversation_participant (
    conversation_id UUID NOT NULL
        REFERENCES conversation(conversation_id) ON DELETE CASCADE,
    account_id UUID NOT NULL
        REFERENCES app_account(account_id) ON DELETE CASCADE,
    joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    last_read_at TIMESTAMPTZ,
    PRIMARY KEY (conversation_id, account_id)
);

CREATE TABLE IF NOT EXISTS message (
    message_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    conversation_id UUID NOT NULL
        REFERENCES conversation(conversation_id) ON DELETE CASCADE,
    sender_account_id UUID NOT NULL
        REFERENCES app_account(account_id) ON DELETE RESTRICT,
    body TEXT NOT NULL CHECK (char_length(body) BETWEEN 1 AND 10000),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    edited_at TIMESTAMPTZ
);

COMMIT;
