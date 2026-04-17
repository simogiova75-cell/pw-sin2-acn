--
-- PostgreSQL database dump
--

\restrict PpOM4YgDrXCdV6w1DoL5nBR9u4ysorXg3XGuGcPvdFG7r65vu7TJAh3sveV9i7a

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.2

-- Started on 2026-04-16 12:34:29

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 6 (class 2615 OID 16389)
-- Name: pw_nis2; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA pw_nis2;


ALTER SCHEMA pw_nis2 OWNER TO postgres;

--
-- TOC entry 265 (class 1255 OID 16786)
-- Name: fn_acn_profile_export(integer); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_acn_profile_export(p_company_id integer DEFAULT NULL::integer) RETURNS TABLE(company_id integer, azienda character varying, codice_fiscale_azienda character varying, service_id integer, codice_servizio character varying, servizio character varying, criticita_servizio character varying, stato_servizio character varying, sezione_profilo_acn character varying, asset_id integer, codice_asset character varying, asset character varying, tipo_asset character varying, criticita_asset character varying, relazione_servizio_asset character varying, supplier_id integer, fornitore_terzo character varying, tipo_fornitore character varying, tipo_dipendenza character varying, criticita_dipendenza character varying, punto_singolo_di_guasto boolean, contatto_id integer, punto_di_contatto text, ruolo_contatto character varying, email_contatto character varying, telefono_contatto character varying)
    LANGUAGE sql
    AS $$
    SELECT
        e.company_id,
        e.azienda,
        e.codice_fiscale_azienda,
        e.service_id,
        e.codice_servizio,
        e.servizio,
        e.criticita_servizio,
        e.stato_servizio,
        e.sezione_profilo_acn,
        e.asset_id,
        e.codice_asset,
        e.asset,
        e.tipo_asset,
        e.criticita_asset,
        e.relazione_servizio_asset,
        e.supplier_id,
        e.fornitore_terzo,
        e.tipo_fornitore,
        e.tipo_dipendenza,
        e.criticita_dipendenza,
        e.punto_singolo_di_guasto,
        e.contatto_id,
        e.punto_di_contatto,
        e.ruolo_contatto,
        e.email_contatto,
        e.telefono_contatto
    FROM pw_nis2.vw_acn_profile_export e
    WHERE p_company_id IS NULL
       OR e.company_id = p_company_id
    ORDER BY
        e.azienda,
        e.servizio,
        e.asset NULLS LAST,
        e.fornitore_terzo NULLS LAST,
        e.punto_di_contatto NULLS LAST;
$$;


ALTER FUNCTION pw_nis2.fn_acn_profile_export(p_company_id integer) OWNER TO postgres;

--
-- TOC entry 251 (class 1255 OID 16749)
-- Name: fn_log_asset_history(); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_log_asset_history() RETURNS trigger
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


ALTER FUNCTION pw_nis2.fn_log_asset_history() OWNER TO postgres;

--
-- TOC entry 250 (class 1255 OID 16748)
-- Name: fn_log_service_history(); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_log_service_history() RETURNS trigger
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


ALTER FUNCTION pw_nis2.fn_log_service_history() OWNER TO postgres;

--
-- TOC entry 264 (class 1255 OID 16751)
-- Name: fn_registration_log_asset(); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_registration_log_asset() RETURNS trigger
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


ALTER FUNCTION pw_nis2.fn_registration_log_asset() OWNER TO postgres;

--
-- TOC entry 263 (class 1255 OID 16750)
-- Name: fn_registration_log_service(); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_registration_log_service() RETURNS trigger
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


ALTER FUNCTION pw_nis2.fn_registration_log_service() OWNER TO postgres;

--
-- TOC entry 249 (class 1255 OID 16741)
-- Name: fn_set_updated_at(); Type: FUNCTION; Schema: pw_nis2; Owner: postgres
--

CREATE FUNCTION pw_nis2.fn_set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


ALTER FUNCTION pw_nis2.fn_set_updated_at() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 229 (class 1259 OID 16455)
-- Name: asset; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.asset (
    asset_id integer NOT NULL,
    company_id integer NOT NULL,
    owner_person_id integer,
    asset_code character varying(50),
    asset_name character varying(200) NOT NULL,
    asset_type character varying(50) NOT NULL,
    description text,
    criticality_level character varying(20) NOT NULL,
    asset_status character varying(20) DEFAULT 'attivo'::character varying NOT NULL,
    location character varying(150),
    serial_number character varying(100),
    vendor_name character varying(150),
    model_name character varying(150),
    confidentiality_impact character varying(20),
    integrity_impact character varying(20),
    availability_impact character varying(20),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_asset_availability_impact CHECK (((availability_impact IS NULL) OR ((availability_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_asset_confidentiality_impact CHECK (((confidentiality_impact IS NULL) OR ((confidentiality_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_asset_criticality CHECK (((criticality_level)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[]))),
    CONSTRAINT chk_asset_integrity_impact CHECK (((integrity_impact IS NULL) OR ((integrity_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_asset_name_not_blank CHECK ((btrim((asset_name)::text) <> ''::text)),
    CONSTRAINT chk_asset_status CHECK (((asset_status)::text = ANY ((ARRAY['attivo'::character varying, 'manutenzione'::character varying, 'dismesso'::character varying])::text[]))),
    CONSTRAINT chk_asset_type CHECK (((asset_type)::text = ANY ((ARRAY['hardware'::character varying, 'software'::character varying, 'rete'::character varying, 'database'::character varying, 'documento'::character varying, 'servizio_esterno'::character varying, 'altro'::character varying])::text[])))
);


ALTER TABLE pw_nis2.asset OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16454)
-- Name: asset_asset_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.asset ALTER COLUMN asset_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.asset_asset_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 236 (class 1259 OID 16530)
-- Name: asset_contact; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.asset_contact (
    asset_id integer NOT NULL,
    person_id integer NOT NULL,
    contact_type character varying(50) NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_asset_contact_type_not_blank CHECK ((btrim((contact_type)::text) <> ''::text))
);


ALTER TABLE pw_nis2.asset_contact OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16543)
-- Name: asset_history; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.asset_history (
    history_id integer NOT NULL,
    asset_id integer NOT NULL,
    company_id integer NOT NULL,
    owner_person_id integer,
    asset_code character varying(50),
    asset_name character varying(200) NOT NULL,
    asset_type character varying(50) NOT NULL,
    description text,
    criticality_level character varying(20) NOT NULL,
    asset_status character varying(20) NOT NULL,
    location character varying(150),
    serial_number character varying(100),
    vendor_name character varying(150),
    model_name character varying(150),
    confidentiality_impact character varying(20),
    integrity_impact character varying(20),
    availability_impact character varying(20),
    operation_type character varying(10) NOT NULL,
    changed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    changed_by character varying(100),
    CONSTRAINT chk_asset_history_criticality CHECK (((criticality_level)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[]))),
    CONSTRAINT chk_asset_history_operation CHECK (((operation_type)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[]))),
    CONSTRAINT chk_asset_history_status CHECK (((asset_status)::text = ANY ((ARRAY['attivo'::character varying, 'manutenzione'::character varying, 'dismesso'::character varying])::text[]))),
    CONSTRAINT chk_asset_history_type CHECK (((asset_type)::text = ANY ((ARRAY['hardware'::character varying, 'software'::character varying, 'rete'::character varying, 'database'::character varying, 'documento'::character varying, 'servizio_esterno'::character varying, 'altro'::character varying])::text[])))
);


ALTER TABLE pw_nis2.asset_history OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16542)
-- Name: asset_history_history_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.asset_history ALTER COLUMN history_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.asset_history_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 221 (class 1259 OID 16391)
-- Name: company; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.company (
    company_id integer NOT NULL,
    company_name character varying(200) NOT NULL,
    tax_code character varying(30),
    vat_number character varying(30),
    sector character varying(100),
    country character varying(100) DEFAULT 'Italia'::character varying,
    city character varying(100),
    address_line character varying(255),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_company_name_not_blank CHECK ((btrim((company_name)::text) <> ''::text))
);


ALTER TABLE pw_nis2.company OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16390)
-- Name: company_company_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.company ALTER COLUMN company_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.company_company_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 234 (class 1259 OID 16500)
-- Name: dependency; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.dependency (
    dependency_id integer NOT NULL,
    service_id integer NOT NULL,
    supplier_id integer NOT NULL,
    dependency_type character varying(100) NOT NULL,
    dependency_description text,
    criticality_level character varying(20) NOT NULL,
    is_single_point boolean DEFAULT false NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_dependency_criticality CHECK (((criticality_level)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[]))),
    CONSTRAINT chk_dependency_type_not_blank CHECK ((btrim((dependency_type)::text) <> ''::text))
);


ALTER TABLE pw_nis2.dependency OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16499)
-- Name: dependency_dependency_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.dependency ALTER COLUMN dependency_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.dependency_dependency_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 225 (class 1259 OID 16418)
-- Name: person; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.person (
    person_id integer NOT NULL,
    company_id integer NOT NULL,
    role_id integer,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    phone character varying(50),
    is_active boolean DEFAULT true NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_person_email_not_blank CHECK ((btrim((email)::text) <> ''::text)),
    CONSTRAINT chk_person_first_name_not_blank CHECK ((btrim((first_name)::text) <> ''::text)),
    CONSTRAINT chk_person_last_name_not_blank CHECK ((btrim((last_name)::text) <> ''::text))
);


ALTER TABLE pw_nis2.person OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16417)
-- Name: person_person_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.person ALTER COLUMN person_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.person_person_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 242 (class 1259 OID 16578)
-- Name: registration_log; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.registration_log (
    log_id integer NOT NULL,
    entity_name character varying(100) NOT NULL,
    record_identifier character varying(100) NOT NULL,
    action_type character varying(20) NOT NULL,
    action_timestamp timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    action_by character varying(100),
    notes text,
    CONSTRAINT chk_registration_log_action CHECK (((action_type)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying, 'IMPORT'::character varying, 'EXPORT'::character varying])::text[])))
);


