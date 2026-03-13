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
