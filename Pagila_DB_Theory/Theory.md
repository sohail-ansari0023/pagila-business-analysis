# Pagila Database — Complete Theory and Architecture

## 1. Introduction to Pagila

### What is Pagila?

Pagila is a sample relational database designed around a fictional DVD rental business. It is a PostgreSQL adaptation of the Sakila sample database.

It simulates the operations of a DVD rental company, including:

- Customers renting DVDs.
- Films and actors.
- Physical DVD inventory.
- Multiple rental stores.
- Employees processing rentals.
- Payments and revenue.
- Film categories and languages.
- Customer and store locations.

### Why are we using Pagila?

Pagila provides a realistic relational database environment in which we can practise industry-relevant SQL skills.

Instead of practising queries on artificial tables containing only a few columns, we can work with interconnected business data.

As data analysts, we can use it to answer questions such as:

1. Which films are rented most frequently?
2. Which customers generate the most revenue?
3. Which film categories generate the highest revenue?
4. Which stores perform better?
5. What is the monthly rental trend?
6. Which films are underutilised?
7. What is the average payment per rental?

**Important:** Pagila is a sample dataset, not a real company's operational database. Our analysis will simulate real business scenarios.

---

## 2. Understanding Pagila Versions

While downloading Pagila, we encountered two different version references.

- Pagila release version: 4.1.2
- PostgreSQL dump metadata: 12.11

These represent two different things.

### Pagila version

This identifies the release of the Pagila database project itself.

### PostgreSQL version

This identifies the PostgreSQL version associated with the database dump.

These versions should not be confused.

Our Neon development database reports PostgreSQL 18.7.

A database dump created using an older PostgreSQL version may still be restorable on a newer PostgreSQL version, but compatibility must be checked. Extensions, SQL syntax, functions and other database features can affect restoration.

**Analyst takeaway:** Always identify the dataset version, database-engine version and source files before importing a database.

---

# 3. Understanding PostgreSQL Database Objects

A PostgreSQL database contains more than tables. It includes different objects that work together to store, organise, retrieve and manage data.

## 3.1 Schemas

### Definition

A schema is a logical namespace inside a PostgreSQL database that organises database objects.

Think of a database as a building and schemas as separate departments or sections inside it.

For example:

- `public.customer`
- `public.film`
- `public.rental`

Here, `public` is the schema name.

### Purpose

Schemas help organise objects, avoid naming conflicts and manage permissions.

A database can contain multiple schemas, each with its own tables, views and other objects.

## 3.2 Tables

### Definition

A table is a database object that stores structured records in rows and columns.

Example:

| customer_id | first_name | last_name |
|---|---|---|
| 1 | Mary | Smith |
| 2 | John | Brown |
| 3 | Robert | Jones |

- Rows represent individual records.
- Columns represent attributes or fields.

### Purpose

Tables store the actual business information.

In Pagila:

- `customer` stores customer information.
- `film` stores film information.
- `rental` stores rental transactions.
- `payment` stores payment records.

Tables form the foundation of relational databases.

## 3.3 Primary Keys

### Definition

A primary key is a column or combination of columns that uniquely identifies each row in a table.

Example:

`customer.customer_id`

A primary key must:

- Contain unique values.
- Not contain NULL values.

### Purpose

It ensures that every record can be uniquely identified.

For example, two customers might have the same first and last names, but they should have different customer IDs.

## 3.4 Foreign Keys

### Definition

A foreign key is a column or combination of columns that references a key in another table.

Example:

`rental.customer_id` references `customer.customer_id`.

### Purpose

Foreign keys establish relationships between tables and maintain referential integrity.

Referential integrity means that a reference should point to a valid existing record, subject to the constraints defined in the database.

For example, a rental should not reference a nonexistent customer.

## 3.5 Constraints

Constraints are rules applied to columns or tables to maintain data accuracy and integrity.

Important constraints include:

| Constraint | Purpose |
|---|---|
| PRIMARY KEY | Uniquely identifies records |
| FOREIGN KEY | Maintains relationships |
| NOT NULL | Prevents missing values |
| UNIQUE | Prevents duplicate values |
| CHECK | Enforces a condition |
| DEFAULT | Provides a default value |

Example:

```sql
CREATE TABLE employee (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50) NOT NULL,
    salary NUMERIC(10,2) CHECK (salary > 0),
    department VARCHAR(30) DEFAULT 'General'
);
```

## 3.6 Sequences

### Definition

A sequence is a PostgreSQL object that generates numerical values, commonly used for automatically assigning IDs.

Example:

```sql
SELECT nextval('customer_customer_id_seq');
```

