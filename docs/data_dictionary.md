# Data Dictionary

## Introduzione

Il presente data dictionary descrive le tabelle e i campi del database `pw_nis2`, progettato come registro centralizzato per la catalogazione di asset, servizi, dipendenze da fornitori terzi e responsabilità organizzative, con finalità di supporto alla compilazione dei profili ACN nell’ambito della direttiva NIS2.

Il modello è stato implementato in PostgreSQL e organizzato secondo una struttura relazionale normalizzata, con tabelle principali, tabelle ponte e tabelle di storico.

---

## Tabella: `company`

**Descrizione**  
Contiene le informazioni anagrafiche delle organizzazioni censite nel sistema.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `company_id` | INTEGER | Sì | PK | Identificativo univoco dell’azienda |
| `company_name` | VARCHAR(200) | Sì |  | Denominazione dell’azienda |
| `tax_code` | VARCHAR(30) | No | UNIQUE | Codice fiscale dell’azienda |
| `vat_number` | VARCHAR(30) | No | UNIQUE | Partita IVA |
| `sector` | VARCHAR(100) | No |  | Settore di attività |
| `country` | VARCHAR(100) | Sì |  | Paese |
| `city` | VARCHAR(100) | No |  | Città |
| `address_line` | VARCHAR(255) | No |  | Indirizzo |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `role`

**Descrizione**  
Definisce i ruoli organizzativi associabili alle persone.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `role_id` | INTEGER | Sì | PK | Identificativo del ruolo |
| `role_name` | VARCHAR(100) | Sì | UNIQUE | Nome del ruolo |
| `role_description` | TEXT | No |  | Descrizione del ruolo |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |

---

## Tabella: `person`

**Descrizione**  
Contiene le persone di riferimento, i responsabili e i punti di contatto dell’organizzazione.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `person_id` | INTEGER | Sì | PK | Identificativo della persona |
| `company_id` | INTEGER | Sì | FK | Azienda di appartenenza |
| `role_id` | INTEGER | No | FK | Ruolo associato |
| `first_name` | VARCHAR(100) | Sì |  | Nome |
| `last_name` | VARCHAR(100) | Sì |  | Cognome |
| `email` | VARCHAR(255) | Sì |  | Email della persona |
| `phone` | VARCHAR(50) | No |  | Numero di telefono |
| `is_active` | BOOLEAN | Sì |  | Indica se il contatto è attivo |
| `notes` | TEXT | No |  | Note aggiuntive |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `service`

**Descrizione**  
Contiene i servizi erogati dall’organizzazione e le informazioni necessarie alla loro classificazione.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `service_id` | INTEGER | Sì | PK | Identificativo del servizio |
| `company_id` | INTEGER | Sì | FK | Azienda titolare del servizio |
| `owner_person_id` | INTEGER | No | FK | Responsabile del servizio |
| `service_code` | VARCHAR(50) | No | UNIQUE parziale | Codice identificativo del servizio |
| `service_name` | VARCHAR(200) | Sì |  | Nome del servizio |
| `description` | TEXT | No |  | Descrizione del servizio |
| `criticality_level` | VARCHAR(20) | Sì |  | Livello di criticità |
| `service_status` | VARCHAR(20) | Sì |  | Stato del servizio |
| `confidentiality_impact` | VARCHAR(20) | No |  | Impatto su riservatezza |
| `integrity_impact` | VARCHAR(20) | No |  | Impatto su integrità |
| `availability_impact` | VARCHAR(20) | No |  | Impatto su disponibilità |
| `acn_profile_section` | VARCHAR(100) | No |  | Sezione del profilo ACN collegata |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `asset`