ALTER TABLE pw_nis2.registration_log OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16577)
-- Name: registration_log_log_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.registration_log ALTER COLUMN log_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.registration_log_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 16406)
-- Name: role; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.role (
    role_id integer NOT NULL,
    role_name character varying(100) NOT NULL,
    role_description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_role_name_not_blank CHECK ((btrim((role_name)::text) <> ''::text))
);


ALTER TABLE pw_nis2.role OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16405)
-- Name: role_role_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.role ALTER COLUMN role_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.role_role_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 16437)
-- Name: service; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.service (
    service_id integer NOT NULL,
    company_id integer NOT NULL,
    owner_person_id integer,
    service_code character varying(50),
    service_name character varying(200) NOT NULL,
    description text,
    criticality_level character varying(20) NOT NULL,
    service_status character varying(20) DEFAULT 'attivo'::character varying NOT NULL,
    confidentiality_impact character varying(20),
    integrity_impact character varying(20),
    availability_impact character varying(20),
    acn_profile_section character varying(100),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_service_availability_impact CHECK (((availability_impact IS NULL) OR ((availability_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_service_confidentiality_impact CHECK (((confidentiality_impact IS NULL) OR ((confidentiality_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_service_criticality CHECK (((criticality_level)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[]))),
    CONSTRAINT chk_service_integrity_impact CHECK (((integrity_impact IS NULL) OR ((integrity_impact)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[])))),
    CONSTRAINT chk_service_name_not_blank CHECK ((btrim((service_name)::text) <> ''::text)),
    CONSTRAINT chk_service_status CHECK (((service_status)::text = ANY ((ARRAY['attivo'::character varying, 'sospeso'::character varying, 'dismesso'::character varying])::text[])))
);


ALTER TABLE pw_nis2.service OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16473)
-- Name: service_asset; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.service_asset (
    service_id integer NOT NULL,
    asset_id integer NOT NULL,
    relation_type character varying(50) NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_service_asset_relation_type_not_blank CHECK ((btrim((relation_type)::text) <> ''::text))
);


ALTER TABLE pw_nis2.service_asset OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16518)
-- Name: service_contact; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.service_contact (
    service_id integer NOT NULL,
    person_id integer NOT NULL,
    contact_type character varying(50) NOT NULL,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_service_contact_type_not_blank CHECK ((btrim((contact_type)::text) <> ''::text))
);


ALTER TABLE pw_nis2.service_contact OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16561)
-- Name: service_history; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.service_history (
    history_id integer NOT NULL,
    service_id integer NOT NULL,
    company_id integer NOT NULL,
    owner_person_id integer,
    service_code character varying(50),
    service_name character varying(200) NOT NULL,
    description text,
    criticality_level character varying(20) NOT NULL,
    service_status character varying(20) NOT NULL,
    confidentiality_impact character varying(20),
    integrity_impact character varying(20),
    availability_impact character varying(20),
    acn_profile_section character varying(100),
    operation_type character varying(10) NOT NULL,
    changed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    changed_by character varying(100),
    CONSTRAINT chk_service_history_criticality CHECK (((criticality_level)::text = ANY ((ARRAY['basso'::character varying, 'medio'::character varying, 'alto'::character varying, 'critico'::character varying])::text[]))),
    CONSTRAINT chk_service_history_operation CHECK (((operation_type)::text = ANY ((ARRAY['INSERT'::character varying, 'UPDATE'::character varying, 'DELETE'::character varying])::text[]))),
    CONSTRAINT chk_service_history_status CHECK (((service_status)::text = ANY ((ARRAY['attivo'::character varying, 'sospeso'::character varying, 'dismesso'::character varying])::text[])))
);


ALTER TABLE pw_nis2.service_history OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16560)
-- Name: service_history_history_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.service_history ALTER COLUMN history_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.service_history_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 16436)
-- Name: service_service_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.service ALTER COLUMN service_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.service_service_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 16486)
-- Name: supplier; Type: TABLE; Schema: pw_nis2; Owner: postgres
--