### Purpose

It helps generate unique identifiers without manually entering a new number for every record.

Sequences are often associated with `SERIAL` columns or identity columns.

Important: A sequence generates values; it does not itself guarantee uniqueness. A primary-key or unique constraint provides that guarantee.

## 3.7 Views

### Definition

A view is a saved SQL query that can be accessed like a virtual table.

Example:

```sql
CREATE VIEW customer_rentals AS
SELECT
    c.customer_id,
    c.first_name,
    r.rental_id
FROM customer AS c
JOIN rental AS r
    ON c.customer_id = r.customer_id;
```

### Purpose

Views simplify complex queries, provide reusable data representations and can help restrict access to underlying data.

A normal view stores the query definition rather than a separate copy of its results.

### Materialized views

A materialized view stores the result of a query physically.

Unlike a normal view, its stored results need to be refreshed to reflect later changes.

## 3.8 Functions

### Definition

A function is a reusable database routine that performs an operation and returns a value.

Functions can accept parameters and be used in SQL expressions.

Example:

```sql
SELECT COUNT(*)
FROM rental;
```

`COUNT()` is a built-in aggregate function.

Pagila can also contain user-defined functions for reusable business or database operations.

## 3.9 Procedures

### Definition

A stored procedure is a reusable database routine invoked using the `CALL` statement.

Example:

```sql
CALL procedure_name();
```

### Function vs Procedure

| Function | Procedure |
|---|---|
| Returns a value through its declared result | Does not require a return value |
| Can be used in SQL expressions | Invoked using CALL |
| Useful for calculations and reusable logic | Useful for executing operations or workflows |

## 3.10 Triggers

### Definition

A trigger automatically executes a configured trigger action when a specified database event occurs.

Common events include:

- INSERT
- UPDATE
- DELETE

### Purpose

Triggers automate database operations.

For example, a trigger could record an audit entry whenever an employee's salary changes.

A trigger usually executes a trigger function.

## 3.11 Indexes

### Definition

An index is a database structure that helps PostgreSQL locate records more efficiently.

Think of an index as the index at the back of a textbook.

Without it, you may have to scan many pages to find a topic. With it, you can jump closer to the required page.

### Purpose

Indexes can improve the speed of queries involving filtering, joining and sorting.

Example:

```sql
CREATE INDEX idx_customer_email
ON customer(email);
```

### Important trade-off

Indexes require storage and can slow down INSERT, UPDATE and DELETE operations because the indexes may also need updating.

More indexes do not automatically mean better performance.

## 3.12 Custom Data Types

PostgreSQL supports user-defined data types.

For example, an ENUM type can restrict a column to a predefined set of values.

```sql
CREATE TYPE membership_level AS ENUM (
    'Basic',
    'Premium',
    'VIP'
);
```

This allows the database to enforce a controlled set of possible values.

---

# 4. Understanding ERD — Entity Relationship Diagram

## Definition

An Entity Relationship Diagram (ERD) is a visual representation of a database's structure.

It shows:

- Entities (tables).
- Attributes (columns).
- Primary keys.
- Foreign keys.
- Relationships between tables.
- Relationship cardinality.

### Why does an ERD exist?

A relational database can contain dozens or hundreds of connected tables.

Reading every table definition individually makes it difficult to understand the overall structure.

An ERD provides a visual map of how the tables connect.

### Where can we find the Pagila ERD?

The Pagila repository contains an ERD image.

pgAdmin 4 also provides an ERD Tool that can generate diagrams from selected database tables.

We do not need to recreate an existing ERD. Our objective is to read and understand it.

---

# 5. Primary Key and Foreign Key Relationships

Consider two tables:

### Customer

| customer_id (PK) | first_name |
|---|---|
| 1 | John |
| 2 | Mary |

### Rental

| rental_id (PK) | customer_id (FK) |
|---|---|
| 101 | 1 |
| 102 | 1 |
| 103 | 2 |

The `customer_id` column in Rental references the `customer_id` column in Customer.

This creates a relationship between the two tables.

A customer can have multiple rental records, but each rental belongs to one customer.

---

# 6. Understanding Relationship Cardinality

Cardinality describes how many records in one table can be associated with records in another table.

There are three common relationship types.

## 6.1 One-to-One (1:1)

One record in Table A relates to at most one record in Table B, and vice versa.

Example:

An employee and a uniquely assigned employee identification card.

## 6.2 One-to-Many (1:M)

One record in Table A can be associated with multiple records in Table B.

Example:

One customer can have multiple rentals.

```text
Customer (1) → Rental (Many)
```

The foreign key normally exists on the many side.

