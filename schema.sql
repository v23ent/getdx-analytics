-- DDL for users loaded from https://jsonplaceholder.typicode.com/users
-- Target: PostgreSQL 17 (see docker-compose.yml)

CREATE TABLE IF NOT EXISTS companies (
    id           integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name         text NOT NULL UNIQUE,
    catch_phrase text,
    bs           text
);

CREATE TABLE IF NOT EXISTS users (
    id         integer PRIMARY KEY,              -- id from the source API
    name       text NOT NULL,
    username   text NOT NULL UNIQUE,
    email      text NOT NULL,
    phone      text,                             -- free-form, e.g. '1-770-736-8031 x56442'
    website    text,
    company_id integer REFERENCES companies (id) ON DELETE SET NULL,
    loaded_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS addresses (
    user_id integer PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,  -- one address per user
    street  text,
    suite   text,
    city    text,
    zipcode text,                                -- text: formats vary ('92998-3874', '33263')
    lat     numeric(9, 6) CHECK (lat BETWEEN -90 AND 90),
    lng     numeric(9, 6) CHECK (lng BETWEEN -180 AND 180)
);

CREATE INDEX IF NOT EXISTS users_company_id_idx ON users (company_id);
