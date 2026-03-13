## MySQL 8.0.34 Local Setup & Schema

### 1. Docker Commands

```bash
# Pull the specific image
docker pull mysql:8.0.34

# Run the container
docker run --name mysql-test \
  -e MYSQL_ROOT_PASSWORD=rootpassword \
  -e MYSQL_DATABASE=testdb \
  -p 3306:3306 \
  -d mysql:8.0.34

# Verify it's running
docker ps

# Connect as root to set everything up
docker exec -it mysql-test mysql -u root -prootpassword
```

---

### 2. Schema, Table, User, and Permissions

Run the following as root once connected:

```sql
-- Use the database
USE testdb;

-- Create the People table
CREATE TABLE People (
    id          INT             NOT NULL AUTO_INCREMENT,
    last_name   VARCHAR(50)     NOT NULL,
    first_name  VARCHAR(50)     NOT NULL,
    title       VARCHAR(10)         NULL,
    phone       VARCHAR(20)         NULL,
    job_level   VARCHAR(2)          NULL,
    PRIMARY KEY (id)
);

-- Create the restricted user
CREATE USER 'meta_user'@'%' IDENTIFIED BY 'metapassword';

-- Grant ONLY the REFERENCES privilege on the People table
GRANT REFERENCES ON testdb.People TO 'meta_user'@'%';

FLUSH PRIVILEGES;
```

---

### 3. Connecting as the Restricted User

```bash
# Connect from outside the container
mysql -h 127.0.0.1 -P 3306 -u meta_user -pmetapassword

# OR connect inside the container
docker exec -it mysql-test mysql -u meta_user -pmetapassword
```

---

### 4. Querying Column Metadata as `meta_user`

The `REFERENCES` privilege is sufficient to query `information_schema.COLUMNS` for tables the user has that privilege on. No `SELECT`, `INSERT`, or any DML privilege is needed.

```sql
-- View all column metadata for the People table
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    CHARACTER_OCTET_LENGTH,
    IS_NULLABLE,
    COLUMN_DEFAULT,
    COLUMN_TYPE,
    ORDINAL_POSITION
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'testdb'
  AND TABLE_NAME   = 'People'
ORDER BY ORDINAL_POSITION;
```

**Expected output (relevant columns):**

| COLUMN_NAME | DATA_TYPE | CHARACTER_MAXIMUM_LENGTH | COLUMN_TYPE  | IS_NULLABLE |
|-------------|-----------|-------------------------:|--------------|-------------|
| id          | int       | NULL                     | int          | NO          |
| last_name   | varchar   | 50                       | varchar(50)  | NO          |
| first_name  | varchar   | 50                       | varchar(50)  | NO          |
| title       | varchar   | 10                       | varchar(10)  | YES         |
| phone       | varchar   | 20                       | varchar(20)  | YES         |
| job_level   | varchar   | 2                        | varchar(2)   | YES         |

> **Note:** `CHARACTER_MAXIMUM_LENGTH` is the key column for confirming the `job_level` field is limited to 2 characters. `COLUMN_TYPE` shows the full type definition including length.


# Output example 

```
mysql> 
mysql> SELECT
    ->     COLUMN_NAME,
    ->     DATA_TYPE,
    ->     CHARACTER_MAXIMUM_LENGTH,
    ->     CHARACTER_OCTET_LENGTH,
    ->     IS_NULLABLE,
    ->     COLUMN_DEFAULT,
    ->     COLUMN_TYPE,
    ->     ORDINAL_POSITION
    -> FROM information_schema.COLUMNS
    -> WHERE TABLE_SCHEMA = 'testdb'
    ->   AND TABLE_NAME   = 'People'
    -> ORDER BY ORDINAL_POSITION;
+-------------+-----------+--------------------------+------------------------+-------------+----------------+-------------+------------------+
| COLUMN_NAME | DATA_TYPE | CHARACTER_MAXIMUM_LENGTH | CHARACTER_OCTET_LENGTH | IS_NULLABLE | COLUMN_DEFAULT | COLUMN_TYPE | ORDINAL_POSITION |
+-------------+-----------+--------------------------+------------------------+-------------+----------------+-------------+------------------+
| id          | int       |                     NULL |                   NULL | NO          | NULL           | int         |                1 |
| last_name   | varchar   |                       50 |                    200 | NO          | NULL           | varchar(50) |                2 |
| first_name  | varchar   |                       50 |                    200 | NO          | NULL           | varchar(50) |                3 |
| title       | varchar   |                       10 |                     40 | YES         | NULL           | varchar(10) |                4 |
| phone       | varchar   |                       20 |                     80 | YES         | NULL           | varchar(20) |                5 |
| job_level   | varchar   |                        2 |                      8 | YES         | NULL           | varchar(2)  |                6 |
+-------------+-----------+--------------------------+------------------------+-------------+----------------+-------------+------------------+
6 rows in set (0.01 sec)

mysql> 
```

But the CANNOT select

```
mysql> 
mysql> select * from testdb.People;
ERROR 1142 (42000): SELECT command denied to user 'meta_user'@'localhost' for table 'People'
```


---

### Key Points

- `information_schema.COLUMNS` is accessible to any user who holds **any privilege** on the target table — `REFERENCES` qualifies.
- The user **cannot** run `SELECT * FROM testdb.People` — that will return an `Access denied` error.
- `REFERENCES` is the minimal privilege in MySQL that satisfies the `information_schema` visibility requirement without granting any data access.