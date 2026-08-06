---
description: Add a numbered migration in database-schema, on a new branch
---

Add a database migration for: $ARGUMENTS

Repo: `~/Work/aibound/database-schema`. Work only there unless I say otherwise.

1. Branch first — never write a migration on `main`.
2. Create the files with the tool the repo README documents — **do not hand-compute
   the number**, `-seq` does it:

   `migrate create -ext sql -dir migrations -seq <snake_case_name>`

   (`golang-migrate`, installed at `~/go/bin/migrate`.) It writes both the
   `.up.sql` and `.down.sql`. Name it after the change the way the README does:
   `create_users_table`, `add_is_admin_to_users_table`.
3. Fill in **both** files. A migration without a working down is incomplete.
4. Content rules:
   - Wrap in `BEGIN;` / `COMMIT;`
   - **Plain DDL, no comments.** No `--` headers, no rationale blocks, no rollback notes. Match the existing files.
   - Schema-qualify as `public.<table>`, matching the surrounding migrations
   - Prefer `IF NOT EXISTS` / `IF EXISTS` so re-runs are safe
   - The `.down.sql` must actually reverse the `.up.sql`, in reverse dependency order
5. Show me both files before doing anything else.

Do not run the migration against any database unless I ask. If I want it verified, that's `$POC_DB` — never `$STAGING_DB`, and there is no prod tunnel configured.

Do not commit, push, or open an MR unless I ask. `/ship` handles that.