CREATE TABLE pw_nis2.supplier (
    supplier_id integer NOT NULL,
    supplier_name character varying(200) NOT NULL,
    supplier_type character varying(100),
    tax_code character varying(30),
    country character varying(100),
    city character varying(100),
    address_line character varying(255),
    contact_email character varying(255),
    contact_phone character varying(50),
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_supplier_name_not_blank CHECK ((btrim((supplier_name)::text) <> ''::text))
);


ALTER TABLE pw_nis2.supplier OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16485)
-- Name: supplier_supplier_id_seq; Type: SEQUENCE; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE pw_nis2.supplier ALTER COLUMN supplier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME pw_nis2.supplier_supplier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 248 (class 1259 OID 16781)
-- Name: vw_acn_profile_export; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_acn_profile_export AS
 SELECT c.company_id,
    c.company_name AS azienda,
    c.tax_code AS codice_fiscale_azienda,
    s.service_id,
    s.service_code AS codice_servizio,
    s.service_name AS servizio,
    s.criticality_level AS criticita_servizio,
    s.service_status AS stato_servizio,
    s.acn_profile_section AS sezione_profilo_acn,
    a.asset_id,
    a.asset_code AS codice_asset,
    a.asset_name AS asset,
    a.asset_type AS tipo_asset,
    a.criticality_level AS criticita_asset,
    sa.relation_type AS relazione_servizio_asset,
    sup.supplier_id,
    sup.supplier_name AS fornitore_terzo,
    sup.supplier_type AS tipo_fornitore,
    d.dependency_type AS tipo_dipendenza,
    d.criticality_level AS criticita_dipendenza,
    d.is_single_point AS punto_singolo_di_guasto,
    p.person_id AS contatto_id,
    (((p.first_name)::text || ' '::text) || (p.last_name)::text) AS punto_di_contatto,
    r.role_name AS ruolo_contatto,
    p.email AS email_contatto,
    p.phone AS telefono_contatto
   FROM ((((((((pw_nis2.company c
     JOIN pw_nis2.service s ON ((c.company_id = s.company_id)))
     LEFT JOIN pw_nis2.service_asset sa ON ((s.service_id = sa.service_id)))
     LEFT JOIN pw_nis2.asset a ON ((sa.asset_id = a.asset_id)))
     LEFT JOIN pw_nis2.dependency d ON ((s.service_id = d.service_id)))
     LEFT JOIN pw_nis2.supplier sup ON ((d.supplier_id = sup.supplier_id)))
     LEFT JOIN pw_nis2.service_contact sc ON ((s.service_id = sc.service_id)))
     LEFT JOIN pw_nis2.person p ON ((sc.person_id = p.person_id)))
     LEFT JOIN pw_nis2.role r ON ((p.role_id = r.role_id)))
  ORDER BY c.company_name, s.service_name, a.asset_name, sup.supplier_name, (((p.first_name)::text || ' '::text) || (p.last_name)::text);


ALTER VIEW pw_nis2.vw_acn_profile_export OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 16761)
-- Name: vw_company_services; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_company_services AS
 SELECT c.company_id,
    c.company_name,
    s.service_id,
    s.service_code,
    s.service_name,
    s.description,
    s.criticality_level,
    s.service_status,
    s.confidentiality_impact,
    s.integrity_impact,
    s.availability_impact,
    s.acn_profile_section,
    (((p.first_name)::text || ' '::text) || (p.last_name)::text) AS service_owner,
    p.email AS service_owner_email
   FROM ((pw_nis2.company c
     JOIN pw_nis2.service s ON ((c.company_id = s.company_id)))
     LEFT JOIN pw_nis2.person p ON ((s.owner_person_id = p.person_id)))
  ORDER BY c.company_name, s.service_name;


ALTER VIEW pw_nis2.vw_company_services OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 16756)
-- Name: vw_critical_assets_by_company; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_critical_assets_by_company AS
 SELECT c.company_id,
    c.company_name,
    a.asset_id,
    a.asset_code,
    a.asset_name,
    a.asset_type,
    a.criticality_level,
    a.asset_status,
    a.location,
    (((p.first_name)::text || ' '::text) || (p.last_name)::text) AS asset_owner,
    p.email AS asset_owner_email
   FROM ((pw_nis2.company c
     JOIN pw_nis2.asset a ON ((c.company_id = a.company_id)))
     LEFT JOIN pw_nis2.person p ON ((a.owner_person_id = p.person_id)))
  WHERE ((a.criticality_level)::text = ANY ((ARRAY['alto'::character varying, 'critico'::character varying])::text[]))
  ORDER BY c.company_name,
        CASE a.criticality_level
            WHEN 'critico'::text THEN 1
            WHEN 'alto'::text THEN 2
            ELSE 3
        END, a.asset_name;


ALTER VIEW pw_nis2.vw_critical_assets_by_company OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 16776)
-- Name: vw_service_asset_map; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_service_asset_map AS
 SELECT c.company_id,
    c.company_name,
    s.service_id,
    s.service_code,
    s.service_name,
    a.asset_id,
    a.asset_code,
    a.asset_name,
    a.asset_type,
    a.criticality_level AS asset_criticality,
    sa.relation_type,
    sa.notes
   FROM (((pw_nis2.company c
     JOIN pw_nis2.service s ON ((c.company_id = s.company_id)))
     JOIN pw_nis2.service_asset sa ON ((s.service_id = sa.service_id)))
     JOIN pw_nis2.asset a ON ((sa.asset_id = a.asset_id)))
  ORDER BY c.company_name, s.service_name, a.asset_name;


ALTER VIEW pw_nis2.vw_service_asset_map OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 16771)
-- Name: vw_service_contact_points; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_service_contact_points AS
 SELECT c.company_id,
    c.company_name,
    s.service_id,
    s.service_code,
    s.service_name,
    sc.contact_type,
    p.person_id,
    (((p.first_name)::text || ' '::text) || (p.last_name)::text) AS contact_name,
    r.role_name,
    p.email,
    p.phone,
    p.is_active
   FROM ((((pw_nis2.company c
     JOIN pw_nis2.service s ON ((c.company_id = s.company_id)))
     JOIN pw_nis2.service_contact sc ON ((s.service_id = sc.service_id)))
     JOIN pw_nis2.person p ON ((sc.person_id = p.person_id)))
     LEFT JOIN pw_nis2.role r ON ((p.role_id = r.role_id)))
  ORDER BY c.company_name, s.service_name, sc.contact_type, (((p.first_name)::text || ' '::text) || (p.last_name)::text);


ALTER VIEW pw_nis2.vw_service_contact_points OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16766)
-- Name: vw_service_dependencies; Type: VIEW; Schema: pw_nis2; Owner: postgres
--

