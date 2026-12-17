# Importing Pagila into Neon PostgreSQL using psql — Complete Theory and Step-by-Step Guide

This guide covers the entire workflow: preparing the schema, connecting to Neon from Windows PowerShell, importing schema and data, and verifying the results in pgAdmin. It explains the commands, options, prompts, and SQL concepts along the way.

**Your current import is already complete. Do not rerun these imports on `Neon_Pagila`.** For a future import, use a fresh empty target database or branch. Reimporting can cause duplicate objects or records.

## 1. Understand the workflow

| File | Purpose |
|---|---|
| `pagila-schema.sql` | Creates tables, relationships, indexes, functions and other objects. Use the actual downloaded filename if different. |
| `pagila-data.sql` | Loads the actual records into the existing objects. |
| `pagila-schema-neon.sql` | Our edited copy of the schema, prepared for Neon. |

Think of a retail business: the schema creates the structure of the customer and payment tables; the data file fills them with records. **Create the structure first, then load the records.**

```text
SQL files on your computer (schema + data)
                 |
                 v
PowerShell launches psql
                 |
                 v
psql reads the files and sends commands to PostgreSQL
                 |
                 v
Neon PostgreSQL creates objects and stores rows
                 |
                 v
pgAdmin lets you inspect and query the database
```

### What is psql?

`psql` is PostgreSQL's command-line client. It connects to a PostgreSQL server, runs SQL, and executes SQL files.

- PostgreSQL is the database system that stores and processes data.
- Neon hosts PostgreSQL in the cloud.
- pgAdmin is a graphical interface for working with PostgreSQL.
- PowerShell is the Windows terminal shell used to launch commands.
- psql is the program that connects to Neon and executes the SQL file.

Use pgAdmin for everyday analysis and psql for importing plain SQL dumps.

## 2. Check that psql is installed

Open PowerShell and run:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" --version
```

Example output:

```text
psql (PostgreSQL) 18.x
```

### Explain each part

| Part | Meaning |
|---|---|
| `&` | PowerShell call operator: executes the program at the quoted path. |
| `"C:\Program Files\PostgreSQL\18\bin\psql.exe"` | Full executable path. Quotes protect spaces in the path. |
| `--version` | Prints the client version and exits without connecting to Neon. |

Earlier Windows reported that `psql` was not recognized. This usually means its directory is not on the Windows `PATH` environment variable. Using the full executable path avoids changing PATH. Another copy may exist in pgAdmin's runtime, but we used the PostgreSQL 18 executable above.

## 3. Open the folder containing the SQL files

In File Explorer (`Win + E`), navigate to the dataset folder, click the address bar, type `powershell`, and press Enter. PowerShell opens in that folder.

Our folder was:

```text
D:\Pagila_business_analysis\dataset
```

Alternatively, from an existing PowerShell window:

```powershell
cd "D:\Pagila_business_analysis\dataset"
pwd
dir
```

`cd` means change directory. `pwd` shows the current directory. `dir` lists files and folders.

Check specific files:

```powershell
dir pagila-schema-neon.sql
dir pagila-data.sql
```

### Why does the directory matter?

In `-f ".\pagila-data.sql"`, `.` refers to the current directory and `\` separates the filename. If PowerShell is in another folder, the file may not be found even though it exists elsewhere.

An absolute path also works:

```powershell
-f "D:\Pagila_business_analysis\dataset\pagila-data.sql"
```

This is an option fragment to use with the full psql command, not a standalone PowerShell command.

## 4. Prepare the Neon destination

1. Open the Neon dashboard and your project.
2. Select the branch intended for import. We used `pagila_import`.
3. Open Connect and select the correct database and role.
4. Choose the direct connection rather than the pooled connection for this import.
5. Note the host, database name and role name.

| Setting | Example from our setup |
|---|---|
| Branch | `pagila_import` |
| Database | `neondb` |
| Role | `neondb_owner` |
| Host | Copy the direct host from Neon Connect |
| SSL | Required |

A direct Neon host generally does not contain `-pooler`. The branch name is not the database name: the endpoint identifies the branch, while `dbname=neondb` selects the database within it. Never share your password or a full connection string containing it.

### Optional connection check

In pgAdmin, on the target database:

```sql
SELECT
    current_database() AS database_name,
    current_user AS role_name,
    version() AS postgres_version;