## 6.3 Many-to-Many (M:N)

Multiple records in Table A can relate to multiple records in Table B.

Example:

- One actor can appear in multiple films.
- One film can contain multiple actors.

Relational databases normally resolve this relationship through a junction table.

### Why do we need a junction table?

Suppose we directly stored several actor IDs inside a film record.

That would make the structure difficult to query, maintain and constrain.

Instead, we create a separate table containing the related identifiers.

For example:

`film_actor(film_id, actor_id)`

This creates two one-to-many relationships:

- Film → Film_Actor
- Actor → Film_Actor

---

# 7. Pagila's Business Relationships

Now let's connect the theory to the actual DVD rental business.

## 7.1 Customer → Rental

Relationship: One-to-Many.

- One customer can rent DVDs many times.
- Each rental belongs to one customer.

Foreign key:

`rental.customer_id`

References:

`customer.customer_id`

## 7.2 Film → Inventory

Relationship: One-to-Many.

- One film title can have multiple physical copies.
- Each inventory record represents a particular copy of a film at a store.

Foreign key:

`inventory.film_id`

References:

`film.film_id`

## 7.3 Store → Inventory

Relationship: One-to-Many.

- One store can hold many inventory records.
- Each inventory record is associated with a store.

Foreign key:

`inventory.store_id`

References:

`store.store_id`

### Important distinction

A film represents a movie title.

Inventory represents the physical copies of that movie.

For example:

| inventory_id | film_id | store_id |
|---|---|---|
| 101 | 5 | 1 |
| 102 | 5 | 1 |
| 103 | 5 | 2 |

Film 5 has three physical copies distributed across two stores.

Inventory is therefore both a relationship-resolving table and a representation of physical stock.

## 7.4 Inventory → Rental

Relationship: One-to-Many over time.

- One physical DVD copy can appear in multiple rental records over its lifetime.
- Each rental record references one inventory item.

Foreign key:

`rental.inventory_id`

References:

`inventory.inventory_id`

This is important because a customer rents a physical copy, not an abstract film title.

## 7.5 Staff → Rental

Relationship: One-to-Many.

- One staff member can process many rentals.
- Each rental record identifies the staff member who processed it.

Foreign key:

`rental.staff_id`

References:

`staff.staff_id`

## 7.6 Rental → Payment

The payment table records monetary transactions associated with rentals.

Foreign key:

`payment.rental_id`

References:

`rental.rental_id`

The exact number of payments associated with a rental depends on the actual schema constraints. We should inspect the downloaded schema before assuming a strict one-to-one relationship.

## 7.7 Film ↔ Actor

Relationship: Many-to-Many.

Junction table:

`film_actor`

It connects:

- `film.film_id`
- `actor.actor_id`

## 7.8 Film ↔ Category

Relationship: Many-to-Many.

Junction table:

`film_category`

It connects:

- `film.film_id`
- `category.category_id`

This allows a film to belong to multiple categories and a category to contain multiple films.

## 7.9 Country → City → Address

This represents the geographical hierarchy.

```text
Country
   ↓
City
   ↓
Address
   ↓
Customer / Staff / Store
```

For example:

A customer has an address, the address belongs to a city, and the city belongs to a country.

This structure reduces unnecessary repetition of location information.

## 7.10 Language → Film

A language can be associated with multiple films.

Pagila's film table contains language references such as:

- `language_id`
- `original_language_id`

The second field can be optional, depending on the film's original language information.

---

# 8. Pagila Table Architecture

We can classify Pagila tables by their business purpose.

This classification helps us understand which tables to use when answering business questions.

## 8.1 Master / Entity Tables

These tables store information about the main business entities.

| Table | Business purpose |
|---|---|
| customer | Customer details |
| film | Film details |
| actor | Actor information |
| category | Film category details |
| staff | Employee details |
| store | Store information |
| language | Language information |

Master tables generally describe who or what is involved in business operations.

## 8.2 Transaction Tables

These tables record business events and activities.

| Table | Business purpose |
|---|---|
| rental | Rental transactions |
| payment | Payment transactions |

Transaction tables tell us what happened and when.

For an analyst, these tables are especially important because they provide the basis for measuring business performance.

## 8.3 Junction Tables

These tables resolve many-to-many relationships.

| Table | Relationship |
|---|---|
| film_actor | Film ↔ Actor |
| film_category | Film ↔ Category |

## 8.4 Supporting / Location Tables

These tables provide additional information used by other entities.

| Table | Business purpose |
|---|---|
| country | Country details |
| city | City details |
| address | Address details |
| inventory | Physical film copies by store |

