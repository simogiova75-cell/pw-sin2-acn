-- =========================================================
-- FILE: 04_seed_data.sql
-- Progetto: Registro centralizzato NIS2 / profilo ACN
-- RDBMS: PostgreSQL
-- Da eseguire dopo: 01_schema.sql, 02_constraints_indexes.sql,
--                   03_history_triggers.sql
-- =========================================================

BEGIN;

SET search_path TO pw_nis2;

-- ---------------------------------------------------------
-- 1. COMPANY
-- ---------------------------------------------------------
INSERT INTO company (
    company_name,
    tax_code,
    vat_number,
    sector,
    country,
    city,
    address_line
)
VALUES
    (
        'Alpha Digital S.p.A.',
        '12345678901',
        'IT12345678901',
        'Servizi digitali e infrastrutture ICT',
        'Italia',
        'Milano',
        'Via dell Innovazione 25'
    ),
    (
        'Beta Salute Digitale S.r.l.',
        '10987654321',
        'IT10987654321',
        'Servizi software per il settore sanitario',
        'Italia',
        'Bologna',
        'Via della Sicurezza 12'
    );

-- ---------------------------------------------------------
-- 2. ROLE
-- ---------------------------------------------------------
INSERT INTO role (
    role_name,
    role_description
)
VALUES
    ('Responsabile IT', 'Responsabile dell infrastruttura informatica aziendale'),
    ('Responsabile Sicurezza', 'Referente per sicurezza informatica e conformita'),
    ('Service Owner', 'Responsabile funzionale del servizio'),
    ('Asset Owner', 'Responsabile del singolo asset'),
    ('Referente Fornitore', 'Punto di contatto verso il fornitore terzo'),
    ('Responsabile Continuita Operativa', 'Referente per continuita e ripristino servizi');

-- ---------------------------------------------------------
-- 3. PERSON
-- ---------------------------------------------------------
INSERT INTO person (
    company_id,
    role_id,
    first_name,
    last_name,
    email,
    phone,
    is_active,
    notes
)
VALUES
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT role_id FROM role WHERE role_name = 'Responsabile IT'),
        'Marco',
        'Rinaldi',
        'marco.rinaldi@alphadigital.it',
        '+39-02-5551001',
        TRUE,
        'Responsabile infrastrutture centrali'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT role_id FROM role WHERE role_name = 'Responsabile Sicurezza'),
        'Elena',
        'Conti',
        'elena.conti@alphadigital.it',
        '+39-02-5551002',
        TRUE,
        'Referente NIS2 e sicurezza'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT role_id FROM role WHERE role_name = 'Service Owner'),
        'Paolo',
        'Ferri',
        'paolo.ferri@alphadigital.it',
        '+39-02-5551003',
        TRUE,
        'Responsabile dei servizi digitali verso clienti'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT role_id FROM role WHERE role_name = 'Responsabile Continuita Operativa'),
        'Sara',
        'Leoni',
        'sara.leoni@alphadigital.it',
        '+39-02-5551004',
        TRUE,
        'Referente per continuita operativa ed escalation'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT role_id FROM role WHERE role_name = 'Responsabile IT'),
        'Luca',
        'Galli',
        'luca.galli@betasalute.it',
        '+39-051-4402001',
        TRUE,
        'Responsabile infrastruttura applicativa'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT role_id FROM role WHERE role_name = 'Responsabile Sicurezza'),
        'Giulia',
        'Neri',
        'giulia.neri@betasalute.it',
        '+39-051-4402002',
        TRUE,
        'Referente sicurezza e compliance'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT role_id FROM role WHERE role_name = 'Service Owner'),
        'Andrea',
        'Villa',
        'andrea.villa@betasalute.it',
        '+39-051-4402003',
        TRUE,
        'Responsabile servizi clinici digitali'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT role_id FROM role WHERE role_name = 'Asset Owner'),
        'Marta',
        'Bellucci',
        'marta.bellucci@betasalute.it',
        '+39-051-4402004',
        TRUE,
        'Responsabile degli asset applicativi'
    );