```

This confirms the database and role, not the Neon branch by itself. Check the endpoint in the Neon dashboard and pgAdmin server connection settings to confirm the branch.

## 5. Prepare the schema file

Keep the original unchanged. Make a copy first, using the actual original filename if it differs:

```powershell
Copy-Item ".\pagila-schema.sql" ".\pagila-schema-neon.sql"
```

`Copy-Item` copies a file. The first path is the source and the second is the destination. Open the copy in a text editor. Some downloads may use a slightly different filename, such as `pagil-schema.sql`; check `dir` rather than guessing.

### A. Handle ownership statements

A dump may contain:

```sql
ALTER TABLE public.customer OWNER TO postgres;
```

This transfers ownership of the table to the PostgreSQL role `postgres`. On a managed service such as Neon, that role may not exist or your login may not be allowed to transfer ownership to it.

Remove the **entire ownership statement** in the copy. Do not remove only `OWNER TO postgres;`, which would leave invalid SQL:

```sql
ALTER TABLE public.customer
```

Objects normally belong to the role that creates them. A database named `neondb` does not imply a role named `neondb` exists. Using `OWNER TO neondb` would fail unless that role exists and you have permission to transfer ownership. `neondb_owner` is a role in our setup, but transferring ownership is unnecessary for this import.

Search for remaining ownership statements:

```powershell
Select-String -Path ".\pagila-schema-neon.sql" -Pattern "OWNER TO"
```

This searches the file and displays matching lines; it does not modify anything.

In an editor with regex replacement, the following matches single-line ALTER statements ending in `OWNER TO postgres;`:

```text
(?im)^[ \t]*ALTER[^\r\n]*\bOWNER TO postgres;[ \t]*\r?$
```

Review the matches before replacing with an empty string in the **copy only**. Inspect multiline statements separately. Do not remove unrelated ALTER statements: they may define constraints or other necessary objects. If a previous replacement left incomplete ALTER statements, start again from the original copy rather than guessing how to repair them.

### B. Review schema permissions

In our file we commented out:

```sql
-- REVOKE USAGE ON SCHEMA public FROM PUBLIC;
-- GRANT ALL ON SCHEMA public TO PUBLIC;
```

`--` starts a SQL comment; PostgreSQL ignores the rest of that line. These statements change permissions for `PUBLIC`, which represents all roles. They are not needed for this import, and changing them may be inappropriate or fail depending on destination permissions. Review other permission statements if the dump contains them.

### C. Check extensions

Our schema contained:

```sql
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;
```

This requests installation of the vector extension in `public` if it is not already installed. We left it in place because the schema included it and it was available in the Neon environment. If installation fails, read the error and check dependencies before removing it; other objects may use vector types or functions.

## 6. Import the schema

Replace `YOUR_DIRECT_HOST` with the direct host from Neon Connect. Adjust the database and role if needed. Run in PowerShell from the dataset folder:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" "host=YOUR_DIRECT_HOST dbname=neondb user=neondb_owner sslmode=require" -W -v ON_ERROR_STOP=1 --single-transaction -f ".\pagila-schema-neon.sql"
```

### Explain every part

| Command part | Purpose |
|---|---|
| `&` | PowerShell call operator. |
| Quoted executable path | Starts the PostgreSQL command-line client. |
| `"host=... dbname=... user=... sslmode=require"` | Connection settings passed to psql. |
| `host=YOUR_DIRECT_HOST` | Identifies the Neon endpoint. |
| `dbname=neondb` | Selects the database. |
| `user=neondb_owner` | Selects the PostgreSQL login role. |
| `sslmode=require` | Requires an encrypted connection. |
| `-W` | Prompts for the database password before connecting. |
| `-v ON_ERROR_STOP=1` | Sets a psql variable to stop script execution on an SQL error. |
| `--single-transaction` | Wraps compatible script execution in one transaction. |
| `-f` | Reads commands from the specified file. |
| `".\pagila-schema-neon.sql"` | The file to execute. |

