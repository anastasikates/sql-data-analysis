-- Independent reconstruction of the course's four-table relational model.
-- Run once in a new database. Never drops an existing schema.
BEGIN;
CREATE SCHEMA vet_clinic;
SET search_path TO vet_clinic, public;
CREATE TABLE owners (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    city VARCHAR(50),
    registered DATE NOT NULL DEFAULT CURRENT_DATE
);
CREATE TABLE vets (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(50),
    experience SMALLINT NOT NULL DEFAULT 0 CHECK (experience >= 0),
    hired_at DATE NOT NULL
);
CREATE TABLE pets (
    id SERIAL PRIMARY KEY,
    owner_id INT NOT NULL REFERENCES owners(id),
    name VARCHAR(50) NOT NULL,
    species VARCHAR(30) NOT NULL,
    breed VARCHAR(50),
    birth_date DATE,
    weight_kg NUMERIC(5,2) CHECK (weight_kg > 0)
);
CREATE TABLE visits (
    id SERIAL PRIMARY KEY,
    pet_id INT NOT NULL REFERENCES pets(id),
    vet_id INT NOT NULL REFERENCES vets(id),
    visit_date TIMESTAMP NOT NULL,
    reason VARCHAR(200) NOT NULL,
    cost NUMERIC(8,2) NOT NULL CHECK (cost >= 0),
    diagnosis VARCHAR(200),
    paid BOOLEAN NOT NULL DEFAULT FALSE
);
CREATE INDEX idx_pets_owner ON pets(owner_id);
CREATE INDEX idx_visits_pet_date ON visits(pet_id, visit_date, id);
CREATE INDEX idx_visits_vet ON visits(vet_id);
CREATE INDEX idx_visits_date ON visits(visit_date);
COMMIT;
