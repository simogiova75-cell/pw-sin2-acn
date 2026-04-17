# Istruzioni di deploy del database

## Obiettivo

Questo documento descrive i passaggi necessari per creare, eseguire e verificare il database del progetto relativo al registro centralizzato per asset, servizi, dipendenze da terzi e responsabilità organizzative, utile alla compilazione dei profili ACN nel contesto NIS2.

Il deploy consente di ricostruire integralmente il progetto a partire dagli script SQL contenuti nel repository, popolando il database con dati simulati, attivando i vincoli di integrità, i trigger di storico e le viste e funzioni necessarie alla generazione dell’output finale esportabile in CSV.

## Requisiti

Per eseguire correttamente il progetto sono necessari:

* PostgreSQL installato
* pgAdmin oppure un client compatibile PostgreSQL
* permessi di creazione database e schema
* file SQL del progetto organizzati nella cartella `sql/`

## Struttura dei file SQL

I file devono essere eseguiti nel seguente ordine:

1. `01_schema.sql`
2. `02_constraints_indexes.sql`
3. `03_history_triggers.sql`
4. `04_seed_data.sql`
5. `05_views_functions.sql`
6. `06_test_queries.sql`

Questo ordine è necessario perché il progetto richiede prima la creazione dello schema e delle tabelle, poi l’aggiunta di vincoli e indici, successivamente l’attivazione dello storico, il caricamento dei dati simulati, la creazione delle viste e funzioni finali e infine i test di verifica.

## Creazione del database

Aprire pgAdmin e connettersi al server PostgreSQL.

Creare un nuovo database con nome:

CREATE DATABASE pw_nis2_db;

Dopo la creazione, aprire il Query Tool collegato al database `pw_nis2_db`.

## Esecuzione degli script

### 1. Esecuzione di `01_schema.sql`

Questo file crea:

* lo schema applicativo `pw_nis2`
* le tabelle principali del progetto
* le tabelle ponte
* le tabelle di storico
* la tabella di log tecnico

Al termine dell’esecuzione, all’interno del database deve comparire lo schema `pw_nis2`.

### 2. Esecuzione di `02_constraints_indexes.sql`

Questo file aggiunge:

* vincoli di unicità
* chiavi esterne
* controlli `CHECK`
* controlli su campi obbligatori
* indici per migliorare le prestazioni delle interrogazioni

Questa fase serve a garantire integrità referenziale, coerenza dei valori e migliore efficienza nelle query.

### 3. Esecuzione di `03_history_triggers.sql`

Questo file definisce:

* la funzione di aggiornamento automatico del campo `updated_at`
* i trigger di storico per `service`
* i trigger di storico per `asset`
* le funzioni di registrazione nel `registration_log`

Questa componente soddisfa il requisito di supporto a versioning e storico delle registrazioni.

### 4. Esecuzione di `04_seed_data.sql`

Questo file carica il dataset simulato del progetto, comprensivo di:

* aziende
* ruoli
* persone
* fornitori
* servizi
* asset
* relazioni tra servizi e asset
* dipendenze da terzi
* punti di contatto

Poiché i trigger sono già attivi, durante questa fase vengono alimentate anche le tabelle di storico e il log tecnico.

### 5. Esecuzione di `05_views_functions.sql`

Questo file crea:

* `vw_critical_assets_by_company`
* `vw_company_services`
* `vw_service_dependencies`
* `vw_service_contact_points`
* `vw_service_asset_map`
* `vw_acn_profile_export`
* `fn_acn_profile_export(...)`

Questi oggetti consentono di estrarre in forma strutturata le informazioni utili al profilo ACN.

### 6. Esecuzione di `06_test_queries.sql`

Questo file contiene query di test per:

* verificare la presenza dei dati
* controllare la coerenza relazionale
* interrogare le viste principali
* testare la funzione di export
* verificare il corretto funzionamento dello storico e del log

## Correzione applicata alla funzione finale

Durante i test è stata rilevata una criticità nella funzione `fn_acn_profile_export`, dovuta al riferimento alla vista finale senza indicazione esplicita dello schema.

La forma corretta è:

FROM pw_nis2.vw_acn_profile_export e

e non:

FROM vw_acn_profile_export e

Questa correzione deve essere presente nel file `05_views_functions.sql`, così da evitare errori in caso di ricostruzione completa del database da zero.

## Verifiche minime post-deploy

Dopo l’esecuzione di tutti i file, è opportuno lanciare alcune query di controllo.

### Verifica della presenza dei dati

SELECT COUNT(*) FROM pw_nis2.company;
SELECT COUNT(*) FROM pw_nis2.service;
SELECT COUNT(*) FROM pw_nis2.asset;
SELECT COUNT(*) FROM pw_nis2.dependency;
SELECT COUNT(*) FROM pw_nis2.service_history;
SELECT COUNT(*) FROM pw_nis2.asset_history;
SELECT COUNT(*) FROM pw_nis2.registration_log;

### Verifica delle viste operative

SELECT * FROM pw_nis2.vw_critical_assets_by_company;
SELECT * FROM pw_nis2.vw_company_services;
SELECT * FROM pw_nis2.vw_service_dependencies;
SELECT * FROM pw_nis2.vw_service_contact_points;
SELECT * FROM pw_nis2.vw_service_asset_map;

### Verifica dell’output finale

SELECT * FROM pw_nis2.fn_acn_profile_export(NULL);

Questa query rappresenta l’estrazione strutturata finale del progetto.

## Export CSV

L’output finale può essere esportato in formato CSV eseguendo:

SELECT * FROM pw_nis2.fn_acn_profile_export(NULL);

e utilizzando poi in pgAdmin il comando di salvataggio dei risultati su file.

Il file esportato del progetto è:

`output/acn_profile_export.csv`

## Dump del database

Per rendere il progetto facilmente condivisibile e ricostruibile, è stato prodotto anche un dump completo del database in formato SQL.

Il file è:

`dump/database_dump.sql`

Il dump può essere generato da pgAdmin usando la funzione Backup sul database `pw_nis2_db`, scegliendo il formato Plain.

## Risultato atteso del deploy

Al termine della procedura il progetto deve contenere:

* database `pw_nis2_db`
* schema `pw_nis2`
* tabelle principali
* tabelle ponte
* tabelle di storico
* vincoli e indici
* trigger attivi
* dataset simulato
* viste operative
* funzione di export finale
* file CSV esportato
* dump completo del database

## Note finali

Il progetto utilizza esclusivamente dati simulati e può essere ricostruito integralmente a partire dagli script SQL contenuti nel repository. Questa impostazione rende il lavoro riproducibile, verificabile e facilmente condivisibile con il docente.

Le istruzioni di deploy, insieme al data dictionary, alla spiegazione della normalizzazione, all’ER diagram e agli script SQL, costituiscono parte integrante della documentazione tecnica richiesta dal project work.