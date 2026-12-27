-- Parameters: $1 account UUID, $2 optional cursor timestamp,
--             $3 page size, $4 optional cursor conversation UUID.
-- Supply $2 and $4 together, or leave both null for the first page.
-- Returns one recent-message row per active conversation visible to the account.
WITH participant_scope AS (
    SELECT
        cp.conversation_id,
        c.workspace_id,
        cp.last_read_at,
        c.created_at AS conversation_created_at
    FROM conversation_participant AS cp
    JOIN conversation AS c
      ON c.conversation_id = cp.conversation_id
    WHERE cp.account_id = $1
      AND c.archived_at IS NULL
),
ranked_messages AS (
    SELECT
        m.conversation_id,
        m.message_id,
        m.sender_account_id,
        m.body,
        m.created_at,
        ROW_NUMBER() OVER (
            PARTITION BY m.conversation_id
            ORDER BY m.created_at DESC, m.message_id DESC
        ) AS message_rank
    FROM message AS m
    JOIN participant_scope AS scope
      ON scope.conversation_id = m.conversation_id
),
unread_counts AS (
    SELECT
        m.conversation_id,
        COUNT(*) FILTER (
            WHERE m.sender_account_id <> $1
        ) AS unread_count
    FROM message AS m
    JOIN participant_scope AS scope
      ON scope.conversation_id = m.conversation_id
    WHERE m.created_at > COALESCE(scope.last_read_at, '-infinity'::TIMESTAMPTZ)
    GROUP BY m.conversation_id
)
SELECT
    scope.workspace_id,
    scope.conversation_id,
    latest.message_id AS latest_message_id,
    latest.body AS latest_message_body,
    latest.sender_account_id AS latest_sender_account_id,
    latest.created_at AS latest_message_at,
    COALESCE(unread.unread_count, 0) AS unread_count
FROM participant_scope AS scope
LEFT JOIN ranked_messages AS latest
  ON latest.conversation_id = scope.conversation_id
 AND latest.message_rank = 1
LEFT JOIN unread_counts AS unread
  ON unread.conversation_id = scope.conversation_id
WHERE $2::TIMESTAMPTZ IS NULL
   OR (
        COALESCE(latest.created_at, scope.conversation_created_at),
        scope.conversation_id
      ) < ($2::TIMESTAMPTZ, $4::UUID)
ORDER BY
    COALESCE(latest.created_at, scope.conversation_created_at) DESC,
    scope.conversation_id DESC
LIMIT LEAST(GREATEST($3::INTEGER, 1), 100);