### What happens at the password prompt?

You may see:

```text
Password for user neondb_owner:
```

Type your Neon password and press Enter. The terminal may show no characters while typing; this is normal. Do not paste the password into chat.

### What does successful output look like?

You may see:

```text
CREATE EXTENSION
CREATE TABLE
CREATE SEQUENCE
CREATE FUNCTION
ALTER TABLE
CREATE INDEX
```

These are status messages for individual statements. Let the command finish. When the PowerShell prompt returns, check that no `ERROR` appeared. A prompt such as `PS D:\Pagila_business_analysis\dataset>` means PowerShell is ready for another command, not by itself proof of success.

### Why use a transaction?

Imagine a schema with 100 statements. If statement 80 fails, you may not want the first 79 changes to remain. With `--single-transaction` and `ON_ERROR_STOP=1`, psql rolls back a compatible script on failure. Scripts containing their own transaction controls or commands that cannot run in a transaction need a different approach.

Think of a bank transfer: subtracting money from one account and adding it to another should happen together, not halfway.

## 7. Verify that the schema exists

In pgAdmin open **Neon_Pagila → neondb → Query Tool** and run:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

Expect tables such as:

```text
actor
address
category
city
country
customer
film
rental
payment
```

### Why are there many payment tables?

Pagila uses partitioning for payment data. The parent `payment` table can have child partitions holding subsets of rows, often by date. Names such as `payment_p2022_01` and `payment_p2022_02` suggest monthly partitions, but inspect the actual bounds rather than assuming dates from names.

Think of `payment` as a filing cabinet and partitions as drawers. Query the parent; PostgreSQL includes the relevant partitions automatically. For example:

```sql
SELECT *
FROM public.payment
WHERE payment_date >= '2022-02-01'
  AND payment_date < '2022-03-01';
```

PostgreSQL can skip partitions outside the date range. This is called partition pruning. Do not delete the child tables because they look unfamiliar.

Inspect actual parent-child relationships:

```sql
SELECT
    parent.relname AS parent_table,
    child.relname AS partition_table
FROM pg_inherits AS i
JOIN pg_class AS parent ON parent.oid = i.inhparent
JOIN pg_class AS child ON child.oid = i.inhrelid
WHERE parent.oid = 'public.payment'::regclass
ORDER BY child.relname;
```

`pg_inherits` records parent-child relationships; `pg_class` identifies database relations. The `regclass` cast resolves the named parent to its object identifier. Querying the parent includes its partitions.

## 8. Check the data file format

Before loading, we checked whether the file used COPY or INSERT. In PowerShell:

```powershell
Select-String -Path ".\pagila-data.sql" -Pattern '^\s*(COPY|INSERT\s+INTO)\b' | Select-Object -First 5 LineNumber, Line
```

### Break down the command

| Part | Meaning |
|---|---|
| `Select-String` | Searches text in a file. |
| `-Path ".\pagila-data.sql"` | Specifies the file to search. |
| `-Pattern` | Supplies the regular expression. |
| `^` | Beginning of a line. |
| `\s*` | Zero or more whitespace characters. |
| `(COPY\|INSERT\s+INTO)` | Matches COPY or INSERT INTO; the pipe inside the quoted regex means OR. |
| `\s+` | One or more whitespace characters. |
| `\b` | Word boundary. |
| `\|` between commands | PowerShell pipeline: passes output to the next command. |
| `Select-Object -First 5` | Keeps the first five matches. |
| `LineNumber, Line` | Displays the line number and matching text. |