**Important:** These categories are analytical classifications, not official PostgreSQL object types. A table can serve more than one business purpose. For example, Inventory connects tables while also representing physical stock.

---

# 9. Understanding Business Questions Through Relationships

This is where database knowledge becomes useful for actual data analysis.

A business question often requires information stored in multiple tables.

The analyst must identify the relevant tables and follow their relationships.

## Example 1: Which films are rented most frequently?

Business requirement:

Calculate total rentals for every film.

Relationship path:

```text
Film → Inventory → Rental
```

SQL:

```sql
SELECT
    f.title,
    COUNT(r.rental_id) AS total_rentals
FROM film AS f
JOIN inventory AS i
    ON f.film_id = i.film_id
JOIN rental AS r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
ORDER BY
    total_rentals DESC;
```

### Why this join path?

The film table identifies the movie title.

Inventory identifies its physical copies.

Rental records the rental events associated with those copies.

We cannot directly join Film and Rental using `film_id` in the standard model because Rental references Inventory rather than Film.

## Example 2: Which film category generates the most revenue?

Business requirement:

Calculate total payment revenue for each film category.

Relationship path:

```text
Payment
   ↓
Rental
   ↓
Inventory
   ↓
Film
   ↓
Film_Category
   ↓
Category
```

SQL:

```sql
SELECT
    c.name AS category_name,
    SUM(p.amount) AS total_revenue
FROM payment AS p
JOIN rental AS r
    ON p.rental_id = r.rental_id
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film AS f
    ON i.film_id = f.film_id
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY
    c.category_id,
    c.name
ORDER BY
    total_revenue DESC;
```

### Important analytical consideration

A film may belong to more than one category.

If the full revenue of that film is attributed to every category, the category-level revenue figures can overlap.

Therefore, category totals should not automatically be added together and interpreted as unique company revenue.

This is an example of why understanding relationships is just as important as understanding SQL syntax.

---

# 10. Why Database Architecture Matters to Data Analysts

Understanding database architecture helps us avoid common analytical errors.

### 1. Incorrect joins

Joining unrelated columns can produce incorrect results or duplicate records.

### 2. Double counting

Many-to-many relationships can multiply rows when tables are joined.

### 3. Incorrect aggregation

Summing values after a join without understanding the resulting row structure can inflate totals.

### 4. Missing business context

A film title and a physical DVD copy are not the same thing. Confusing them can lead to incorrect inventory analysis.

### 5. Poor query performance

Understanding indexes, keys and relationships helps us write more efficient queries.

---

# 11. Key Concepts — Quick Revision

| Concept | Meaning |
|---|---|
| Database | Organised collection of data |
| Schema | Logical namespace for database objects |
| Table | Structured data stored in rows and columns |
| Primary Key | Uniquely identifies a record |
| Foreign Key | References a key in another table |
| Constraint | Rule that maintains data integrity |
| Sequence | Generates numerical values |
| View | Saved query definition |
| Materialized View | Stores query results physically |
| Function | Reusable routine that returns a value |
| Procedure | Reusable routine invoked using CALL |
| Trigger | Executes automatically on configured events |
| Index | Helps speed up data retrieval |
| ERD | Visual representation of database structure |
| Cardinality | Describes relationship multiplicity |
| Junction Table | Resolves many-to-many relationships |

## Pagila Relationship Revision

| Relationship | Type |
|---|---|
| Customer → Rental | 1:M |
| Film → Inventory | 1:M |
| Store → Inventory | 1:M |
| Inventory → Rental | 1:M over time |
| Staff → Rental | 1:M |
| Rental → Payment | Verify exact constraints |
| Film ↔ Actor | M:N through film_actor |
| Film ↔ Category | M:N through film_category |
| Country → City | 1:M |
| City → Address | 1:M |
| Language → Film | 1:M |

---

# 12. Our Learning Direction From Here

We have completed the theoretical foundation of Pagila's database architecture.

Our next step is to work with the actual database in pgAdmin 4.

The practical learning sequence will be:

1. Database and schema inspection.
2. Table discovery.
3. Column and data-type inspection.
4. Primary-key and foreign-key inspection.
5. Understanding actual records using SELECT.
6. Data quality assessment.
7. SQL joins and aggregations.
8. Business analysis and reporting.
9. Portfolio documentation.

**Final takeaway:**

A relational database is not simply a collection of tables. It is a structured representation of business entities, relationships and transactions.

As analysts, we must understand what each table represents, how the tables connect, and what business meaning the data carries before writing analytical queries.

# Pagila Database — Complete Theory and Architecture

## 1. Introduction to Pagila

