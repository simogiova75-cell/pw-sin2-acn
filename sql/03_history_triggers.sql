-- =========================================================
-- FILE: 03_history_triggers.sql
-- Progetto: Registro centralizzato NIS2 / profilo ACN
-- RDBMS: PostgreSQL
-- Da eseguire dopo: 01_schema.sql, 02_constraints_indexes.sql
-- =========================================================

BEGIN;

SET search_path TO pw_nis2;

-- ---------------------------------------------------------
-- 1. FUNZIONE GENERICA PER updated_at
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;

-- ---------------------------------------------------------
-- 2. TRIGGER updated_at
-- ---------------------------------------------------------

DROP TRIGGER IF EXISTS trg_company_set_updated_at ON company;
CREATE TRIGGER trg_company_set_updated_at
BEFORE UPDATE ON company
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

DROP TRIGGER IF EXISTS trg_person_set_updated_at ON person;
CREATE TRIGGER trg_person_set_updated_at
BEFORE UPDATE ON person
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

DROP TRIGGER IF EXISTS trg_service_set_updated_at ON service;
CREATE TRIGGER trg_service_set_updated_at
BEFORE UPDATE ON service
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

DROP TRIGGER IF EXISTS trg_asset_set_updated_at ON asset;
CREATE TRIGGER trg_asset_set_updated_at
BEFORE UPDATE ON asset
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

DROP TRIGGER IF EXISTS trg_supplier_set_updated_at ON supplier;
CREATE TRIGGER trg_supplier_set_updated_at
BEFORE UPDATE ON supplier
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

DROP TRIGGER IF EXISTS trg_dependency_set_updated_at ON dependency;
CREATE TRIGGER trg_dependency_set_updated_at
BEFORE UPDATE ON dependency
FOR EACH ROW
EXECUTE FUNCTION fn_set_updated_at();