The actual pipeline character outside quotes is `|`; the backslash shown in the table only escapes Markdown's table separator. Inside the quoted regex, `|` means OR.

Our file showed COPY statements at lines 24, 232, 349, 957 and 1968, for actor, country, city, address and category respectively. For example:

```sql
COPY public.actor (actor_id, first_name, last_name, last_update)
FROM stdin;
```

### What does COPY FROM stdin mean?

COPY is PostgreSQL's bulk data-loading command. In a plain SQL dump, `FROM stdin` tells the client to supply the following data rows to PostgreSQL. A simplified example (fields separated by tabs):

```sql
COPY public.category (category_id, name) FROM stdin;
1	Action
2	Comedy
\.
```

The actual text-format dump normally uses tabs between fields. `\.` marks the end of the COPY section in this psql script. You do not need to convert rows to individual INSERT statements. INSERT-based dumps also work with psql.

## 9. Import the data

Only after the schema succeeds, use the same connection settings in PowerShell:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" "host=YOUR_DIRECT_HOST dbname=neondb user=neondb_owner sslmode=require" -W -v ON_ERROR_STOP=1 --single-transaction -f ".\pagila-data.sql"
```

The main difference from the schema command is `-f ".\pagila-data.sql"`: this loads records instead of creating tables.

You may see:

```text
COPY 200
COPY 109
COPY 600
```

`COPY 200` means that particular COPY operation processed 200 rows. With the single-transaction option the overall import still needs to finish successfully to commit. Do not close PowerShell while the import is running. If an SQL error occurs, the script stops and the transaction rolls back for a compatible script. Do not run the data import twice on a populated database: it may cause duplicate-key errors or duplicate data in tables without suitable uniqueness constraints.

## 10. Verify the imported records

In pgAdmin Query Tool:

```sql
SELECT 'actor' AS table_name, COUNT(*) AS row_count FROM public.actor
UNION ALL
SELECT 'customer', COUNT(*) FROM public.customer
UNION ALL
SELECT 'film', COUNT(*) FROM public.film
UNION ALL
SELECT 'rental', COUNT(*) FROM public.rental
UNION ALL
SELECT 'payment', COUNT(*) FROM public.payment;
```

Our actual results:

| Table | Rows |
|---|---:|
| actor | 200 |
| customer | 999 |
| film | 1,000 |
| rental | 51,805 |
| payment | 51,061 |

`UNION ALL` stacks the results vertically without removing duplicates. Each SELECT returns one count. These counts confirm that the five tables contain data, not every aspect of the import. For full validation, compare all table counts and important relationships with the source.

### Check actual records

```sql
SELECT * FROM public.customer LIMIT 10;
```

`LIMIT 10` returns at most ten rows. Without `ORDER BY`, PostgreSQL does not guarantee which ten you will see. For a predictable sample:

```sql
SELECT *
FROM public.customer
ORDER BY customer_id
LIMIT 10;
```

## 11. Understand the rental/payment relationship

Our counts were 51,805 rentals and 51,061 payments. Subtracting gives 744, but that is not necessarily the number of rentals without payments. A row count and a count of unique business entities are different.

```sql
SELECT COUNT(*) AS rentals_without_payment
FROM public.rental AS r
LEFT JOIN public.payment AS p ON r.rental_id = p.rental_id
WHERE p.payment_id IS NULL;
```

`LEFT JOIN` keeps every rental. When no payment matches, the payment columns are NULL. The WHERE clause keeps only unmatched rentals, and COUNT counts them. Our result was 749 rentals without a matching payment.

```sql
SELECT
    COUNT(*) AS total_payments,
    COUNT(rental_id) AS payments_with_rental_id,
    COUNT(DISTINCT rental_id) AS unique_rental_ids
