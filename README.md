# Project Work – Registro centralizzato NIS2 per profilo ACN

## Descrizione

Questo progetto realizza una base dati relazionale in PostgreSQL per catalogare in modo centralizzato asset, servizi, dipendenze da fornitori terzi e responsabilità organizzative, con l’obiettivo di supportare la compilazione dei profili richiesti dall’ACN nell’ambito della direttiva NIS2.

Il database nasce per superare la frammentazione delle informazioni spesso distribuite tra documenti separati, fogli di calcolo e sistemi non normalizzati. Il progetto propone quindi un registro unico, relazionale e normalizzato, in grado di descrivere i servizi erogati, gli asset che li supportano, le dipendenze da terze parti, i punti di contatto e lo storico delle modifiche.

## Obiettivi

Il progetto è stato sviluppato per:

* analizzare i requisiti informativi necessari per i profili ACN;
* tradurre tali requisiti in un modello concettuale e in uno schema relazionale;
* progettare uno schema normalizzato almeno in terza forma normale;
* implementare il modello in PostgreSQL con vincoli di integrità e indici;
* gestire lo storico delle modifiche tramite trigger;
* produrre query e viste utili all’estrazione delle informazioni rilevanti;
* rendere disponibile un output strutturato esportabile in formato CSV;
* documentare il modello con diagramma ER, data dictionary e istruzioni di deploy.

## Tecnologie utilizzate

* PostgreSQL
* SQL
* pgAdmin
* Git / GitHub

## Struttura del repository

pw-nis2-acn/
├── sql/
│   ├── 01_schema.sql
│   ├── 02_constraints_indexes.sql
│   ├── 03_history_triggers.sql
│   ├── 04_seed_data.sql
│   ├── 05_views_functions.sql
│   └── 06_test_queries.sql
├── docs/
│   ├── deploy.md
│   ├── data_dictionary.md
│   ├── normalizzazione.md
│   └── er_diagram.png
├── output/
│   └── acn_profile_export.csv
├── dump/
│   └── database_dump.sql
└── README.md

## Contenuto del progetto

* `01_schema.sql` crea lo schema e le tabelle principali.
* `02_constraints_indexes.sql` aggiunge vincoli, chiavi esterne e indici.
* `03_history_triggers.sql` gestisce storico e log tecnico.
* `04_seed_data.sql` carica il dataset simulato.
* `05_views_functions.sql` crea le viste e la funzione finale di export.
* `06_test_queries.sql` contiene le query di verifica.
* `docs/` raccoglie la documentazione tecnica.
* `output/acn_profile_export.csv` contiene l’estrazione finale in formato CSV.
* `dump/database_dump.sql` contiene il dump completo del database.

## Avvio rapido

1. Creare il database con il comando: `CREATE DATABASE pw_nis2_db;`
2. Collegarsi al database `pw_nis2_db`.
3. Eseguire nell’ordine:

   * `01_schema.sql`
   * `02_constraints_indexes.sql`
   * `03_history_triggers.sql`
   * `04_seed_data.sql`
   * `05_views_functions.sql`
   * `06_test_queries.sql`

Per la procedura dettagliata si rimanda a `docs/deploy.md`.

## Output finale

Il progetto produce due output principali:

* `output/acn_profile_export.csv`
* `dump/database_dump.sql`

## Documentazione tecnica

La documentazione tecnica è contenuta nella cartella `docs/`:

* `deploy.md`
* `data_dictionary.md`
* `normalizzazione.md`
* `er_diagram.png`

## Conclusione

Il progetto realizza un database relazionale centralizzato che consente di raccogliere, organizzare e interrogare in modo coerente informazioni su servizi, asset, dipendenze da terzi e responsabilità organizzative. La presenza di vincoli, storico, viste di estrazione e funzione di export rende il sistema adatto a supportare la produzione di output strutturati utili ai profili ACN nel contesto NIS2.