-- ---------------------------------------------------------
-- 3. FUNZIONE STORICO SERVICE
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_log_service_history()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO service_history (
            service_id,
            company_id,
            owner_person_id,
            service_code,
            service_name,
            description,
            criticality_level,
            service_status,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            acn_profile_section,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            NEW.service_id,
            NEW.company_id,
            NEW.owner_person_id,
            NEW.service_code,
            NEW.service_name,
            NEW.description,
            NEW.criticality_level,
            NEW.service_status,
            NEW.confidentiality_impact,
            NEW.integrity_impact,
            NEW.availability_impact,
            NEW.acn_profile_section,
            'INSERT',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN

        -- Evita di registrare storico inutile se non cambia nulla di rilevante
        IF
            OLD.company_id IS NOT DISTINCT FROM NEW.company_id
            AND OLD.owner_person_id IS NOT DISTINCT FROM NEW.owner_person_id
            AND OLD.service_code IS NOT DISTINCT FROM NEW.service_code
            AND OLD.service_name IS NOT DISTINCT FROM NEW.service_name
            AND OLD.description IS NOT DISTINCT FROM NEW.description
            AND OLD.criticality_level IS NOT DISTINCT FROM NEW.criticality_level
            AND OLD.service_status IS NOT DISTINCT FROM NEW.service_status
            AND OLD.confidentiality_impact IS NOT DISTINCT FROM NEW.confidentiality_impact
            AND OLD.integrity_impact IS NOT DISTINCT FROM NEW.integrity_impact
            AND OLD.availability_impact IS NOT DISTINCT FROM NEW.availability_impact
            AND OLD.acn_profile_section IS NOT DISTINCT FROM NEW.acn_profile_section
        THEN
            RETURN NEW;
        END IF;

        INSERT INTO service_history (
            service_id,
            company_id,
            owner_person_id,
            service_code,
            service_name,
            description,
            criticality_level,
            service_status,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            acn_profile_section,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            OLD.service_id,
            OLD.company_id,
            OLD.owner_person_id,
            OLD.service_code,
            OLD.service_name,
            OLD.description,
            OLD.criticality_level,
            OLD.service_status,
            OLD.confidentiality_impact,
            OLD.integrity_impact,
            OLD.availability_impact,
            OLD.acn_profile_section,
            'UPDATE',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO service_history (
            service_id,
            company_id,
            owner_person_id,
            service_code,
            service_name,
            description,
            criticality_level,
            service_status,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            acn_profile_section,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            OLD.service_id,
            OLD.company_id,
            OLD.owner_person_id,
            OLD.service_code,
            OLD.service_name,
            OLD.description,
            OLD.criticality_level,
            OLD.service_status,
            OLD.confidentiality_impact,
            OLD.integrity_impact,
            OLD.availability_impact,
            OLD.acn_profile_section,
            'DELETE',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

-- ---------------------------------------------------------
-- 4. FUNZIONE STORICO ASSET
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_log_asset_history()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO asset_history (
            asset_id,
            company_id,
            owner_person_id,
            asset_code,
            asset_name,
            asset_type,
            description,
            criticality_level,
            asset_status,
            location,
            serial_number,
            vendor_name,
            model_name,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            NEW.asset_id,
            NEW.company_id,
            NEW.owner_person_id,
            NEW.asset_code,
            NEW.asset_name,
            NEW.asset_type,
            NEW.description,
            NEW.criticality_level,
            NEW.asset_status,
            NEW.location,
            NEW.serial_number,
            NEW.vendor_name,
            NEW.model_name,
            NEW.confidentiality_impact,
            NEW.integrity_impact,
            NEW.availability_impact,
            'INSERT',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN NEW;
    ELSIF TG_OP = 'UPDATE' THEN

        -- Evita storico inutile se non cambia nulla di rilevante
        IF
            OLD.company_id IS NOT DISTINCT FROM NEW.company_id
            AND OLD.owner_person_id IS NOT DISTINCT FROM NEW.owner_person_id
            AND OLD.asset_code IS NOT DISTINCT FROM NEW.asset_code
            AND OLD.asset_name IS NOT DISTINCT FROM NEW.asset_name
            AND OLD.asset_type IS NOT DISTINCT FROM NEW.asset_type
            AND OLD.description IS NOT DISTINCT FROM NEW.description
            AND OLD.criticality_level IS NOT DISTINCT FROM NEW.criticality_level
            AND OLD.asset_status IS NOT DISTINCT FROM NEW.asset_status
            AND OLD.location IS NOT DISTINCT FROM NEW.location
            AND OLD.serial_number IS NOT DISTINCT FROM NEW.serial_number
            AND OLD.vendor_name IS NOT DISTINCT FROM NEW.vendor_name
            AND OLD.model_name IS NOT DISTINCT FROM NEW.model_name
            AND OLD.confidentiality_impact IS NOT DISTINCT FROM NEW.confidentiality_impact
            AND OLD.integrity_impact IS NOT DISTINCT FROM NEW.integrity_impact
            AND OLD.availability_impact IS NOT DISTINCT FROM NEW.availability_impact
        THEN
            RETURN NEW;
        END IF;

        INSERT INTO asset_history (
            asset_id,
            company_id,
            owner_person_id,
            asset_code,
            asset_name,
            asset_type,
            description,
            criticality_level,
            asset_status,
            location,
            serial_number,
            vendor_name,
            model_name,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            OLD.asset_id,
            OLD.company_id,
            OLD.owner_person_id,
            OLD.asset_code,
            OLD.asset_name,
            OLD.asset_type,
            OLD.description,
            OLD.criticality_level,
            OLD.asset_status,
            OLD.location,
            OLD.serial_number,
            OLD.vendor_name,
            OLD.model_name,
            OLD.confidentiality_impact,
            OLD.integrity_impact,
            OLD.availability_impact,
            'UPDATE',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO asset_history (
            asset_id,
            company_id,
            owner_person_id,
            asset_code,
            asset_name,
            asset_type,
            description,
            criticality_level,
            asset_status,
            location,
            serial_number,
            vendor_name,
            model_name,
            confidentiality_impact,
            integrity_impact,
            availability_impact,
            operation_type,
            changed_at,
            changed_by
        )
        VALUES (
            OLD.asset_id,
            OLD.company_id,
            OLD.owner_person_id,
            OLD.asset_code,
            OLD.asset_name,
            OLD.asset_type,
            OLD.description,
            OLD.criticality_level,
            OLD.asset_status,
            OLD.location,
            OLD.serial_number,
            OLD.vendor_name,
            OLD.model_name,
            OLD.confidentiality_impact,
            OLD.integrity_impact,
            OLD.availability_impact,
            'DELETE',
            CURRENT_TIMESTAMP,
            CURRENT_USER
        );

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

-- ---------------------------------------------------------
-- 5. FUNZIONE AUDIT TECNICO SU registration_log
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_registration_log_service()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'service',
            NEW.service_id::VARCHAR,
            'INSERT',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Inserimento nuovo servizio'
        );
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'service',
            NEW.service_id::VARCHAR,
            'UPDATE',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Aggiornamento servizio'
        );
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'service',
            OLD.service_id::VARCHAR,
            'DELETE',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Eliminazione servizio'
        );
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE OR REPLACE FUNCTION fn_registration_log_asset()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'asset',
            NEW.asset_id::VARCHAR,
            'INSERT',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Inserimento nuovo asset'
        );
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'asset',
            NEW.asset_id::VARCHAR,
            'UPDATE',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Aggiornamento asset'
        );
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO registration_log (
            entity_name,
            record_identifier,
            action_type,
            action_timestamp,
            action_by,
            notes
        )
        VALUES (
            'asset',
            OLD.asset_id::VARCHAR,
            'DELETE',
            CURRENT_TIMESTAMP,
            CURRENT_USER,
            'Eliminazione asset'
        );
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

-- ---------------------------------------------------------
-- 6. TRIGGER SU service
-- ---------------------------------------------------------

DROP TRIGGER IF EXISTS trg_service_history ON service;
CREATE TRIGGER trg_service_history
AFTER INSERT OR UPDATE OR DELETE ON service
FOR EACH ROW
EXECUTE FUNCTION fn_log_service_history();

DROP TRIGGER IF EXISTS trg_service_registration_log ON service;
CREATE TRIGGER trg_service_registration_log
AFTER INSERT OR UPDATE OR DELETE ON service
FOR EACH ROW
EXECUTE FUNCTION fn_registration_log_service();

-- ---------------------------------------------------------
-- 7. TRIGGER SU asset
-- ---------------------------------------------------------

DROP TRIGGER IF EXISTS trg_asset_history ON asset;
CREATE TRIGGER trg_asset_history
AFTER INSERT OR UPDATE OR DELETE ON asset
FOR EACH ROW
EXECUTE FUNCTION fn_log_asset_history();

DROP TRIGGER IF EXISTS trg_asset_registration_log ON asset;
CREATE TRIGGER trg_asset_registration_log
AFTER INSERT OR UPDATE OR DELETE ON asset
FOR EACH ROW
EXECUTE FUNCTION fn_registration_log_asset();

COMMIT;