### What is Pagila?

Pagila is a sample relational database designed around a fictional DVD rental business. It is a PostgreSQL adaptation of the Sakila sample database.

It simulates the operations of a DVD rental company, including:

- Customers renting DVDs.
- Films and actors.
- Physical DVD inventory.
- Multiple rental stores.
- Employees processing rentals.
- Payments and revenue.
- Film categories and languages.
- Customer and store locations.

### Why are we using Pagila?

Pagila provides a realistic relational database environment in which we can practise industry-relevant SQL skills.

Instead of practising queries on artificial tables containing only a few columns, we can work with interconnected business data.

As data analysts, we can use it to answer questions such as:

1. Which films are rented most frequently?
2. Which customers generate the most revenue?
3. Which film categories generate the highest revenue?
4. Which stores perform better?
5. What is the monthly rental trend?
6. Which films are underutilised?
7. What is the average payment per rental?

**Important:** Pagila is a sample dataset, not a real company's operational database. Our analysis will simulate real business scenarios.

---

## 2. Understanding Pagila Versions

While downloading Pagila, we encountered two different version references.

- Pagila release version: 4.1.2
- PostgreSQL dump metadata: 12.11

These represent two different things.

### Pagila version

This identifies the release of the Pagila database project itself.

### PostgreSQL version

This identifies the PostgreSQL version associated with the database dump.

These versions should not be confused.

Our Neon development database reports PostgreSQL 18.7.

A database dump created using an older PostgreSQL version may still be restorable on a newer PostgreSQL version, but compatibility must be checked. Extensions, SQL syntax, functions and other database features can affect restoration.

**Analyst takeaway:** Always identify the dataset version, database-engine version and source files before importing a database.

---

# 3. Understanding PostgreSQL Database Objects

A PostgreSQL database contains more than tables. It includes different objects that work together to store, organise, retrieve and manage data.

## 3.1 Schemas

### Definition

A schema is a logical namespace inside a PostgreSQL database that organises database objects.

Think of a database as a building and schemas as separate departments or sections inside it.

For example:

- `public.customer`
- `public.film`
- `public.rental`

Here, `public` is the schema name.

### Purpose

Schemas help organise objects, avoid naming conflicts and manage permissions.

A database can contain multiple schemas, each with its own tables, views and other objects.

## 3.2 Tables

### Definition

A table is a database object that stores structured records in rows and columns.

Example:

| customer_id | first_name | last_name |
|---|---|---|
| 1 | Mary | Smith |
| 2 | John | Brown |
| 3 | Robert | Jones |

- Rows represent individual records.
- Columns represent attributes or fields.

### Purpose

Tables store the actual business information.

In Pagila:

- `customer` stores customer information.
- `film` stores film information.
- `rental` stores rental transactions.
- `payment` stores payment records.

Tables form the foundation of relational databases.

## 3.3 Primary Keys

### Definition

A primary key is a column or combination of columns that uniquely identifies each row in a table.

Example:

`customer.customer_id`

A primary key must:

- Contain unique values.
- Not contain NULL values.

### Purpose

It ensures that every record can be uniquely identified.

For example, two customers might have the same first and last names, but they should have different customer IDs.

## 3.4 Foreign Keys

### Definition

A foreign key is a column or combination of columns that references a key in another table.

Example:

`rental.customer_id` references `customer.customer_id`.

### Purpose

Foreign keys establish relationships between tables and maintain referential integrity.

Referential integrity means that a reference should point to a valid existing record, subject to the constraints defined in the database.

For example, a rental should not reference a nonexistent customer.

## 3.5 Constraints

Constraints are rules applied to columns or tables to maintain data accuracy and integrity.

Important constraints include:

| Constraint | Purpose |
|---|---|
| PRIMARY KEY | Uniquely identifies records |
| FOREIGN KEY | Maintains relationships |
| NOT NULL | Prevents missing values |
| UNIQUE | Prevents duplicate values |
| CHECK | Enforces a condition |
| DEFAULT | Provides a default value |

Example:

```sql
CREATE TABLE employee (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50) NOT NULL,
    salary NUMERIC(10,2) CHECK (salary > 0),
    department VARCHAR(30) DEFAULT 'General'
);
```

## 3.6 Sequences

### Definition

A sequence is a PostgreSQL object that generates numerical values, commonly used for automatically assigning IDs.

Example:

```sql
SELECT nextval('customer_customer_id_seq');
```

### Purpose

It helps generate unique identifiers without manually entering a new number for every record.

Sequences are often associated with `SERIAL` columns or identity columns.