-- ---------------------------------------------------------
-- 4. SUPPLIER
-- ---------------------------------------------------------
INSERT INTO supplier (
    supplier_name,
    supplier_type,
    tax_code,
    country,
    city,
    address_line,
    contact_email,
    contact_phone,
    notes
)
VALUES
    (
        'Cloud Nexus Italia S.p.A.',
        'Cloud Provider',
        '80011122233',
        'Italia',
        'Roma',
        'Via Data Center 8',
        'support@cloudnexus.it',
        '+39-06-7003001',
        'Fornitore IaaS e backup remoto'
    ),
    (
        'MailSecure Europe Ltd',
        'Provider Posta e Sicurezza Email',
        'EU5544332211',
        'Irlanda',
        'Dublino',
        '18 Security Park',
        'enterprise@mailsecure.eu',
        '+353-1-7004001',
        'Servizi di posta elettronica protetta'
    ),
    (
        'NetShield S.r.l.',
        'Servizi di rete e firewall gestito',
        '70022233344',
        'Italia',
        'Torino',
        'Corso Rete Sicura 44',
        'noc@netshield.it',
        '+39-011-7005001',
        'Gestione apparati di rete e monitoraggio'
    ),
    (
        'DataArchive S.p.A.',
        'Servizi di conservazione e disaster recovery',
        '60033344455',
        'Italia',
        'Verona',
        'Via Ripristino 77',
        'operations@dataarchive.it',
        '+39-045-7006001',
        'Conservazione, replica e ripristino'
    );

-- ---------------------------------------------------------
-- 5. SERVICE
-- Nota: gli INSERT attivano automaticamente lo storico
--       in service_history e il log in registration_log
-- ---------------------------------------------------------
INSERT INTO service (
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
    acn_profile_section
)
VALUES
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'paolo.ferri@alphadigital.it'),
        'SVC-AD-001',
        'Portale Clienti',
        'Servizio web per accesso clienti, ticket e gestione richieste',
        'critico',
        'attivo',
        'alto',
        'alto',
        'critico',
        'Servizi essenziali e canali digitali'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'marco.rinaldi@alphadigital.it'),
        'SVC-AD-002',
        'Sistema ERP',
        'Servizio gestionale per amministrazione, acquisti e controllo processi',
        'alto',
        'attivo',
        'alto',
        'alto',
        'alto',
        'Servizi di supporto operativi'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'elena.conti@alphadigital.it'),
        'SVC-AD-003',
        'Posta Elettronica Aziendale',
        'Servizio di comunicazione interna ed esterna protetto',
        'alto',
        'attivo',
        'alto',
        'medio',
        'alto',
        'Servizi di comunicazione'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'andrea.villa@betasalute.it'),
        'SVC-BS-001',
        'Piattaforma Referti Online',
        'Pubblicazione e consultazione referti per strutture sanitarie convenzionate',
        'critico',
        'attivo',
        'critico',
        'alto',
        'critico',
        'Servizi digitali sanitari'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'luca.galli@betasalute.it'),
        'SVC-BS-002',
        'Sistema Prenotazioni',
        'Gestione prenotazioni e agende di strutture collegate',
        'alto',
        'attivo',
        'alto',
        'alto',
        'alto',
        'Servizi digitali operativi'
    );