CREATE VIEW pw_nis2.vw_service_dependencies AS
 SELECT c.company_id,
    c.company_name,
    s.service_id,
    s.service_code,
    s.service_name,
    d.dependency_id,
    d.dependency_type,
    d.dependency_description,
    d.criticality_level AS dependency_criticality,
    d.is_single_point,
    sup.supplier_id,
    sup.supplier_name,
    sup.supplier_type,
    sup.country AS supplier_country,
    sup.contact_email AS supplier_contact_email,
    sup.contact_phone AS supplier_contact_phone
   FROM (((pw_nis2.company c
     JOIN pw_nis2.service s ON ((c.company_id = s.company_id)))
     JOIN pw_nis2.dependency d ON ((s.service_id = d.service_id)))
     JOIN pw_nis2.supplier sup ON ((d.supplier_id = sup.supplier_id)))
  ORDER BY c.company_name, s.service_name, sup.supplier_name;


ALTER VIEW pw_nis2.vw_service_dependencies OWNER TO postgres;

--
-- TOC entry 5259 (class 0 OID 16455)
-- Dependencies: 229
-- Data for Name: asset; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.asset (asset_id, company_id, owner_person_id, asset_code, asset_name, asset_type, description, criticality_level, asset_status, location, serial_number, vendor_name, model_name, confidentiality_impact, integrity_impact, availability_impact, created_at, updated_at) FROM stdin;
1	1	1	AST-AD-001	Cluster Web Frontend	hardware	Nodo front-end dedicato ai servizi web esterni	alto	attivo	Data Center Primario Milano	SN-AD-WEB-001	Dell	PowerEdge R760	medio	alto	alto	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	1	1	AST-AD-002	Database Clienti	database	Base dati dei clienti e delle richieste operative	critico	attivo	Data Center Primario Milano	SN-AD-DB-001	PostgreSQL Community	PostgreSQL 16	critico	alto	critico	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
3	1	2	AST-AD-003	Firewall Perimetrale	rete	Sistema di protezione e segmentazione traffico	alto	attivo	Sede Milano	SN-AD-FW-001	Fortinet	FortiGate 200F	alto	alto	alto	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
4	1	4	AST-AD-004	Repository Documentale Policy	documento	Archivio documentale delle policy di sicurezza e continuita operativa	medio	attivo	Archivio documentale interno	DOC-AD-POL-001	Microsoft	SharePoint Online	alto	medio	medio	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
5	2	8	AST-BS-001	Application Server Referti	hardware	Server applicativo dedicato alla piattaforma referti	critico	attivo	Data Center Bologna	SN-BS-APP-001	HPE	ProLiant DL380	alto	alto	critico	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
6	2	8	AST-BS-002	Database Referti Clinici	database	Archivio relazionale dei referti pubblicati	critico	attivo	Data Center Bologna	SN-BS-DB-001	PostgreSQL Community	PostgreSQL 16	critico	critico	critico	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
7	2	5	AST-BS-003	Bilanciatore di Carico	rete	Apparato per distribuzione traffico verso i nodi applicativi	alto	attivo	Data Center Bologna	SN-BS-LB-001	F5	BIG-IP Virtual Edition	medio	alto	alto	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
8	2	6	AST-BS-004	Servizio Backup Remoto	servizio_esterno	Servizio esterno di replica e backup cifrato	alto	attivo	Cloud esterno	EXT-BS-BCK-001	Cloud Nexus Italia S.p.A.	Object Storage Backup	alto	alto	alto	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5266 (class 0 OID 16530)
-- Dependencies: 236
-- Data for Name: asset_contact; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.asset_contact (asset_id, person_id, contact_type, notes, created_at) FROM stdin;
2	1	asset_owner	Responsabile del database clienti	2026-04-06 03:37:31.241407
3	2	security_contact	Contatto per apparati di sicurezza	2026-04-06 03:37:31.241407
6	8	asset_owner	Responsabile del database clinico	2026-04-06 03:37:31.241407
8	6	security_contact	Contatto per servizio di backup esterno	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5268 (class 0 OID 16543)
-- Dependencies: 238
-- Data for Name: asset_history; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.asset_history (history_id, asset_id, company_id, owner_person_id, asset_code, asset_name, asset_type, description, criticality_level, asset_status, location, serial_number, vendor_name, model_name, confidentiality_impact, integrity_impact, availability_impact, operation_type, changed_at, changed_by) FROM stdin;
1	1	1	1	AST-AD-001	Cluster Web Frontend	hardware	Nodo front-end dedicato ai servizi web esterni	alto	attivo	Data Center Primario Milano	SN-AD-WEB-001	Dell	PowerEdge R760	medio	alto	alto	INSERT	2026-04-06 03:37:31.241407	postgres
2	2	1	1	AST-AD-002	Database Clienti	database	Base dati dei clienti e delle richieste operative	critico	attivo	Data Center Primario Milano	SN-AD-DB-001	PostgreSQL Community	PostgreSQL 16	critico	alto	critico	INSERT	2026-04-06 03:37:31.241407	postgres
3	3	1	2	AST-AD-003	Firewall Perimetrale	rete	Sistema di protezione e segmentazione traffico	alto	attivo	Sede Milano	SN-AD-FW-001	Fortinet	FortiGate 200F	alto	alto	alto	INSERT	2026-04-06 03:37:31.241407	postgres
4	4	1	4	AST-AD-004	Repository Documentale Policy	documento	Archivio documentale delle policy di sicurezza e continuita operativa	medio	attivo	Archivio documentale interno	DOC-AD-POL-001	Microsoft	SharePoint Online	alto	medio	medio	INSERT	2026-04-06 03:37:31.241407	postgres
5	5	2	8	AST-BS-001	Application Server Referti	hardware	Server applicativo dedicato alla piattaforma referti	critico	attivo	Data Center Bologna	SN-BS-APP-001	HPE	ProLiant DL380	alto	alto	critico	INSERT	2026-04-06 03:37:31.241407	postgres
6	6	2	8	AST-BS-002	Database Referti Clinici	database	Archivio relazionale dei referti pubblicati	critico	attivo	Data Center Bologna	SN-BS-DB-001	PostgreSQL Community	PostgreSQL 16	critico	critico	critico	INSERT	2026-04-06 03:37:31.241407	postgres
7	7	2	5	AST-BS-003	Bilanciatore di Carico	rete	Apparato per distribuzione traffico verso i nodi applicativi	alto	attivo	Data Center Bologna	SN-BS-LB-001	F5	BIG-IP Virtual Edition	medio	alto	alto	INSERT	2026-04-06 03:37:31.241407	postgres
8	8	2	6	AST-BS-004	Servizio Backup Remoto	servizio_esterno	Servizio esterno di replica e backup cifrato	alto	attivo	Cloud esterno	EXT-BS-BCK-001	Cloud Nexus Italia S.p.A.	Object Storage Backup	alto	alto	alto	INSERT	2026-04-06 03:37:31.241407	postgres
\.