Important: A sequence generates values; it does not itself guarantee uniqueness. A primary-key or unique constraint provides that guarantee.

## 3.7 Views

### Definition

A view is a saved SQL query that can be accessed like a virtual table.

Example:

```sql
CREATE VIEW customer_rentals AS
SELECT
    c.customer_id,
    c.first_name,
    r.rental_id
FROM customer AS c
JOIN rental AS r
    ON c.customer_id = r.customer_id;
```

### Purpose

Views simplify complex queries, provide reusable data representations and can help restrict access to underlying data.

A normal view stores the query definition rather than a separate copy of its results.

### Materialized views

A materialized view stores the result of a query physically.

Unlike a normal view, its stored results need to be refreshed to reflect later changes.

## 3.8 Functions

### Definition

A function is a reusable database routine that performs an operation and returns a value.

Functions can accept parameters and be used in SQL expressions.

Example:

```sql
SELECT COUNT(*)
FROM rental;
```

`COUNT()` is a built-in aggregate function.

Pagila can also contain user-defined functions for reusable business or database operations.

## 3.9 Procedures

### Definition

A stored procedure is a reusable database routine invoked using the `CALL` statement.

Example:

```sql
CALL procedure_name();
```

### Function vs Procedure

| Function | Procedure |
|---|---|
| Returns a value through its declared result | Does not require a return value |
| Can be used in SQL expressions | Invoked using CALL |
| Useful for calculations and reusable logic | Useful for executing operations or workflows |

## 3.10 Triggers

### Definition

A trigger automatically executes a configured trigger action when a specified database event occurs.

Common events include:

- INSERT
- UPDATE
- DELETE

### Purpose

Triggers automate database operations.

For example, a trigger could record an audit entry whenever an employee's salary changes.

A trigger usually executes a trigger function.

## 3.11 Indexes

### Definition

An index is a database structure that helps PostgreSQL locate records more efficiently.

Think of an index as the index at the back of a textbook.

Without it, you may have to scan many pages to find a topic. With it, you can jump closer to the required page.

### Purpose

Indexes can improve the speed of queries involving filtering, joining and sorting.

Example:

```sql
CREATE INDEX idx_customer_email
ON customer(email);
```

### Important trade-off

Indexes require storage and can slow down INSERT, UPDATE and DELETE operations because the indexes may also need updating.

More indexes do not automatically mean better performance.

## 3.12 Custom Data Types

PostgreSQL supports user-defined data types.

For example, an ENUM type can restrict a column to a predefined set of values.

```sql
CREATE TYPE membership_level AS ENUM (
    'Basic',
    'Premium',
    'VIP'
);
```

This allows the database to enforce a controlled set of possible values.

---

# 4. Understanding ERD — Entity Relationship Diagram

## Definition

An Entity Relationship Diagram (ERD) is a visual representation of a database's structure.

It shows:

- Entities (tables).
- Attributes (columns).
- Primary keys.
- Foreign keys.
- Relationships between tables.
- Relationship cardinality.

### Why does an ERD exist?

A relational database can contain dozens or hundreds of connected tables.

Reading every table definition individually makes it difficult to understand the overall structure.

An ERD provides a visual map of how the tables connect.

### Where can we find the Pagila ERD?

The Pagila repository contains an ERD image.

pgAdmin 4 also provides an ERD Tool that can generate diagrams from selected database tables.

We do not need to recreate an existing ERD. Our objective is to read and understand it.

---

# 5. Primary Key and Foreign Key Relationships

Consider two tables:

### Customer

| customer_id (PK) | first_name |
|---|---|
| 1 | John |
| 2 | Mary |

### Rental

| rental_id (PK) | customer_id (FK) |
|---|---|
| 101 | 1 |
| 102 | 1 |
| 103 | 2 |

The `customer_id` column in Rental references the `customer_id` column in Customer.

This creates a relationship between the two tables.

A customer can have multiple rental records, but each rental belongs to one customer.

---

# 6. Understanding Relationship Cardinality

Cardinality describes how many records in one table can be associated with records in another table.

There are three common relationship types.

## 6.1 One-to-One (1:1)

One record in Table A relates to at most one record in Table B, and vice versa.

Example:

An employee and a uniquely assigned employee identification card.

## 6.2 One-to-Many (1:M)

One record in Table A can be associated with multiple records in Table B.

Example:

One customer can have multiple rentals.

```text
Customer (1) → Rental (Many)
```

The foreign key normally exists on the many side.

## 6.3 Many-to-Many (M:N)

Multiple records in Table A can relate to multiple records in Table B.

Example:

- One actor can appear in multiple films.
- One film can contain multiple actors.