-- ---------------------------------------------------------
-- 6. ASSET
-- Nota: gli INSERT attivano automaticamente lo storico
--       in asset_history e il log in registration_log
-- ---------------------------------------------------------
INSERT INTO asset (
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
    availability_impact
)
VALUES
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'marco.rinaldi@alphadigital.it'),
        'AST-AD-001',
        'Cluster Web Frontend',
        'hardware',
        'Nodo front-end dedicato ai servizi web esterni',
        'alto',
        'attivo',
        'Data Center Primario Milano',
        'SN-AD-WEB-001',
        'Dell',
        'PowerEdge R760',
        'medio',
        'alto',
        'alto'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'marco.rinaldi@alphadigital.it'),
        'AST-AD-002',
        'Database Clienti',
        'database',
        'Base dati dei clienti e delle richieste operative',
        'critico',
        'attivo',
        'Data Center Primario Milano',
        'SN-AD-DB-001',
        'PostgreSQL Community',
        'PostgreSQL 16',
        'critico',
        'alto',
        'critico'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'elena.conti@alphadigital.it'),
        'AST-AD-003',
        'Firewall Perimetrale',
        'rete',
        'Sistema di protezione e segmentazione traffico',
        'alto',
        'attivo',
        'Sede Milano',
        'SN-AD-FW-001',
        'Fortinet',
        'FortiGate 200F',
        'alto',
        'alto',
        'alto'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '12345678901'),
        (SELECT person_id FROM person WHERE email = 'sara.leoni@alphadigital.it'),
        'AST-AD-004',
        'Repository Documentale Policy',
        'documento',
        'Archivio documentale delle policy di sicurezza e continuita operativa',
        'medio',
        'attivo',
        'Archivio documentale interno',
        'DOC-AD-POL-001',
        'Microsoft',
        'SharePoint Online',
        'alto',
        'medio',
        'medio'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'marta.bellucci@betasalute.it'),
        'AST-BS-001',
        'Application Server Referti',
        'hardware',
        'Server applicativo dedicato alla piattaforma referti',
        'critico',
        'attivo',
        'Data Center Bologna',
        'SN-BS-APP-001',
        'HPE',
        'ProLiant DL380',
        'alto',
        'alto',
        'critico'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'marta.bellucci@betasalute.it'),
        'AST-BS-002',
        'Database Referti Clinici',
        'database',
        'Archivio relazionale dei referti pubblicati',
        'critico',
        'attivo',
        'Data Center Bologna',
        'SN-BS-DB-001',
        'PostgreSQL Community',
        'PostgreSQL 16',
        'critico',
        'critico',
        'critico'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'luca.galli@betasalute.it'),
        'AST-BS-003',
        'Bilanciatore di Carico',
        'rete',
        'Apparato per distribuzione traffico verso i nodi applicativi',
        'alto',
        'attivo',
        'Data Center Bologna',
        'SN-BS-LB-001',
        'F5',
        'BIG-IP Virtual Edition',
        'medio',
        'alto',
        'alto'
    ),
    (
        (SELECT company_id FROM company WHERE tax_code = '10987654321'),
        (SELECT person_id FROM person WHERE email = 'giulia.neri@betasalute.it'),
        'AST-BS-004',
        'Servizio Backup Remoto',
        'servizio_esterno',
        'Servizio esterno di replica e backup cifrato',
        'alto',
        'attivo',
        'Cloud esterno',
        'EXT-BS-BCK-001',
        'Cloud Nexus Italia S.p.A.',
        'Object Storage Backup',
        'alto',
        'alto',
        'alto'
    );

-- ---------------------------------------------------------
-- 7. SERVICE_ASSET
-- Relazioni tra servizi e asset
-- ---------------------------------------------------------
INSERT INTO service_asset (
    service_id,
    asset_id,
    relation_type,
    notes
)
VALUES
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-001'),
        'supporta',
        'Il cluster web espone il portale clienti'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-002'),
        'dipende_da',
        'Il portale utilizza il database clienti'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-003'),
        'protetto_da',
        'Protezione perimetrale del servizio'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-002'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-002'),
        'dipende_da',
        'ERP condivide il database clienti/gestionale'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-003'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-003'),
        'protetto_da',
        'Protezione perimetrale del servizio di posta'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-001'),
        'ospitato_su',
        'La piattaforma referti e ospitata sul server applicativo'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-002'),
        'dipende_da',
        'Persistenza dei referti clinici'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-003'),
        'bilanciato_da',
        'Il traffico e distribuito dal bilanciatore'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-004'),
        'replicato_su',
        'Backup e replica esterna'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-002'),
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-003'),
        'bilanciato_da',
        'Bilanciamento delle richieste di prenotazione'
    );