FROM public.payment;
```

- `COUNT(*)` counts every payment row.
- `COUNT(rental_id)` skips rows where rental_id is NULL.
- `COUNT(DISTINCT rental_id)` counts each non-NULL rental ID once.

For IDs `101, 101, 102, NULL`, the three counts are 4, 3 and 2.

Our results were 51,061, 51,061 and 51,056. All payment rows had a rental ID, but there were five extra payment rows beyond one per distinct rental ID.

```text
Total rentals                 51,805
Rentals without payments        -749
Rentals with payments         51,056

Total payment rows            51,061
Distinct rental IDs           51,056
Extra payment rows                  5
```

Inspect the rental IDs with multiple payments:

```sql
SELECT
    rental_id,
    COUNT(*) AS payment_count,
    SUM(amount) AS total_paid
FROM public.payment
GROUP BY rental_id
HAVING COUNT(*) > 1
ORDER BY payment_count DESC, rental_id;
```

`GROUP BY` groups payments by rental ID. `HAVING` keeps groups with more than one payment. Five extra rows do not necessarily mean five different rentals: one rental could have three payments. Multiple payments are not automatically errors; investigate their business meaning. If payments can reference nonexistent rentals, check that relationship separately before equating distinct payment IDs with matched rentals.

## 12. Common errors and fixes

| Error | What to check |
|---|---|
| `psql is not recognized` | Use the full executable path or configure Windows PATH. |
| `could not open file` | Check current directory, exact filename and extension. |
| `password authentication failed` | Check the Neon role and password for the selected branch. |
| `could not translate host name` | Check host spelling and DNS resolution. |
| `role "postgres" does not exist` | Look for remaining ownership or other references to postgres. |
| `syntax error at or near ...` | Inspect the reported line and nearby SQL, especially incomplete statements after edits. |
| `permission denied` | Check the role's permissions for the specific object or operation. |
| `extension ... is not available` | Check Neon extension support and schema dependencies. |
| `relation ... does not exist` | Check the target database and whether the schema import succeeded. |
| `duplicate key value violates unique constraint` | Check whether data was already loaded or the source contains conflicting rows. |

An error such as `psql:pagila-schema-neon.sql:125: ERROR: ...` points to line 125 of the file. Open that line and inspect the surrounding SQL. Start with the first ERROR; later messages may be consequences. Never share passwords or full connection strings.

## 13. Useful PowerShell and psql commands

| Command | Use |
|---|---|
| `pwd` | Show current folder. |
| `cd "folder path"` | Change folder. |
| `dir` | List files and folders. |
| `Copy-Item` | Copy a file. |
| `Select-String` | Search text. |
| `psql --version` | Show client version if psql is on PATH. |
| `-f file.sql` | Execute a SQL file with psql. |
| `-c "SELECT ..."` | Execute SQL and exit. |
| `-W` | Prompt for a password. |
| `-v ON_ERROR_STOP=1` | Stop script execution on error. |
| `--single-transaction` | Execute a compatible script within one transaction. |

For a connection test that does not import anything:

```powershell
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" "host=YOUR_DIRECT_HOST dbname=neondb user=neondb_owner sslmode=require" -W -c "SELECT current_database(), current_user;"
```

`-c` executes the SQL inside the quotes. This query only reads connection information.

## 14. Complete import checklist

1. Download matching schema and data files; preserve originals.
2. Create a fresh empty Neon branch or target database.
3. Confirm the direct host, database and role.
4. Open PowerShell in the dataset folder.
5. Check that psql runs.
6. Prepare the schema copy: review ownership, permissions and extensions.
7. Import the schema with error stopping and a transaction where supported.
8. Verify tables in pgAdmin.
9. Inspect whether the data file uses COPY or INSERT.
10. Import the matching data file once.
11. Verify counts and sample records.
12. Inspect important relationships before starting analysis.

## Quick revision

The schema defines the structure; the data file fills it. PowerShell launches psql, and psql sends commands to Neon PostgreSQL. `-f` selects a file, `ON_ERROR_STOP=1` stops on errors, and `--single-transaction` makes a compatible import all-or-nothing.

Your Pagila import is already verified for the main tables. Continue with analysis rather than repeating the import.