Relational databases normally resolve this relationship through a junction table.

### Why do we need a junction table?

Suppose we directly stored several actor IDs inside a film record.

That would make the structure difficult to query, maintain and constrain.

Instead, we create a separate table containing the related identifiers.

For example:

`film_actor(film_id, actor_id)`

This creates two one-to-many relationships:

- Film → Film_Actor
- Actor → Film_Actor

---

# 7. Pagila's Business Relationships

Now let's connect the theory to the actual DVD rental business.

## 7.1 Customer → Rental

Relationship: One-to-Many.

- One customer can rent DVDs many times.
- Each rental belongs to one customer.

Foreign key:

`rental.customer_id`

References:

`customer.customer_id`

## 7.2 Film → Inventory

Relationship: One-to-Many.

- One film title can have multiple physical copies.
- Each inventory record represents a particular copy of a film at a store.

Foreign key:

`inventory.film_id`

References:

`film.film_id`

## 7.3 Store → Inventory

Relationship: One-to-Many.

- One store can hold many inventory records.
- Each inventory record is associated with a store.

Foreign key:

`inventory.store_id`

References:

`store.store_id`

### Important distinction

A film represents a movie title.

Inventory represents the physical copies of that movie.

For example:

| inventory_id | film_id | store_id |
|---|---|---|
| 101 | 5 | 1 |
| 102 | 5 | 1 |
| 103 | 5 | 2 |

Film 5 has three physical copies distributed across two stores.

Inventory is therefore both a relationship-resolving table and a representation of physical stock.

## 7.4 Inventory → Rental

Relationship: One-to-Many over time.

- One physical DVD copy can appear in multiple rental records over its lifetime.
- Each rental record references one inventory item.

Foreign key:

`rental.inventory_id`

References:

`inventory.inventory_id`

This is important because a customer rents a physical copy, not an abstract film title.

## 7.5 Staff → Rental

Relationship: One-to-Many.

- One staff member can process many rentals.
- Each rental record identifies the staff member who processed it.

Foreign key:

`rental.staff_id`

References:

`staff.staff_id`

## 7.6 Rental → Payment

The payment table records monetary transactions associated with rentals.

Foreign key:

`payment.rental_id`

References:

`rental.rental_id`

The exact number of payments associated with a rental depends on the actual schema constraints. We should inspect the downloaded schema before assuming a strict one-to-one relationship.

## 7.7 Film ↔ Actor

Relationship: Many-to-Many.

Junction table:

`film_actor`

It connects:

- `film.film_id`
- `actor.actor_id`

## 7.8 Film ↔ Category

Relationship: Many-to-Many.

Junction table:

`film_category`

It connects:

- `film.film_id`
- `category.category_id`

This allows a film to belong to multiple categories and a category to contain multiple films.

## 7.9 Country → City → Address

This represents the geographical hierarchy.

```text
Country
   ↓
City
   ↓
Address
   ↓
Customer / Staff / Store
```

For example:

A customer has an address, the address belongs to a city, and the city belongs to a country.

This structure reduces unnecessary repetition of location information.

## 7.10 Language → Film

A language can be associated with multiple films.

Pagila's film table contains language references such as:

- `language_id`
- `original_language_id`

The second field can be optional, depending on the film's original language information.

---

# 8. Pagila Table Architecture

We can classify Pagila tables by their business purpose.

This classification helps us understand which tables to use when answering business questions.

## 8.1 Master / Entity Tables

These tables store information about the main business entities.

| Table | Business purpose |
|---|---|
| customer | Customer details |
| film | Film details |
| actor | Actor information |
| category | Film category details |
| staff | Employee details |
| store | Store information |
| language | Language information |

Master tables generally describe who or what is involved in business operations.

## 8.2 Transaction Tables

These tables record business events and activities.

| Table | Business purpose |
|---|---|
| rental | Rental transactions |
| payment | Payment transactions |

Transaction tables tell us what happened and when.

For an analyst, these tables are especially important because they provide the basis for measuring business performance.

## 8.3 Junction Tables

These tables resolve many-to-many relationships.

| Table | Relationship |
|---|---|
| film_actor | Film ↔ Actor |
| film_category | Film ↔ Category |

## 8.4 Supporting / Location Tables

These tables provide additional information used by other entities.

| Table | Business purpose |
|---|---|
| country | Country details |
| city | City details |
| address | Address details |
| inventory | Physical film copies by store |

**Important:** These categories are analytical classifications, not official PostgreSQL object types. A table can serve more than one business purpose. For example, Inventory connects tables while also representing physical stock.

---

# 9. Understanding Business Questions Through Relationships

