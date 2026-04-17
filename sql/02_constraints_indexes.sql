-- =========================================================
-- FILE: 02_constraints_indexes.sql
-- Progetto: Registro centralizzato NIS2 / profilo ACN
-- RDBMS: PostgreSQL
-- Da eseguire dopo: 01_schema.sql
-- =========================================================

BEGIN;

SET search_path TO pw_nis2;

-- ---------------------------------------------------------
-- 1. VINCOLI DI UNICITÀ
-- ---------------------------------------------------------

ALTER TABLE company
    ADD CONSTRAINT uq_company_tax_code UNIQUE (tax_code);

ALTER TABLE company
    ADD CONSTRAINT uq_company_vat_number UNIQUE (vat_number);

ALTER TABLE role
    ADD CONSTRAINT uq_role_name UNIQUE (role_name);

ALTER TABLE person
    ADD CONSTRAINT uq_person_company_email UNIQUE (company_id, email);

ALTER TABLE service
    ADD CONSTRAINT uq_service_company_code UNIQUE (company_id, service_code);

ALTER TABLE asset
    ADD CONSTRAINT uq_asset_company_code UNIQUE (company_id, asset_code);

ALTER TABLE supplier
    ADD CONSTRAINT uq_supplier_tax_code UNIQUE (tax_code);

-- ---------------------------------------------------------
-- 2. FOREIGN KEY
-- ---------------------------------------------------------

