SELECT COUNT(*) AS existing_tables
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';

SELECT
   table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE';


SELECT
    table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;

SELECT
    routine_name,
    routine_type
FROM information_schema.routines
WHERE routine_schema = 'public'
ORDER BY routine_name;

SELECT
    typname,
    typtype
FROM pg_type
JOIN pg_namespace
    ON pg_type.typnamespace = pg_namespace.oid
WHERE nspname = 'public'
  AND typtype IN ('d', 'e')
ORDER BY typname;

SELECT
    n.nspname AS schema_name,
    t.typname AS type_name,
    t.typtype AS type_category
FROM pg_type t
JOIN pg_namespace n
    ON n.oid = t.typnamespace
WHERE n.nspname = 'public'
ORDER BY t.typname;