-- =========================================================
-- FILE: 01_schema.sql
-- Progetto: Registro centralizzato NIS2 / profilo ACN
-- RDBMS: PostgreSQL
-- =========================================================

BEGIN;

-- ---------------------------------------------------------
-- 1. Creazione schema applicativo
-- ---------------------------------------------------------
CREATE SCHEMA IF NOT EXISTS pw_nis2;
SET search_path TO pw_nis2;

-- ---------------------------------------------------------
-- 2. Tabella: company
-- Organizzazione soggetta a profilazione ACN
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS company (
    company_id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_name        VARCHAR(200) NOT NULL,
    tax_code            VARCHAR(30),
    vat_number          VARCHAR(30),
    sector              VARCHAR(100),
    country             VARCHAR(100) DEFAULT 'Italia',
    city                VARCHAR(100),
    address_line        VARCHAR(255),
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 3. Tabella: role
-- Ruoli organizzativi/responsabilità
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS role (
    role_id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_name            VARCHAR(100) NOT NULL,
    role_description     TEXT,
    created_at           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 4. Tabella: person
-- Persone di contatto / referenti / responsabili
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS person (
    person_id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id           INTEGER NOT NULL,
    role_id              INTEGER,
    first_name           VARCHAR(100) NOT NULL,
    last_name            VARCHAR(100) NOT NULL,
    email                VARCHAR(255) NOT NULL,
    phone                VARCHAR(50),
    is_active            BOOLEAN NOT NULL DEFAULT TRUE,
    notes                TEXT,
    created_at           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 5. Tabella: service
-- Servizi erogati dall'organizzazione
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS service (
    service_id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id            INTEGER NOT NULL,
    owner_person_id       INTEGER,
    service_code          VARCHAR(50),
    service_name          VARCHAR(200) NOT NULL,
    description           TEXT,
    criticality_level     VARCHAR(20) NOT NULL,
    service_status        VARCHAR(20) NOT NULL DEFAULT 'attivo',
    confidentiality_impact VARCHAR(20),
    integrity_impact      VARCHAR(20),
    availability_impact   VARCHAR(20),
    acn_profile_section   VARCHAR(100),
    created_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 6. Tabella: asset
-- Asset tecnologici / informativi / organizzativi
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS asset (
    asset_id               INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    company_id             INTEGER NOT NULL,
    owner_person_id        INTEGER,
    asset_code             VARCHAR(50),
    asset_name             VARCHAR(200) NOT NULL,
    asset_type             VARCHAR(50) NOT NULL,
    description            TEXT,
    criticality_level      VARCHAR(20) NOT NULL,
    asset_status           VARCHAR(20) NOT NULL DEFAULT 'attivo',
    location               VARCHAR(150),
    serial_number          VARCHAR(100),
    vendor_name            VARCHAR(150),
    model_name             VARCHAR(150),
    confidentiality_impact VARCHAR(20),
    integrity_impact       VARCHAR(20),
    availability_impact    VARCHAR(20),
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 7. Tabella ponte: service_asset
-- Relazione molti-a-molti tra servizi e asset
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS service_asset (
    service_id             INTEGER NOT NULL,
    asset_id               INTEGER NOT NULL,
    relation_type          VARCHAR(50) NOT NULL,
    notes                  TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (service_id, asset_id)
);

-- ---------------------------------------------------------
-- 8. Tabella: supplier
-- Fornitori terzi da cui dipendono servizi/asset
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS supplier (
    supplier_id            INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name          VARCHAR(200) NOT NULL,
    supplier_type          VARCHAR(100),
    tax_code               VARCHAR(30),
    country                VARCHAR(100),
    city                   VARCHAR(100),
    address_line           VARCHAR(255),
    contact_email          VARCHAR(255),
    contact_phone          VARCHAR(50),
    notes                  TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 9. Tabella: dependency
-- Dipendenze dei servizi da soggetti terzi
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS dependency (
    dependency_id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id             INTEGER NOT NULL,
    supplier_id            INTEGER NOT NULL,
    dependency_type        VARCHAR(100) NOT NULL,
    dependency_description TEXT,
    criticality_level      VARCHAR(20) NOT NULL,
    is_single_point        BOOLEAN NOT NULL DEFAULT FALSE,
    notes                  TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------
-- 10. Tabella ponte: service_contact
-- Più referenti per uno stesso servizio
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS service_contact (
    service_id             INTEGER NOT NULL,
    person_id              INTEGER NOT NULL,
    contact_type           VARCHAR(50) NOT NULL,
    notes                  TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (service_id, person_id, contact_type)
);

-- ---------------------------------------------------------
-- 11. Tabella ponte: asset_contact
-- Più referenti per uno stesso asset
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS asset_contact (
    asset_id               INTEGER NOT NULL,
    person_id              INTEGER NOT NULL,
    contact_type           VARCHAR(50) NOT NULL,
    notes                  TEXT,
    created_at             TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (asset_id, person_id, contact_type)
);

-- ---------------------------------------------------------
-- 12. Tabella: asset_history
-- Storico modifiche asset
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS asset_history (
    history_id              INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    asset_id                INTEGER NOT NULL,
    company_id              INTEGER NOT NULL,
    owner_person_id         INTEGER,
    asset_code              VARCHAR(50),
    asset_name              VARCHAR(200) NOT NULL,
    asset_type              VARCHAR(50) NOT NULL,
    description             TEXT,
    criticality_level       VARCHAR(20) NOT NULL,
    asset_status            VARCHAR(20) NOT NULL,
    location                VARCHAR(150),
    serial_number           VARCHAR(100),
    vendor_name             VARCHAR(150),
    model_name              VARCHAR(150),
    confidentiality_impact  VARCHAR(20),
    integrity_impact        VARCHAR(20),
    availability_impact     VARCHAR(20),
    operation_type          VARCHAR(10) NOT NULL,
    changed_at              TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by              VARCHAR(100)
);

-- ---------------------------------------------------------
-- 13. Tabella: service_history
-- Storico modifiche servizi
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS service_history (
    history_id               INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    service_id               INTEGER NOT NULL,
    company_id               INTEGER NOT NULL,
    owner_person_id          INTEGER,
    service_code             VARCHAR(50),
    service_name             VARCHAR(200) NOT NULL,
    description              TEXT,
    criticality_level        VARCHAR(20) NOT NULL,
    service_status           VARCHAR(20) NOT NULL,
    confidentiality_impact   VARCHAR(20),
    integrity_impact         VARCHAR(20),
    availability_impact      VARCHAR(20),
    acn_profile_section      VARCHAR(100),
    operation_type           VARCHAR(10) NOT NULL,
    changed_at               TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by               VARCHAR(100)
);

-- ---------------------------------------------------------
-- 14. Tabella opzionale: registration_log
-- Storico tecnico di caricamenti/import/versioni
-- utile per manutenzione e audit interno
-- ---------------------------------------------------------
CREATE TABLE IF NOT EXISTS registration_log (
    log_id                  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entity_name             VARCHAR(100) NOT NULL,
    record_identifier       VARCHAR(100) NOT NULL,
    action_type             VARCHAR(20) NOT NULL,
    action_timestamp        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    action_by               VARCHAR(100),
    notes                   TEXT
);

COMMIT;