ALTER TABLE person
    ADD CONSTRAINT fk_person_company
        FOREIGN KEY (company_id)
        REFERENCES company(company_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE person
    ADD CONSTRAINT fk_person_role
        FOREIGN KEY (role_id)
        REFERENCES role(role_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL;

ALTER TABLE service
    ADD CONSTRAINT fk_service_company
        FOREIGN KEY (company_id)
        REFERENCES company(company_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE service
    ADD CONSTRAINT fk_service_owner_person
        FOREIGN KEY (owner_person_id)
        REFERENCES person(person_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL;

ALTER TABLE asset
    ADD CONSTRAINT fk_asset_company
        FOREIGN KEY (company_id)
        REFERENCES company(company_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE asset
    ADD CONSTRAINT fk_asset_owner_person
        FOREIGN KEY (owner_person_id)
        REFERENCES person(person_id)
        ON UPDATE CASCADE
        ON DELETE SET NULL;

ALTER TABLE service_asset
    ADD CONSTRAINT fk_service_asset_service
        FOREIGN KEY (service_id)
        REFERENCES service(service_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE service_asset
    ADD CONSTRAINT fk_service_asset_asset
        FOREIGN KEY (asset_id)
        REFERENCES asset(asset_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE dependency
    ADD CONSTRAINT fk_dependency_service
        FOREIGN KEY (service_id)
        REFERENCES service(service_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE dependency
    ADD CONSTRAINT fk_dependency_supplier
        FOREIGN KEY (supplier_id)
        REFERENCES supplier(supplier_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT;

ALTER TABLE service_contact
    ADD CONSTRAINT fk_service_contact_service
        FOREIGN KEY (service_id)
        REFERENCES service(service_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE service_contact
    ADD CONSTRAINT fk_service_contact_person
        FOREIGN KEY (person_id)
        REFERENCES person(person_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE asset_contact
    ADD CONSTRAINT fk_asset_contact_asset
        FOREIGN KEY (asset_id)
        REFERENCES asset(asset_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

ALTER TABLE asset_contact
    ADD CONSTRAINT fk_asset_contact_person
        FOREIGN KEY (person_id)
        REFERENCES person(person_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE;

-- ---------------------------------------------------------
-- 3. CHECK CONSTRAINTS
-- ---------------------------------------------------------

ALTER TABLE service
    ADD CONSTRAINT chk_service_criticality
        CHECK (criticality_level IN ('basso', 'medio', 'alto', 'critico'));

ALTER TABLE service
    ADD CONSTRAINT chk_service_status
        CHECK (service_status IN ('attivo', 'sospeso', 'dismesso'));

ALTER TABLE service
    ADD CONSTRAINT chk_service_confidentiality_impact
        CHECK (
            confidentiality_impact IS NULL
            OR confidentiality_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE service
    ADD CONSTRAINT chk_service_integrity_impact
        CHECK (
            integrity_impact IS NULL
            OR integrity_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE service
    ADD CONSTRAINT chk_service_availability_impact
        CHECK (
            availability_impact IS NULL
            OR availability_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_criticality
        CHECK (criticality_level IN ('basso', 'medio', 'alto', 'critico'));

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_status
        CHECK (asset_status IN ('attivo', 'manutenzione', 'dismesso'));

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_type
        CHECK (asset_type IN ('hardware', 'software', 'rete', 'database', 'documento', 'servizio_esterno', 'altro'));

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_confidentiality_impact
        CHECK (
            confidentiality_impact IS NULL
            OR confidentiality_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_integrity_impact
        CHECK (
            integrity_impact IS NULL
            OR integrity_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_availability_impact
        CHECK (
            availability_impact IS NULL
            OR availability_impact IN ('basso', 'medio', 'alto', 'critico')
        );

ALTER TABLE dependency
    ADD CONSTRAINT chk_dependency_criticality
        CHECK (criticality_level IN ('basso', 'medio', 'alto', 'critico'));

ALTER TABLE service_history
    ADD CONSTRAINT chk_service_history_criticality
        CHECK (criticality_level IN ('basso', 'medio', 'alto', 'critico'));

ALTER TABLE service_history
    ADD CONSTRAINT chk_service_history_status
        CHECK (service_status IN ('attivo', 'sospeso', 'dismesso'));

ALTER TABLE service_history
    ADD CONSTRAINT chk_service_history_operation
        CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'));

ALTER TABLE asset_history
    ADD CONSTRAINT chk_asset_history_criticality
        CHECK (criticality_level IN ('basso', 'medio', 'alto', 'critico'));

ALTER TABLE asset_history
    ADD CONSTRAINT chk_asset_history_status
        CHECK (asset_status IN ('attivo', 'manutenzione', 'dismesso'));

ALTER TABLE asset_history
    ADD CONSTRAINT chk_asset_history_type
        CHECK (asset_type IN ('hardware', 'software', 'rete', 'database', 'documento', 'servizio_esterno', 'altro'));

ALTER TABLE asset_history
    ADD CONSTRAINT chk_asset_history_operation
        CHECK (operation_type IN ('INSERT', 'UPDATE', 'DELETE'));

ALTER TABLE registration_log
    ADD CONSTRAINT chk_registration_log_action
        CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE', 'IMPORT', 'EXPORT'));

-- ---------------------------------------------------------
-- 4. CHECK SEMPLICI SU STRINGHE NON VUOTE
-- ---------------------------------------------------------

ALTER TABLE company
    ADD CONSTRAINT chk_company_name_not_blank
        CHECK (btrim(company_name) <> '');

ALTER TABLE role
    ADD CONSTRAINT chk_role_name_not_blank
        CHECK (btrim(role_name) <> '');

ALTER TABLE person
    ADD CONSTRAINT chk_person_first_name_not_blank
        CHECK (btrim(first_name) <> '');

ALTER TABLE person
    ADD CONSTRAINT chk_person_last_name_not_blank
        CHECK (btrim(last_name) <> '');

ALTER TABLE person
    ADD CONSTRAINT chk_person_email_not_blank
        CHECK (btrim(email) <> '');

ALTER TABLE service
    ADD CONSTRAINT chk_service_name_not_blank
        CHECK (btrim(service_name) <> '');

ALTER TABLE asset
    ADD CONSTRAINT chk_asset_name_not_blank
        CHECK (btrim(asset_name) <> '');

ALTER TABLE supplier
    ADD CONSTRAINT chk_supplier_name_not_blank
        CHECK (btrim(supplier_name) <> '');

ALTER TABLE service_asset
    ADD CONSTRAINT chk_service_asset_relation_type_not_blank
        CHECK (btrim(relation_type) <> '');

ALTER TABLE dependency
    ADD CONSTRAINT chk_dependency_type_not_blank
        CHECK (btrim(dependency_type) <> '');

ALTER TABLE service_contact
    ADD CONSTRAINT chk_service_contact_type_not_blank
        CHECK (btrim(contact_type) <> '');

ALTER TABLE asset_contact
    ADD CONSTRAINT chk_asset_contact_type_not_blank
        CHECK (btrim(contact_type) <> '');

-- ---------------------------------------------------------
-- 5. INDICI PER PERFORMANCE
-- ---------------------------------------------------------

-- person
CREATE INDEX IF NOT EXISTS idx_person_company_id
    ON person(company_id);

CREATE INDEX IF NOT EXISTS idx_person_role_id
    ON person(role_id);

CREATE INDEX IF NOT EXISTS idx_person_last_name
    ON person(last_name);

CREATE INDEX IF NOT EXISTS idx_person_is_active
    ON person(is_active);

-- service
CREATE INDEX IF NOT EXISTS idx_service_company_id
    ON service(company_id);

CREATE INDEX IF NOT EXISTS idx_service_owner_person_id
    ON service(owner_person_id);

CREATE INDEX IF NOT EXISTS idx_service_criticality_level
    ON service(criticality_level);

CREATE INDEX IF NOT EXISTS idx_service_status
    ON service(service_status);

CREATE INDEX IF NOT EXISTS idx_service_name
    ON service(service_name);

-- asset
CREATE INDEX IF NOT EXISTS idx_asset_company_id
    ON asset(company_id);

CREATE INDEX IF NOT EXISTS idx_asset_owner_person_id
    ON asset(owner_person_id);

CREATE INDEX IF NOT EXISTS idx_asset_criticality_level
    ON asset(criticality_level);

CREATE INDEX IF NOT EXISTS idx_asset_status
    ON asset(asset_status);

CREATE INDEX IF NOT EXISTS idx_asset_type
    ON asset(asset_type);

CREATE INDEX IF NOT EXISTS idx_asset_name
    ON asset(asset_name);

-- service_asset
CREATE INDEX IF NOT EXISTS idx_service_asset_asset_id
    ON service_asset(asset_id);

CREATE INDEX IF NOT EXISTS idx_service_asset_relation_type
    ON service_asset(relation_type);

-- supplier
CREATE INDEX IF NOT EXISTS idx_supplier_name
    ON supplier(supplier_name);

CREATE INDEX IF NOT EXISTS idx_supplier_type
    ON supplier(supplier_type);

-- dependency
CREATE INDEX IF NOT EXISTS idx_dependency_service_id
    ON dependency(service_id);

CREATE INDEX IF NOT EXISTS idx_dependency_supplier_id
    ON dependency(supplier_id);

CREATE INDEX IF NOT EXISTS idx_dependency_criticality
    ON dependency(criticality_level);

CREATE INDEX IF NOT EXISTS idx_dependency_single_point
    ON dependency(is_single_point);

-- service_contact
CREATE INDEX IF NOT EXISTS idx_service_contact_person_id
    ON service_contact(person_id);

CREATE INDEX IF NOT EXISTS idx_service_contact_type
    ON service_contact(contact_type);

-- asset_contact
CREATE INDEX IF NOT EXISTS idx_asset_contact_person_id
    ON asset_contact(person_id);

CREATE INDEX IF NOT EXISTS idx_asset_contact_type
    ON asset_contact(contact_type);

-- history
CREATE INDEX IF NOT EXISTS idx_asset_history_asset_id
    ON asset_history(asset_id);

CREATE INDEX IF NOT EXISTS idx_asset_history_changed_at
    ON asset_history(changed_at);

CREATE INDEX IF NOT EXISTS idx_service_history_service_id
    ON service_history(service_id);

CREATE INDEX IF NOT EXISTS idx_service_history_changed_at
    ON service_history(changed_at);

-- registration_log
CREATE INDEX IF NOT EXISTS idx_registration_log_entity
    ON registration_log(entity_name);

CREATE INDEX IF NOT EXISTS idx_registration_log_timestamp
    ON registration_log(action_timestamp);

COMMIT;