**Descrizione**  
Contiene gli asset che supportano i servizi, comprese componenti hardware, software, rete, database e servizi esterni.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `asset_id` | INTEGER | Sì | PK | Identificativo dell’asset |
| `company_id` | INTEGER | Sì | FK | Azienda proprietaria |
| `owner_person_id` | INTEGER | No | FK | Responsabile dell’asset |
| `asset_code` | VARCHAR(50) | No | UNIQUE parziale | Codice identificativo asset |
| `asset_name` | VARCHAR(200) | Sì |  | Nome asset |
| `asset_type` | VARCHAR(50) | Sì |  | Tipologia asset |
| `description` | TEXT | No |  | Descrizione |
| `criticality_level` | VARCHAR(20) | Sì |  | Livello di criticità |
| `asset_status` | VARCHAR(20) | Sì |  | Stato dell’asset |
| `location` | VARCHAR(150) | No |  | Ubicazione logica o fisica |
| `serial_number` | VARCHAR(100) | No |  | Numero seriale / identificativo tecnico |
| `vendor_name` | VARCHAR(150) | No |  | Fornitore o produttore |
| `model_name` | VARCHAR(150) | No |  | Modello |
| `confidentiality_impact` | VARCHAR(20) | No |  | Impatto su riservatezza |
| `integrity_impact` | VARCHAR(20) | No |  | Impatto su integrità |
| `availability_impact` | VARCHAR(20) | No |  | Impatto su disponibilità |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `service_asset`

**Descrizione**  
Tabella ponte che rappresenta la relazione molti-a-molti tra servizi e asset.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `service_id` | INTEGER | Sì | PK, FK | Servizio collegato |
| `asset_id` | INTEGER | Sì | PK, FK | Asset collegato |
| `relation_type` | VARCHAR(50) | Sì |  | Tipo di relazione |
| `notes` | TEXT | No |  | Note sulla relazione |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |

---

## Tabella: `supplier`

**Descrizione**  
Contiene i fornitori terzi da cui i servizi possono dipendere.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `supplier_id` | INTEGER | Sì | PK | Identificativo del fornitore |
| `supplier_name` | VARCHAR(200) | Sì |  | Nome del fornitore |
| `supplier_type` | VARCHAR(100) | No |  | Tipologia di fornitore |
| `tax_code` | VARCHAR(30) | No | UNIQUE | Codice fiscale / identificativo fiscale |
| `country` | VARCHAR(100) | No |  | Paese |
| `city` | VARCHAR(100) | No |  | Città |
| `address_line` | VARCHAR(255) | No |  | Indirizzo |
| `contact_email` | VARCHAR(255) | No |  | Email di contatto |
| `contact_phone` | VARCHAR(50) | No |  | Telefono di contatto |
| `notes` | TEXT | No |  | Note aggiuntive |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `dependency`

**Descrizione**  
Registra le dipendenze dei servizi da fornitori terzi.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `dependency_id` | INTEGER | Sì | PK | Identificativo della dipendenza |
| `service_id` | INTEGER | Sì | FK | Servizio dipendente |
| `supplier_id` | INTEGER | Sì | FK | Fornitore terzo coinvolto |
| `dependency_type` | VARCHAR(100) | Sì |  | Tipo di dipendenza |
| `dependency_description` | TEXT | No |  | Descrizione della dipendenza |
| `criticality_level` | VARCHAR(20) | Sì |  | Criticità della dipendenza |
| `is_single_point` | BOOLEAN | Sì |  | Indica se rappresenta un punto singolo di guasto |
| `notes` | TEXT | No |  | Note aggiuntive |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |
| `updated_at` | TIMESTAMP | Sì |  | Data ultimo aggiornamento |

---

## Tabella: `service_contact`

**Descrizione**  
Associa uno o più contatti a un servizio specifico.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `service_id` | INTEGER | Sì | PK, FK | Servizio |
| `person_id` | INTEGER | Sì | PK, FK | Persona associata |
| `contact_type` | VARCHAR(50) | Sì | PK | Tipo di contatto |
| `notes` | TEXT | No |  | Note |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |

---

## Tabella: `asset_contact`

**Descrizione**  
Associa uno o più contatti a un asset specifico.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `asset_id` | INTEGER | Sì | PK, FK | Asset |
| `person_id` | INTEGER | Sì | PK, FK | Persona associata |
| `contact_type` | VARCHAR(50) | Sì | PK | Tipo di contatto |
| `notes` | TEXT | No |  | Note |
| `created_at` | TIMESTAMP | Sì |  | Data di creazione record |

---

## Tabella: `asset_history`