-- ---------------------------------------------------------
-- 8. DEPENDENCY
-- Dipendenze dei servizi verso fornitori terzi
-- ---------------------------------------------------------
INSERT INTO dependency (
    service_id,
    supplier_id,
    dependency_type,
    dependency_description,
    criticality_level,
    is_single_point,
    notes
)
VALUES
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT supplier_id FROM supplier WHERE supplier_name = 'Cloud Nexus Italia S.p.A.'),
        'Cloud hosting',
        'Servizi IaaS utilizzati per hosting e backup del portale clienti',
        'alto',
        TRUE,
        'Dipendenza rilevante per disponibilita del servizio'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-003'),
        (SELECT supplier_id FROM supplier WHERE supplier_name = 'MailSecure Europe Ltd'),
        'Posta elettronica gestita',
        'Erogazione e protezione della posta elettronica aziendale',
        'alto',
        TRUE,
        'Provider unico per posta protetta'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT supplier_id FROM supplier WHERE supplier_name = 'NetShield S.r.l.'),
        'Gestione rete e sicurezza',
        'Monitoraggio apparati di rete e supporto firewall',
        'medio',
        FALSE,
        'Supporto specialistico H24'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT supplier_id FROM supplier WHERE supplier_name = 'DataArchive S.p.A.'),
        'Disaster recovery',
        'Replica dati e piano di ripristino del servizio referti',
        'critico',
        TRUE,
        'Dipendenza essenziale per continuita operativa'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-002'),
        (SELECT supplier_id FROM supplier WHERE supplier_name = 'Cloud Nexus Italia S.p.A.'),
        'Cloud hosting',
        'Ambiente cloud per moduli accessori del sistema prenotazioni',
        'alto',
        FALSE,
        'Servizio in ambiente ridondato'
    );

-- ---------------------------------------------------------
-- 9. SERVICE_CONTACT
-- Punti di contatto per i servizi
-- ---------------------------------------------------------
INSERT INTO service_contact (
    service_id,
    person_id,
    contact_type,
    notes
)
VALUES
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT person_id FROM person WHERE email = 'paolo.ferri@alphadigital.it'),
        'service_owner',
        'Responsabile principale del servizio'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT person_id FROM person WHERE email = 'elena.conti@alphadigital.it'),
        'security_contact',
        'Referente sicurezza'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-001'),
        (SELECT person_id FROM person WHERE email = 'sara.leoni@alphadigital.it'),
        'escalation_contact',
        'Contatto continuita operativa'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-AD-003'),
        (SELECT person_id FROM person WHERE email = 'elena.conti@alphadigital.it'),
        'security_contact',
        'Presidio sicurezza del servizio di posta'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT person_id FROM person WHERE email = 'andrea.villa@betasalute.it'),
        'service_owner',
        'Responsabile principale del servizio'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-001'),
        (SELECT person_id FROM person WHERE email = 'giulia.neri@betasalute.it'),
        'security_contact',
        'Referente sicurezza e conformita'
    ),
    (
        (SELECT service_id FROM service WHERE service_code = 'SVC-BS-002'),
        (SELECT person_id FROM person WHERE email = 'luca.galli@betasalute.it'),
        'technical_contact',
        'Responsabile tecnico del servizio'
    );

-- ---------------------------------------------------------
-- 10. ASSET_CONTACT
-- Punti di contatto per gli asset
-- ---------------------------------------------------------
INSERT INTO asset_contact (
    asset_id,
    person_id,
    contact_type,
    notes
)
VALUES
    (
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-002'),
        (SELECT person_id FROM person WHERE email = 'marco.rinaldi@alphadigital.it'),
        'asset_owner',
        'Responsabile del database clienti'
    ),
    (
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-AD-003'),
        (SELECT person_id FROM person WHERE email = 'elena.conti@alphadigital.it'),
        'security_contact',
        'Contatto per apparati di sicurezza'
    ),
    (
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-002'),
        (SELECT person_id FROM person WHERE email = 'marta.bellucci@betasalute.it'),
        'asset_owner',
        'Responsabile del database clinico'
    ),
    (
        (SELECT asset_id FROM asset WHERE asset_code = 'AST-BS-004'),
        (SELECT person_id FROM person WHERE email = 'giulia.neri@betasalute.it'),
        'security_contact',
        'Contatto per servizio di backup esterno'
    );

COMMIT;