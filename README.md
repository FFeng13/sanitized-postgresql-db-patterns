# Sanitized Database Engineering Sample

**Publication:** Owner-approved public sample: [sanitized-postgresql-db-patterns](https://github.com/FFeng13/sanitized-postgresql-db-patterns).

## Disclosure

This standalone example is a sanitized reconstruction derived from database engineering work on a private enterprise project. It has been rewritten for this sample rather than copied as a verbatim export: product vocabulary, entity and column names, relationships, and explanatory details have been generalized or replaced.

The package contains schema and query structure only. It includes no production rows, personal/customer/company identifiers, credentials, connection strings, internal hostnames or domains, deployment materials, original project files, or source Git history. It is not the private project or a mirror of its source.

Because this is a reconstructed sample and does not carry the original commit history, it should be presented as an illustrative technical example—not as standalone proof that every line in this package was authored by a particular person. Authorship of the underlying private work should be verified separately against its permitted contribution records.

## What it demonstrates

- PostgreSQL relational modelling with primary keys, foreign keys, referential actions, and check constraints.
- Schema evolution through ordered migrations, including idempotent DDL.
- Partial unique indexes for active records and request-level idempotency.
- Composite, descending, partial, and GIN indexes for distinct query patterns.
- Parameterized SQL using window functions, common table expressions, filtered aggregates, and conflict handling.

## Layout

- `migrations/001_core_schema.sql` — accounts, workspaces, memberships, conversations, participants, and messages.
- `migrations/002_lifecycle_and_audit.sql` — lifecycle columns and a generic JSONB audit-event table.
- `migrations/003_active_uniqueness_and_idempotency.sql` — partial uniqueness and message request-key protection.
- `migrations/004_query_indexes.sql` — composite and GIN indexes.
- `queries/record_message_idempotently.sql` — parameterized, membership-gated message write.
- `queries/conversation_activity_feed.sql` — paginated feed with latest-message and unread-count CTEs.

## Running and reviewing

The sample targets PostgreSQL 13 or newer. Apply migrations in numeric order to an empty disposable database. Query files use PostgreSQL positional parameters (`$1`, `$2`, and so on); they are templates for a caller that supplies typed parameters, not commands with embedded values.

For `conversation_activity_feed.sql`, `$1` is an account UUID, `$2` is an optional timestamp cursor, `$3` is the page size, and `$4` is the optional conversation UUID tie-break cursor. Provide both cursor values together, or leave both null for the first page.

No migration inserts data. Review the full file list before any publication; the archive itself is not authorization to publish.
