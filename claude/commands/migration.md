---
description: Add a numbered migration in database-schema, on a new branch
---

Add a database migration for: $ARGUMENTS

Repo: `~/Work/aibound/database-schema`. Work only there unless I say otherwise.

1. Branch first — never write a migration on `main`.
2. Find the highest existing number: `ls migrations/*.up.sql | sed 's/.*\/0*\([0-9]*\)_.*/\1/' | sort -n | tail -1`. Use the next integer, zero-padded to 6 digits.
3. Create **both** files: `migrations/<NNNNNN>_<snake_case_name>.up.sql` and the matching `.down.sql`. A migration without a working down is incomplete.
4. Content rules:
   - Wrap in `BEGIN;` / `COMMIT;`
   - **Plain DDL, no comments.** No `--` headers, no rationale blocks, no rollback notes. Match the existing files.
   - Schema-qualify as `public.<table>`, matching the surrounding migrations
   - Prefer `IF NOT EXISTS` / `IF EXISTS` so re-runs are safe
   - The `.down.sql` must actually reverse the `.up.sql`, in reverse dependency order
5. Show me both files before doing anything else.

Do not run the migration against any database unless I ask. If I want it verified, that's `$POC_DB` — never `$STAGING_DB`, and there is no prod tunnel configured.

Do not commit, push, or open an MR unless I ask. `/ship` handles that.