This is where database knowledge becomes useful for actual data analysis.

A business question often requires information stored in multiple tables.

The analyst must identify the relevant tables and follow their relationships.

## Example 1: Which films are rented most frequently?

Business requirement:

Calculate total rentals for every film.

Relationship path:

```text
Film → Inventory → Rental
```

SQL:

```sql
SELECT
    f.title,
    COUNT(r.rental_id) AS total_rentals
FROM film AS f
JOIN inventory AS i
    ON f.film_id = i.film_id
JOIN rental AS r
    ON i.inventory_id = r.inventory_id
GROUP BY
    f.film_id,
    f.title
ORDER BY
    total_rentals DESC;
```

### Why this join path?

The film table identifies the movie title.

Inventory identifies its physical copies.

Rental records the rental events associated with those copies.

We cannot directly join Film and Rental using `film_id` in the standard model because Rental references Inventory rather than Film.

## Example 2: Which film category generates the most revenue?

Business requirement:

Calculate total payment revenue for each film category.

Relationship path:

```text
Payment
   ↓
Rental
   ↓
Inventory
   ↓
Film
   ↓
Film_Category
   ↓
Category
```

SQL:

```sql
SELECT
    c.name AS category_name,
    SUM(p.amount) AS total_revenue
FROM payment AS p
JOIN rental AS r
    ON p.rental_id = r.rental_id
JOIN inventory AS i
    ON r.inventory_id = i.inventory_id
JOIN film AS f
    ON i.film_id = f.film_id
JOIN film_category AS fc
    ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
GROUP BY
    c.category_id,
    c.name
ORDER BY
    total_revenue DESC;
```

### Important analytical consideration

A film may belong to more than one category.

If the full revenue of that film is attributed to every category, the category-level revenue figures can overlap.

Therefore, category totals should not automatically be added together and interpreted as unique company revenue.

This is an example of why understanding relationships is just as important as understanding SQL syntax.

---

# 10. Why Database Architecture Matters to Data Analysts

Understanding database architecture helps us avoid common analytical errors.

### 1. Incorrect joins

Joining unrelated columns can produce incorrect results or duplicate records.

### 2. Double counting

Many-to-many relationships can multiply rows when tables are joined.

### 3. Incorrect aggregation

Summing values after a join without understanding the resulting row structure can inflate totals.

### 4. Missing business context

A film title and a physical DVD copy are not the same thing. Confusing them can lead to incorrect inventory analysis.

### 5. Poor query performance

Understanding indexes, keys and relationships helps us write more efficient queries.

---

# 11. Key Concepts — Quick Revision

| Concept | Meaning |
|---|---|
| Database | Organised collection of data |
| Schema | Logical namespace for database objects |
| Table | Structured data stored in rows and columns |
| Primary Key | Uniquely identifies a record |
| Foreign Key | References a key in another table |
| Constraint | Rule that maintains data integrity |
| Sequence | Generates numerical values |
| View | Saved query definition |
| Materialized View | Stores query results physically |
| Function | Reusable routine that returns a value |
| Procedure | Reusable routine invoked using CALL |
| Trigger | Executes automatically on configured events |
| Index | Helps speed up data retrieval |
| ERD | Visual representation of database structure |
| Cardinality | Describes relationship multiplicity |
| Junction Table | Resolves many-to-many relationships |

## Pagila Relationship Revision

| Relationship | Type |
|---|---|
| Customer → Rental | 1:M |
| Film → Inventory | 1:M |
| Store → Inventory | 1:M |
| Inventory → Rental | 1:M over time |
| Staff → Rental | 1:M |
| Rental → Payment | Verify exact constraints |
| Film ↔ Actor | M:N through film_actor |
| Film ↔ Category | M:N through film_category |
| Country → City | 1:M |
| City → Address | 1:M |
| Language → Film | 1:M |

---

# 12. Our Learning Direction From Here

We have completed the theoretical foundation of Pagila's database architecture.

Our next step is to work with the actual database in pgAdmin 4.

The practical learning sequence will be:

1. Database and schema inspection.
2. Table discovery.
3. Column and data-type inspection.
4. Primary-key and foreign-key inspection.
5. Understanding actual records using SELECT.
6. Data quality assessment.
7. SQL joins and aggregations.
8. Business analysis and reporting.
9. Portfolio documentation.

**Final takeaway:**

A relational database is not simply a collection of tables. It is a structured representation of business entities, relationships and transactions.

As analysts, we must understand what each table represents, how the tables connect, and what business meaning the data carries before writing analytical queries.

That is the foundation of reliable SQL-based data analysis.