--
-- TOC entry 5251 (class 0 OID 16391)
-- Dependencies: 221
-- Data for Name: company; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.company (company_id, company_name, tax_code, vat_number, sector, country, city, address_line, created_at, updated_at) FROM stdin;
1	Alpha Digital S.p.A.	12345678901	IT12345678901	Servizi digitali e infrastrutture ICT	Italia	Milano	Via dell Innovazione 25	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	Beta Salute Digitale S.r.l.	10987654321	IT10987654321	Servizi software per il settore sanitario	Italia	Bologna	Via della Sicurezza 12	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5264 (class 0 OID 16500)
-- Dependencies: 234
-- Data for Name: dependency; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.dependency (dependency_id, service_id, supplier_id, dependency_type, dependency_description, criticality_level, is_single_point, notes, created_at, updated_at) FROM stdin;
1	1	1	Cloud hosting	Servizi IaaS utilizzati per hosting e backup del portale clienti	alto	t	Dipendenza rilevante per disponibilita del servizio	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	3	2	Posta elettronica gestita	Erogazione e protezione della posta elettronica aziendale	alto	t	Provider unico per posta protetta	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
3	1	3	Gestione rete e sicurezza	Monitoraggio apparati di rete e supporto firewall	medio	f	Supporto specialistico H24	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
4	4	4	Disaster recovery	Replica dati e piano di ripristino del servizio referti	critico	t	Dipendenza essenziale per continuita operativa	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
5	5	1	Cloud hosting	Ambiente cloud per moduli accessori del sistema prenotazioni	alto	f	Servizio in ambiente ridondato	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5255 (class 0 OID 16418)
-- Dependencies: 225
-- Data for Name: person; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.person (person_id, company_id, role_id, first_name, last_name, email, phone, is_active, notes, created_at, updated_at) FROM stdin;
1	1	1	Marco	Rinaldi	marco.rinaldi@alphadigital.it	+39-02-5551001	t	Responsabile infrastrutture centrali	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	1	2	Elena	Conti	elena.conti@alphadigital.it	+39-02-5551002	t	Referente NIS2 e sicurezza	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
3	1	3	Paolo	Ferri	paolo.ferri@alphadigital.it	+39-02-5551003	t	Responsabile dei servizi digitali verso clienti	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
4	1	6	Sara	Leoni	sara.leoni@alphadigital.it	+39-02-5551004	t	Referente per continuita operativa ed escalation	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
5	2	1	Luca	Galli	luca.galli@betasalute.it	+39-051-4402001	t	Responsabile infrastruttura applicativa	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
6	2	2	Giulia	Neri	giulia.neri@betasalute.it	+39-051-4402002	t	Referente sicurezza e compliance	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
7	2	3	Andrea	Villa	andrea.villa@betasalute.it	+39-051-4402003	t	Responsabile servizi clinici digitali	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
8	2	4	Marta	Bellucci	marta.bellucci@betasalute.it	+39-051-4402004	t	Responsabile degli asset applicativi	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5272 (class 0 OID 16578)
-- Dependencies: 242
-- Data for Name: registration_log; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.registration_log (log_id, entity_name, record_identifier, action_type, action_timestamp, action_by, notes) FROM stdin;
1	service	1	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo servizio
2	service	2	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo servizio
3	service	3	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo servizio
4	service	4	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo servizio
5	service	5	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo servizio
6	asset	1	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
7	asset	2	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
8	asset	3	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
9	asset	4	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
10	asset	5	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
11	asset	6	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
12	asset	7	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
13	asset	8	INSERT	2026-04-06 03:37:31.241407	postgres	Inserimento nuovo asset
\.


--
-- TOC entry 5253 (class 0 OID 16406)
-- Dependencies: 223
-- Data for Name: role; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.role (role_id, role_name, role_description, created_at) FROM stdin;
1	Responsabile IT	Responsabile dell infrastruttura informatica aziendale	2026-04-06 03:37:31.241407
2	Responsabile Sicurezza	Referente per sicurezza informatica e conformita	2026-04-06 03:37:31.241407
3	Service Owner	Responsabile funzionale del servizio	2026-04-06 03:37:31.241407
4	Asset Owner	Responsabile del singolo asset	2026-04-06 03:37:31.241407
5	Referente Fornitore	Punto di contatto verso il fornitore terzo	2026-04-06 03:37:31.241407
6	Responsabile Continuita Operativa	Referente per continuita e ripristino servizi	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5257 (class 0 OID 16437)
-- Dependencies: 227
-- Data for Name: service; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.service (service_id, company_id, owner_person_id, service_code, service_name, description, criticality_level, service_status, confidentiality_impact, integrity_impact, availability_impact, acn_profile_section, created_at, updated_at) FROM stdin;
1	1	3	SVC-AD-001	Portale Clienti	Servizio web per accesso clienti, ticket e gestione richieste	critico	attivo	alto	alto	critico	Servizi essenziali e canali digitali	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	1	1	SVC-AD-002	Sistema ERP	Servizio gestionale per amministrazione, acquisti e controllo processi	alto	attivo	alto	alto	alto	Servizi di supporto operativi	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
3	1	2	SVC-AD-003	Posta Elettronica Aziendale	Servizio di comunicazione interna ed esterna protetto	alto	attivo	alto	medio	alto	Servizi di comunicazione	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
4	2	7	SVC-BS-001	Piattaforma Referti Online	Pubblicazione e consultazione referti per strutture sanitarie convenzionate	critico	attivo	critico	alto	critico	Servizi digitali sanitari	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
5	2	5	SVC-BS-002	Sistema Prenotazioni	Gestione prenotazioni e agende di strutture collegate	alto	attivo	alto	alto	alto	Servizi digitali operativi	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5260 (class 0 OID 16473)
-- Dependencies: 230
-- Data for Name: service_asset; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.service_asset (service_id, asset_id, relation_type, notes, created_at) FROM stdin;
1	1	supporta	Il cluster web espone il portale clienti	2026-04-06 03:37:31.241407
1	2	dipende_da	Il portale utilizza il database clienti	2026-04-06 03:37:31.241407
1	3	protetto_da	Protezione perimetrale del servizio	2026-04-06 03:37:31.241407
2	2	dipende_da	ERP condivide il database clienti/gestionale	2026-04-06 03:37:31.241407
3	3	protetto_da	Protezione perimetrale del servizio di posta	2026-04-06 03:37:31.241407
4	5	ospitato_su	La piattaforma referti e ospitata sul server applicativo	2026-04-06 03:37:31.241407
4	6	dipende_da	Persistenza dei referti clinici	2026-04-06 03:37:31.241407
4	7	bilanciato_da	Il traffico e distribuito dal bilanciatore	2026-04-06 03:37:31.241407
4	8	replicato_su	Backup e replica esterna	2026-04-06 03:37:31.241407
5	7	bilanciato_da	Bilanciamento delle richieste di prenotazione	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5265 (class 0 OID 16518)
-- Dependencies: 235
-- Data for Name: service_contact; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.service_contact (service_id, person_id, contact_type, notes, created_at) FROM stdin;
1	3	service_owner	Responsabile principale del servizio	2026-04-06 03:37:31.241407
1	2	security_contact	Referente sicurezza	2026-04-06 03:37:31.241407
1	4	escalation_contact	Contatto continuita operativa	2026-04-06 03:37:31.241407
3	2	security_contact	Presidio sicurezza del servizio di posta	2026-04-06 03:37:31.241407
4	7	service_owner	Responsabile principale del servizio	2026-04-06 03:37:31.241407
4	6	security_contact	Referente sicurezza e conformita	2026-04-06 03:37:31.241407
5	5	technical_contact	Responsabile tecnico del servizio	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5270 (class 0 OID 16561)
-- Dependencies: 240
-- Data for Name: service_history; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.service_history (history_id, service_id, company_id, owner_person_id, service_code, service_name, description, criticality_level, service_status, confidentiality_impact, integrity_impact, availability_impact, acn_profile_section, operation_type, changed_at, changed_by) FROM stdin;
1	1	1	3	SVC-AD-001	Portale Clienti	Servizio web per accesso clienti, ticket e gestione richieste	critico	attivo	alto	alto	critico	Servizi essenziali e canali digitali	INSERT	2026-04-06 03:37:31.241407	postgres
2	2	1	1	SVC-AD-002	Sistema ERP	Servizio gestionale per amministrazione, acquisti e controllo processi	alto	attivo	alto	alto	alto	Servizi di supporto operativi	INSERT	2026-04-06 03:37:31.241407	postgres
3	3	1	2	SVC-AD-003	Posta Elettronica Aziendale	Servizio di comunicazione interna ed esterna protetto	alto	attivo	alto	medio	alto	Servizi di comunicazione	INSERT	2026-04-06 03:37:31.241407	postgres
4	4	2	7	SVC-BS-001	Piattaforma Referti Online	Pubblicazione e consultazione referti per strutture sanitarie convenzionate	critico	attivo	critico	alto	critico	Servizi digitali sanitari	INSERT	2026-04-06 03:37:31.241407	postgres
5	5	2	5	SVC-BS-002	Sistema Prenotazioni	Gestione prenotazioni e agende di strutture collegate	alto	attivo	alto	alto	alto	Servizi digitali operativi	INSERT	2026-04-06 03:37:31.241407	postgres
\.