**Descrizione**  
Conserva lo storico delle modifiche agli asset.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `history_id` | INTEGER | Sì | PK | Identificativo dello storico |
| `asset_id` | INTEGER | Sì |  | Identificativo originario asset |
| `company_id` | INTEGER | Sì |  | Azienda collegata |
| `owner_person_id` | INTEGER | No |  | Responsabile associato |
| `asset_code` | VARCHAR(50) | No |  | Codice asset |
| `asset_name` | VARCHAR(200) | Sì |  | Nome asset |
| `asset_type` | VARCHAR(50) | Sì |  | Tipologia asset |
| `description` | TEXT | No |  | Descrizione |
| `criticality_level` | VARCHAR(20) | Sì |  | Criticità |
| `asset_status` | VARCHAR(20) | Sì |  | Stato |
| `location` | VARCHAR(150) | No |  | Posizione |
| `serial_number` | VARCHAR(100) | No |  | Identificativo tecnico |
| `vendor_name` | VARCHAR(150) | No |  | Fornitore/produttore |
| `model_name` | VARCHAR(150) | No |  | Modello |
| `confidentiality_impact` | VARCHAR(20) | No |  | Impatto su riservatezza |
| `integrity_impact` | VARCHAR(20) | No |  | Impatto su integrità |
| `availability_impact` | VARCHAR(20) | No |  | Impatto su disponibilità |
| `operation_type` | VARCHAR(10) | Sì |  | Tipo operazione registrata |
| `changed_at` | TIMESTAMP | Sì |  | Data modifica |
| `changed_by` | VARCHAR(100) | No |  | Utente che ha effettuato l’operazione |

---

## Tabella: `service_history`

**Descrizione**  
Conserva lo storico delle modifiche ai servizi.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `history_id` | INTEGER | Sì | PK | Identificativo dello storico |
| `service_id` | INTEGER | Sì |  | Identificativo originario del servizio |
| `company_id` | INTEGER | Sì |  | Azienda collegata |
| `owner_person_id` | INTEGER | No |  | Responsabile associato |
| `service_code` | VARCHAR(50) | No |  | Codice servizio |
| `service_name` | VARCHAR(200) | Sì |  | Nome del servizio |
| `description` | TEXT | No |  | Descrizione |
| `criticality_level` | VARCHAR(20) | Sì |  | Criticità |
| `service_status` | VARCHAR(20) | Sì |  | Stato del servizio |
| `confidentiality_impact` | VARCHAR(20) | No |  | Impatto su riservatezza |
| `integrity_impact` | VARCHAR(20) | No |  | Impatto su integrità |
| `availability_impact` | VARCHAR(20) | No |  | Impatto su disponibilità |
| `acn_profile_section` | VARCHAR(100) | No |  | Sezione ACN collegata |
| `operation_type` | VARCHAR(10) | Sì |  | Tipo operazione registrata |
| `changed_at` | TIMESTAMP | Sì |  | Data modifica |
| `changed_by` | VARCHAR(100) | No |  | Utente che ha effettuato l’operazione |

---

## Tabella: `registration_log`

**Descrizione**  
Registro tecnico delle operazioni principali effettuate su asset e servizi.

| Campo | Tipo | Obbligatorio | Chiave | Descrizione |
|---|---|---:|---|---|
| `log_id` | INTEGER | Sì | PK | Identificativo del log |
| `entity_name` | VARCHAR(100) | Sì |  | Nome dell’entità coinvolta |
| `record_identifier` | VARCHAR(100) | Sì |  | Identificativo del record interessato |
| `action_type` | VARCHAR(20) | Sì |  | Tipo di azione eseguita |
| `action_timestamp` | TIMESTAMP | Sì |  | Data e ora dell’azione |
| `action_by` | VARCHAR(100) | No |  | Utente che ha eseguito l’azione |
| `notes` | TEXT | No |  | Note descrittive |

---

## Osservazioni finali

Il data dictionary consente di comprendere in modo strutturato il significato delle tabelle e dei campi del database. Insieme allo schema ER, alle query e alla documentazione di deploy, costituisce parte integrante della documentazione tecnica del progetto.