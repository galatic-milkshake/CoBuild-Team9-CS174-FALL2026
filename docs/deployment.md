# Deployment

The site runs at `https://robertnicholson.info/cs174/team9/public/`. Code is uploaded with FTP. The database is the instructor-provided MySQL database, managed in MySQL Workbench or the VS Code MySQL extension.

## Deploy checklist

Follow these steps **in this order** every time `main` is deployed.

1. **Check what the server database has:**

   ```sql
   SELECT version FROM schema_migrations ORDER BY version;
   ```

   If the table does not exist, the database was created before migrations were tracked. Treat every migration as missing.
2. **Run the missing migrations first,** one file at a time, in number order, from `database/migrations/`. Each one records itself in `schema_migrations`. Do this **before** uploading code. Migrations only add things, so the code already on the server keeps working.
3. **Upload the code** (`app/` and `public/`). Never overwrite the server's `app/config/config.local.php` or anything in `public/uploads/`.
4. **Smoke test the live site:** log in, then open Discover, a profile, Connections and a conversation.
   - "CoBuild is being updated": a migration is still missing. The page names the file; go back to step 2.
   - Plain "Service unavailable": the server config or database connection is wrong.
5. **Record the deploy** in the team chat: the commit hash (`git log -1 --oneline`) and the migrations you ran.

If code is uploaded before its migration, visitors see the "being updated" page instead of errors. That is the safety net, not the plan; follow the order above.

## First deploy after migration tracking was added

The server database was created before `schema_migrations` existed. Run `database/migrations/000_create_schema_migrations.sql` once before uploading the code that includes `app/core/migrations.php`.