--
-- TOC entry 5262 (class 0 OID 16486)
-- Dependencies: 232
-- Data for Name: supplier; Type: TABLE DATA; Schema: pw_nis2; Owner: postgres
--

COPY pw_nis2.supplier (supplier_id, supplier_name, supplier_type, tax_code, country, city, address_line, contact_email, contact_phone, notes, created_at, updated_at) FROM stdin;
1	Cloud Nexus Italia S.p.A.	Cloud Provider	80011122233	Italia	Roma	Via Data Center 8	support@cloudnexus.it	+39-06-7003001	Fornitore IaaS e backup remoto	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
2	MailSecure Europe Ltd	Provider Posta e Sicurezza Email	EU5544332211	Irlanda	Dublino	18 Security Park	enterprise@mailsecure.eu	+353-1-7004001	Servizi di posta elettronica protetta	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
3	NetShield S.r.l.	Servizi di rete e firewall gestito	70022233344	Italia	Torino	Corso Rete Sicura 44	noc@netshield.it	+39-011-7005001	Gestione apparati di rete e monitoraggio	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
4	DataArchive S.p.A.	Servizi di conservazione e disaster recovery	60033344455	Italia	Verona	Via Ripristino 77	operations@dataarchive.it	+39-045-7006001	Conservazione, replica e ripristino	2026-04-06 03:37:31.241407	2026-04-06 03:37:31.241407
\.


--
-- TOC entry 5278 (class 0 OID 0)
-- Dependencies: 228
-- Name: asset_asset_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.asset_asset_id_seq', 8, true);


--
-- TOC entry 5279 (class 0 OID 0)
-- Dependencies: 237
-- Name: asset_history_history_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.asset_history_history_id_seq', 9, true);


--
-- TOC entry 5280 (class 0 OID 0)
-- Dependencies: 220
-- Name: company_company_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.company_company_id_seq', 2, true);


--
-- TOC entry 5281 (class 0 OID 0)
-- Dependencies: 233
-- Name: dependency_dependency_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.dependency_dependency_id_seq', 5, true);


--
-- TOC entry 5282 (class 0 OID 0)
-- Dependencies: 224
-- Name: person_person_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.person_person_id_seq', 8, true);


--
-- TOC entry 5283 (class 0 OID 0)
-- Dependencies: 241
-- Name: registration_log_log_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.registration_log_log_id_seq', 15, true);


--
-- TOC entry 5284 (class 0 OID 0)
-- Dependencies: 222
-- Name: role_role_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.role_role_id_seq', 6, true);


--
-- TOC entry 5285 (class 0 OID 0)
-- Dependencies: 239
-- Name: service_history_history_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.service_history_history_id_seq', 6, true);


--
-- TOC entry 5286 (class 0 OID 0)
-- Dependencies: 226
-- Name: service_service_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.service_service_id_seq', 5, true);


--
-- TOC entry 5287 (class 0 OID 0)
-- Dependencies: 231
-- Name: supplier_supplier_id_seq; Type: SEQUENCE SET; Schema: pw_nis2; Owner: postgres
--

SELECT pg_catalog.setval('pw_nis2.supplier_supplier_id_seq', 4, true);


--
-- TOC entry 5058 (class 2606 OID 16541)
-- Name: asset_contact asset_contact_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset_contact
    ADD CONSTRAINT asset_contact_pkey PRIMARY KEY (asset_id, person_id, contact_type);


--
-- TOC entry 5062 (class 2606 OID 16559)
-- Name: asset_history asset_history_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset_history
    ADD CONSTRAINT asset_history_pkey PRIMARY KEY (history_id);


--
-- TOC entry 5028 (class 2606 OID 16472)
-- Name: asset asset_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset
    ADD CONSTRAINT asset_pkey PRIMARY KEY (asset_id);


--
-- TOC entry 5001 (class 2606 OID 16404)
-- Name: company company_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.company
    ADD CONSTRAINT company_pkey PRIMARY KEY (company_id);


--
-- TOC entry 5048 (class 2606 OID 16517)
-- Name: dependency dependency_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.dependency
    ADD CONSTRAINT dependency_pkey PRIMARY KEY (dependency_id);


--
-- TOC entry 5015 (class 2606 OID 16435)
-- Name: person person_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.person
    ADD CONSTRAINT person_pkey PRIMARY KEY (person_id);


--
-- TOC entry 5072 (class 2606 OID 16590)
-- Name: registration_log registration_log_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.registration_log
    ADD CONSTRAINT registration_log_pkey PRIMARY KEY (log_id);


--
-- TOC entry 5007 (class 2606 OID 16416)
-- Name: role role_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.role
    ADD CONSTRAINT role_pkey PRIMARY KEY (role_id);


--
-- TOC entry 5040 (class 2606 OID 16484)
-- Name: service_asset service_asset_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_asset
    ADD CONSTRAINT service_asset_pkey PRIMARY KEY (service_id, asset_id);


