# Database Migrations

`schema.sql` describes the **newest** database and is used to create a new one. A migration updates an **existing** database, such as the class server, to that newest version.

Each migration records itself in the `schema_migrations` table. The code lists the migrations it needs in `REQUIRED_MIGRATIONS` (`app/core/migrations.php`). If the server database is missing one, every page shows **"CoBuild is being updated"** and names the missing file, instead of crashing.

## Adding a database change

Do all four steps in the **same pull request**:

1. **Write the migration.** Create `database/migrations/NNN_short_description.sql`, using the next free number. End it by recording itself:

   ```sql
   ALTER TABLE profiles ADD COLUMN example VARCHAR(50) NULL;

   INSERT INTO schema_migrations (version) VALUES ('NNN_short_description');
   ```

   Keep each migration small. MySQL cannot undo table changes if a later statement fails.
2. **Update `schema.sql`** with the same change, and add `('NNN_short_description')` to the `schema_migrations` list at the end of the file.
3. **Add the name to `REQUIRED_MIGRATIONS`** in `app/core/migrations.php`.
4. **Run `php tests/migrations.php`.** It fails if any of the steps above is missing.

Never edit a migration after it has been run on the server. Write a new one instead.

## Checking a database

```sql
SELECT version, applied_at FROM schema_migrations ORDER BY version;
```

Compare the result with the files in this folder. Run any missing ones **in number order**.
