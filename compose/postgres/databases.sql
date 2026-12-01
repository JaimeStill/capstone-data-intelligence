-- The roles and databases Bunrei and Mikoshi keep on the shared server, created once on an empty
-- data directory.
-- See context/stack.md
CREATE ROLE bunrei LOGIN PASSWORD 'bunrei';
CREATE DATABASE bunrei OWNER bunrei;

CREATE ROLE mikoshi LOGIN SUPERUSER PASSWORD 'mikoshi';
CREATE DATABASE mikoshi OWNER mikoshi;