--
-- TOC entry 5056 (class 2606 OID 16529)
-- Name: service_contact service_contact_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_contact
    ADD CONSTRAINT service_contact_pkey PRIMARY KEY (service_id, person_id, contact_type);


--
-- TOC entry 5068 (class 2606 OID 16576)
-- Name: service_history service_history_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_history
    ADD CONSTRAINT service_history_pkey PRIMARY KEY (history_id);


--
-- TOC entry 5024 (class 2606 OID 16453)
-- Name: service service_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service
    ADD CONSTRAINT service_pkey PRIMARY KEY (service_id);


--
-- TOC entry 5044 (class 2606 OID 16498)
-- Name: supplier supplier_pkey; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.supplier
    ADD CONSTRAINT supplier_pkey PRIMARY KEY (supplier_id);


--
-- TOC entry 5036 (class 2606 OID 16603)
-- Name: asset uq_asset_company_code; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset
    ADD CONSTRAINT uq_asset_company_code UNIQUE (company_id, asset_code);


--
-- TOC entry 5003 (class 2606 OID 16593)
-- Name: company uq_company_tax_code; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.company
    ADD CONSTRAINT uq_company_tax_code UNIQUE (tax_code);


--
-- TOC entry 5005 (class 2606 OID 16595)
-- Name: company uq_company_vat_number; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.company
    ADD CONSTRAINT uq_company_vat_number UNIQUE (vat_number);


--
-- TOC entry 5017 (class 2606 OID 16599)
-- Name: person uq_person_company_email; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.person
    ADD CONSTRAINT uq_person_company_email UNIQUE (company_id, email);


--
-- TOC entry 5009 (class 2606 OID 16597)
-- Name: role uq_role_name; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.role
    ADD CONSTRAINT uq_role_name UNIQUE (role_name);


--
-- TOC entry 5026 (class 2606 OID 16601)
-- Name: service uq_service_company_code; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service
    ADD CONSTRAINT uq_service_company_code UNIQUE (company_id, service_code);


--
-- TOC entry 5046 (class 2606 OID 16605)
-- Name: supplier uq_supplier_tax_code; Type: CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.supplier
    ADD CONSTRAINT uq_supplier_tax_code UNIQUE (tax_code);


--
-- TOC entry 5029 (class 1259 OID 16717)
-- Name: idx_asset_company_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_company_id ON pw_nis2.asset USING btree (company_id);


--
-- TOC entry 5059 (class 1259 OID 16733)
-- Name: idx_asset_contact_person_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_contact_person_id ON pw_nis2.asset_contact USING btree (person_id);


--
-- TOC entry 5060 (class 1259 OID 16734)
-- Name: idx_asset_contact_type; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_contact_type ON pw_nis2.asset_contact USING btree (contact_type);


--
-- TOC entry 5030 (class 1259 OID 16719)
-- Name: idx_asset_criticality_level; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_criticality_level ON pw_nis2.asset USING btree (criticality_level);


--
-- TOC entry 5063 (class 1259 OID 16735)
-- Name: idx_asset_history_asset_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_history_asset_id ON pw_nis2.asset_history USING btree (asset_id);


--
-- TOC entry 5064 (class 1259 OID 16736)
-- Name: idx_asset_history_changed_at; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_history_changed_at ON pw_nis2.asset_history USING btree (changed_at);


--
-- TOC entry 5031 (class 1259 OID 16722)
-- Name: idx_asset_name; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_name ON pw_nis2.asset USING btree (asset_name);


--
-- TOC entry 5032 (class 1259 OID 16718)
-- Name: idx_asset_owner_person_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_owner_person_id ON pw_nis2.asset USING btree (owner_person_id);


--
-- TOC entry 5033 (class 1259 OID 16720)
-- Name: idx_asset_status; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_status ON pw_nis2.asset USING btree (asset_status);


--
-- TOC entry 5034 (class 1259 OID 16721)
-- Name: idx_asset_type; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_asset_type ON pw_nis2.asset USING btree (asset_type);


--
-- TOC entry 5049 (class 1259 OID 16729)
-- Name: idx_dependency_criticality; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_dependency_criticality ON pw_nis2.dependency USING btree (criticality_level);


--
-- TOC entry 5050 (class 1259 OID 16727)
-- Name: idx_dependency_service_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_dependency_service_id ON pw_nis2.dependency USING btree (service_id);


--
-- TOC entry 5051 (class 1259 OID 16730)
-- Name: idx_dependency_single_point; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_dependency_single_point ON pw_nis2.dependency USING btree (is_single_point);


--
-- TOC entry 5052 (class 1259 OID 16728)
-- Name: idx_dependency_supplier_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_dependency_supplier_id ON pw_nis2.dependency USING btree (supplier_id);


--
-- TOC entry 5010 (class 1259 OID 16708)
-- Name: idx_person_company_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_person_company_id ON pw_nis2.person USING btree (company_id);


--
-- TOC entry 5011 (class 1259 OID 16711)
-- Name: idx_person_is_active; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_person_is_active ON pw_nis2.person USING btree (is_active);


--
-- TOC entry 5012 (class 1259 OID 16710)
-- Name: idx_person_last_name; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_person_last_name ON pw_nis2.person USING btree (last_name);


--
-- TOC entry 5013 (class 1259 OID 16709)
-- Name: idx_person_role_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_person_role_id ON pw_nis2.person USING btree (role_id);


--
-- TOC entry 5069 (class 1259 OID 16739)
-- Name: idx_registration_log_entity; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_registration_log_entity ON pw_nis2.registration_log USING btree (entity_name);


--
-- TOC entry 5070 (class 1259 OID 16740)
-- Name: idx_registration_log_timestamp; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_registration_log_timestamp ON pw_nis2.registration_log USING btree (action_timestamp);


--
-- TOC entry 5037 (class 1259 OID 16723)
-- Name: idx_service_asset_asset_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_asset_asset_id ON pw_nis2.service_asset USING btree (asset_id);


--
-- TOC entry 5038 (class 1259 OID 16724)
-- Name: idx_service_asset_relation_type; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_asset_relation_type ON pw_nis2.service_asset USING btree (relation_type);


--
-- TOC entry 5018 (class 1259 OID 16712)
-- Name: idx_service_company_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_company_id ON pw_nis2.service USING btree (company_id);


--
-- TOC entry 5053 (class 1259 OID 16731)
-- Name: idx_service_contact_person_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_contact_person_id ON pw_nis2.service_contact USING btree (person_id);


--
-- TOC entry 5054 (class 1259 OID 16732)
-- Name: idx_service_contact_type; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_contact_type ON pw_nis2.service_contact USING btree (contact_type);


--
-- TOC entry 5019 (class 1259 OID 16714)
-- Name: idx_service_criticality_level; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_criticality_level ON pw_nis2.service USING btree (criticality_level);


