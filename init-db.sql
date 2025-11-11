-- This script runs automatically when PostgreSQL container starts
-- It ensures the database is properly initialized

-- Database is already created by POSTGRES_DB environment variable
-- This script can be used for additional initialization if needed

-- Grant necessary privileges
GRANT ALL PRIVILEGES ON DATABASE quizmock TO quizmock_user;

-- You can add initial seed data here if needed
-- Example:
-- CREATE TABLE IF NOT EXISTS example (
--     id SERIAL PRIMARY KEY,
--     name VARCHAR(100)
-- );
