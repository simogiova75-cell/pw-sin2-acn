-- =========================================================
-- FILE: 05_views_functions.sql
-- Progetto: Registro centralizzato NIS2 / profilo ACN
-- RDBMS: PostgreSQL
-- Da eseguire dopo: 01_schema.sql, 02_constraints_indexes.sql,
--                   03_history_triggers.sql, 04_seed_data.sql
-- =========================================================

BEGIN;

SET search_path TO pw_nis2;

-- ---------------------------------------------------------
-- 1. VIEW: asset critici per azienda
-- Utile per estrarre gli asset a maggiore impatto
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_critical_assets_by_company AS
SELECT
    c.company_id,
    c.company_name,
    a.asset_id,
    a.asset_code,
    a.asset_name,
    a.asset_type,
    a.criticality_level,
    a.asset_status,
    a.location,
    p.first_name || ' ' || p.last_name AS asset_owner,
    p.email AS asset_owner_email
FROM company c
JOIN asset a
    ON c.company_id = a.company_id
LEFT JOIN person p
    ON a.owner_person_id = p.person_id
WHERE a.criticality_level IN ('alto', 'critico')
ORDER BY
    c.company_name,
    CASE a.criticality_level
        WHEN 'critico' THEN 1
        WHEN 'alto' THEN 2
        ELSE 3
    END,
    a.asset_name;

-- ---------------------------------------------------------
-- 2. VIEW: servizi erogati per azienda
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_company_services AS
SELECT
    c.company_id,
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
    p.first_name || ' ' || p.last_name AS service_owner,
    p.email AS service_owner_email
FROM company c
JOIN service s
    ON c.company_id = s.company_id
LEFT JOIN person p
    ON s.owner_person_id = p.person_id
ORDER BY
    c.company_name,
    s.service_name;

-- ---------------------------------------------------------
-- 3. VIEW: dipendenze da fornitori terzi
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_service_dependencies AS
SELECT
    c.company_id,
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
FROM company c
JOIN service s
    ON c.company_id = s.company_id
JOIN dependency d
    ON s.service_id = d.service_id
JOIN supplier sup
    ON d.supplier_id = sup.supplier_id
ORDER BY
    c.company_name,
    s.service_name,
    sup.supplier_name;

-- ---------------------------------------------------------
-- 4. VIEW: punti di contatto dei servizi
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_service_contact_points AS
SELECT
    c.company_id,
    c.company_name,
    s.service_id,
    s.service_code,
    s.service_name,
    sc.contact_type,
    p.person_id,
    p.first_name || ' ' || p.last_name AS contact_name,
    r.role_name,
    p.email,
    p.phone,
    p.is_active
FROM company c
JOIN service s
    ON c.company_id = s.company_id
JOIN service_contact sc
    ON s.service_id = sc.service_id
JOIN person p
    ON sc.person_id = p.person_id
LEFT JOIN role r
    ON p.role_id = r.role_id
ORDER BY
    c.company_name,
    s.service_name,
    sc.contact_type,
    contact_name;

-- ---------------------------------------------------------
-- 5. VIEW: asset collegati ai servizi
-- Utile per mostrare le relazioni servizio-asset
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_service_asset_map AS
SELECT
    c.company_id,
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
FROM company c
JOIN service s
    ON c.company_id = s.company_id
JOIN service_asset sa
    ON s.service_id = sa.service_id
JOIN asset a
    ON sa.asset_id = a.asset_id
ORDER BY
    c.company_name,
    s.service_name,
    a.asset_name;

-- ---------------------------------------------------------
-- 6. VIEW: export ACN "minimo"
-- Una riga per combinazione servizio / asset / dipendenza / contatto
-- Questa vista e' pensata per essere esportata in CSV
-- ---------------------------------------------------------
CREATE OR REPLACE VIEW vw_acn_profile_export AS
SELECT
    c.company_id,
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
    p.first_name || ' ' || p.last_name AS punto_di_contatto,
    r.role_name AS ruolo_contatto,
    p.email AS email_contatto,
    p.phone AS telefono_contatto
FROM company c
JOIN service s
    ON c.company_id = s.company_id
LEFT JOIN service_asset sa
    ON s.service_id = sa.service_id
LEFT JOIN asset a
    ON sa.asset_id = a.asset_id
LEFT JOIN dependency d
    ON s.service_id = d.service_id
LEFT JOIN supplier sup
    ON d.supplier_id = sup.supplier_id
LEFT JOIN service_contact sc
    ON s.service_id = sc.service_id
LEFT JOIN person p
    ON sc.person_id = p.person_id
LEFT JOIN role r
    ON p.role_id = r.role_id
ORDER BY
    c.company_name,
    s.service_name,
    a.asset_name NULLS LAST,
    sup.supplier_name NULLS LAST,
    punto_di_contatto NULLS LAST;

-- ---------------------------------------------------------
-- 7. FUNZIONE: export ACN filtrabile per azienda
-- Se p_company_id e' NULL, restituisce tutte le aziende
-- ---------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_acn_profile_export(p_company_id INTEGER DEFAULT NULL)
RETURNS TABLE (
    company_id INTEGER,
    azienda VARCHAR,
    codice_fiscale_azienda VARCHAR,
    service_id INTEGER,
    codice_servizio VARCHAR,
    servizio VARCHAR,
    criticita_servizio VARCHAR,
    stato_servizio VARCHAR,
    sezione_profilo_acn VARCHAR,
    asset_id INTEGER,
    codice_asset VARCHAR,
    asset VARCHAR,
    tipo_asset VARCHAR,
    criticita_asset VARCHAR,
    relazione_servizio_asset VARCHAR,
    supplier_id INTEGER,
    fornitore_terzo VARCHAR,
    tipo_fornitore VARCHAR,
    tipo_dipendenza VARCHAR,
    criticita_dipendenza VARCHAR,
    punto_singolo_di_guasto BOOLEAN,
    contatto_id INTEGER,
    punto_di_contatto TEXT,
    ruolo_contatto VARCHAR,
    email_contatto VARCHAR,
    telefono_contatto VARCHAR
)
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

-- ---------------------------------------------------------
-- 8. QUERY DI ESEMPIO
-- Le lascio come commenti: puoi copiarle nel file test
-- o usarle direttamente in pgAdmin
-- ---------------------------------------------------------

-- 8.1 Asset critici di tutte le aziende
-- SELECT * FROM vw_critical_assets_by_company;

-- 8.2 Servizi erogati da tutte le aziende
-- SELECT * FROM vw_company_services;

-- 8.3 Dipendenze da terzi
-- SELECT * FROM vw_service_dependencies;

-- 8.4 Punti di contatto per i servizi
-- SELECT * FROM vw_service_contact_points;

-- 8.5 Mappa servizio-asset
-- SELECT * FROM vw_service_asset_map;

-- 8.6 Export ACN completo
-- SELECT * FROM vw_acn_profile_export;

-- 8.7 Export ACN filtrato per una sola azienda
-- SELECT * FROM fn_acn_profile_export(1);

-- 8.8 Export ACN filtrato per codice fiscale azienda
-- SELECT *
-- FROM fn_acn_profile_export(
--     (SELECT company_id FROM company WHERE tax_code = '12345678901')
-- );

-- 8.9 Esempio di export CSV da PostgreSQL
-- COPY (
--     SELECT * FROM fn_acn_profile_export(NULL)
-- ) TO '/tmp/acn_profile_export.csv'
-- WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');

COMMIT;