--
-- TOC entry 5065 (class 1259 OID 16738)
-- Name: idx_service_history_changed_at; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_history_changed_at ON pw_nis2.service_history USING btree (changed_at);


--
-- TOC entry 5066 (class 1259 OID 16737)
-- Name: idx_service_history_service_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_history_service_id ON pw_nis2.service_history USING btree (service_id);


--
-- TOC entry 5020 (class 1259 OID 16716)
-- Name: idx_service_name; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_name ON pw_nis2.service USING btree (service_name);


--
-- TOC entry 5021 (class 1259 OID 16713)
-- Name: idx_service_owner_person_id; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_owner_person_id ON pw_nis2.service USING btree (owner_person_id);


--
-- TOC entry 5022 (class 1259 OID 16715)
-- Name: idx_service_status; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_service_status ON pw_nis2.service USING btree (service_status);


--
-- TOC entry 5041 (class 1259 OID 16725)
-- Name: idx_supplier_name; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_supplier_name ON pw_nis2.supplier USING btree (supplier_name);


--
-- TOC entry 5042 (class 1259 OID 16726)
-- Name: idx_supplier_type; Type: INDEX; Schema: pw_nis2; Owner: postgres
--

CREATE INDEX idx_supplier_type ON pw_nis2.supplier USING btree (supplier_type);


--
-- TOC entry 5092 (class 2620 OID 16754)
-- Name: asset trg_asset_history; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_asset_history AFTER INSERT OR DELETE OR UPDATE ON pw_nis2.asset FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_log_asset_history();


--
-- TOC entry 5093 (class 2620 OID 16755)
-- Name: asset trg_asset_registration_log; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_asset_registration_log AFTER INSERT OR DELETE OR UPDATE ON pw_nis2.asset FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_registration_log_asset();


--
-- TOC entry 5094 (class 2620 OID 16745)
-- Name: asset trg_asset_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_asset_set_updated_at BEFORE UPDATE ON pw_nis2.asset FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5087 (class 2620 OID 16742)
-- Name: company trg_company_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_company_set_updated_at BEFORE UPDATE ON pw_nis2.company FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5096 (class 2620 OID 16747)
-- Name: dependency trg_dependency_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_dependency_set_updated_at BEFORE UPDATE ON pw_nis2.dependency FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5088 (class 2620 OID 16743)
-- Name: person trg_person_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_person_set_updated_at BEFORE UPDATE ON pw_nis2.person FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5089 (class 2620 OID 16752)
-- Name: service trg_service_history; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_service_history AFTER INSERT OR DELETE OR UPDATE ON pw_nis2.service FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_log_service_history();


--
-- TOC entry 5090 (class 2620 OID 16753)
-- Name: service trg_service_registration_log; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_service_registration_log AFTER INSERT OR DELETE OR UPDATE ON pw_nis2.service FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_registration_log_service();


--
-- TOC entry 5091 (class 2620 OID 16744)
-- Name: service trg_service_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_service_set_updated_at BEFORE UPDATE ON pw_nis2.service FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5095 (class 2620 OID 16746)
-- Name: supplier trg_supplier_set_updated_at; Type: TRIGGER; Schema: pw_nis2; Owner: postgres
--

CREATE TRIGGER trg_supplier_set_updated_at BEFORE UPDATE ON pw_nis2.supplier FOR EACH ROW EXECUTE FUNCTION pw_nis2.fn_set_updated_at();


--
-- TOC entry 5077 (class 2606 OID 16626)
-- Name: asset fk_asset_company; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset
    ADD CONSTRAINT fk_asset_company FOREIGN KEY (company_id) REFERENCES pw_nis2.company(company_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5085 (class 2606 OID 16666)
-- Name: asset_contact fk_asset_contact_asset; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset_contact
    ADD CONSTRAINT fk_asset_contact_asset FOREIGN KEY (asset_id) REFERENCES pw_nis2.asset(asset_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5086 (class 2606 OID 16671)
-- Name: asset_contact fk_asset_contact_person; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset_contact
    ADD CONSTRAINT fk_asset_contact_person FOREIGN KEY (person_id) REFERENCES pw_nis2.person(person_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5078 (class 2606 OID 16631)
-- Name: asset fk_asset_owner_person; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.asset
    ADD CONSTRAINT fk_asset_owner_person FOREIGN KEY (owner_person_id) REFERENCES pw_nis2.person(person_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5081 (class 2606 OID 16646)
-- Name: dependency fk_dependency_service; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.dependency
    ADD CONSTRAINT fk_dependency_service FOREIGN KEY (service_id) REFERENCES pw_nis2.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5082 (class 2606 OID 16651)
-- Name: dependency fk_dependency_supplier; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.dependency
    ADD CONSTRAINT fk_dependency_supplier FOREIGN KEY (supplier_id) REFERENCES pw_nis2.supplier(supplier_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5073 (class 2606 OID 16606)
-- Name: person fk_person_company; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.person
    ADD CONSTRAINT fk_person_company FOREIGN KEY (company_id) REFERENCES pw_nis2.company(company_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5074 (class 2606 OID 16611)
-- Name: person fk_person_role; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.person
    ADD CONSTRAINT fk_person_role FOREIGN KEY (role_id) REFERENCES pw_nis2.role(role_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5079 (class 2606 OID 16641)
-- Name: service_asset fk_service_asset_asset; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_asset
    ADD CONSTRAINT fk_service_asset_asset FOREIGN KEY (asset_id) REFERENCES pw_nis2.asset(asset_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5080 (class 2606 OID 16636)
-- Name: service_asset fk_service_asset_service; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_asset
    ADD CONSTRAINT fk_service_asset_service FOREIGN KEY (service_id) REFERENCES pw_nis2.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5075 (class 2606 OID 16616)
-- Name: service fk_service_company; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service
    ADD CONSTRAINT fk_service_company FOREIGN KEY (company_id) REFERENCES pw_nis2.company(company_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5083 (class 2606 OID 16661)
-- Name: service_contact fk_service_contact_person; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_contact
    ADD CONSTRAINT fk_service_contact_person FOREIGN KEY (person_id) REFERENCES pw_nis2.person(person_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5084 (class 2606 OID 16656)
-- Name: service_contact fk_service_contact_service; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service_contact
    ADD CONSTRAINT fk_service_contact_service FOREIGN KEY (service_id) REFERENCES pw_nis2.service(service_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5076 (class 2606 OID 16621)
-- Name: service fk_service_owner_person; Type: FK CONSTRAINT; Schema: pw_nis2; Owner: postgres
--

ALTER TABLE ONLY pw_nis2.service
    ADD CONSTRAINT fk_service_owner_person FOREIGN KEY (owner_person_id) REFERENCES pw_nis2.person(person_id) ON UPDATE CASCADE ON DELETE SET NULL;


-- Completed on 2026-04-16 12:34:29

--
-- PostgreSQL database dump complete
--

\unrestrict PpOM4YgDrXCdV6w1DoL5nBR9u4ysorXg3XGuGcPvdFG7r65vu7TJAh3sveV9i7a

