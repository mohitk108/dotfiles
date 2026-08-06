---
description: Run an ad-hoc read-only query against the POC database
---

Answer this from the POC database: $ARGUMENTS

**Target `$POC_DB` only.** Never `$STAGING_DB`. There is no prod tunnel configured — if the question needs prod, say so and stop.

Requires the IAP tunnel up on localhost:5433. Check first with `nc -z -G 1 localhost 5433`; if it isn't listening, tell me to run `all-db-up` and stop. Do not emit a raw psql connection error.

1. Work out the schema before writing the query — `\d <table>` or a query against `information_schema.columns`. Don't guess column names.
2. Show me the SQL, then run it:
   `psql "$POC_DB" -P pager=off -c '<sql>'`
   Add `-x` for wide single-row results.
3. **Read-only by default.** `SELECT` and `EXPLAIN` only. If answering needs `INSERT`/`UPDATE`/`DELETE`/`TRUNCATE`/`ALTER`/`DROP`/`CREATE`, show me the statement and stop — I'll tell you to run it. Never infer write permission from the phrasing of my question.
4. `LIMIT 100` unless I asked for a full set or an aggregate. Say when you've truncated.
5. Report the row count with the result.

Don't create a migration for this. `database-schema` is for prod/staging schema changes, not for exploring data.
