# Normalizzazione dello schema e principali trade-off progettuali

## Introduzione

Il database `pw_nis2` è stato progettato come registro centralizzato per la raccolta e l’organizzazione di informazioni relative ad asset, servizi, dipendenze da fornitori terzi e responsabilità organizzative, con l’obiettivo di supportare la compilazione dei profili richiesti dall’ACN nell’ambito della direttiva NIS2.

La progettazione logica del modello è stata orientata a tre finalità principali. La prima consiste nel ridurre la ridondanza dei dati, evitando la duplicazione non necessaria delle informazioni. La seconda riguarda la garanzia di coerenza e integrità del dato, così da rendere il database affidabile nel tempo. La terza è la possibilità di estrarre in modo strutturato le informazioni necessarie per popolare porzioni del profilo ACN.

Per raggiungere tali obiettivi, lo schema è stato progettato secondo una logica relazionale normalizzata, coerente almeno con la terza forma normale, pur introducendo alcune eccezioni controllate laddove richieste da esigenze operative specifiche, come lo storico delle modifiche e l’export finale in formato tabellare.

## Logica generale della normalizzazione

La normalizzazione è stata applicata separando le diverse entità informative in tabelle autonome, collegate tra loro mediante chiavi primarie e chiavi esterne. Ogni tabella è stata pensata per rappresentare una sola entità significativa oppure una specifica relazione tra entità.

Questa scelta consente di evitare l’accumulo di informazioni eterogenee nella stessa tabella e riduce il rischio di anomalie nelle operazioni di inserimento, aggiornamento e cancellazione. In altre parole, il modello non concentra nello stesso record dati aziendali, dati tecnici, dati organizzativi e dati relativi ai fornitori, ma li distribuisce in strutture separate, logicamente coerenti e tra loro collegate.

L’impostazione adottata è coerente con la natura del problema descritto dalla traccia. Poiché le organizzazioni soggette alla NIS2 devono raccogliere dati spesso dispersi in documenti separati, fogli di calcolo e sistemi non normalizzati, il database è stato progettato proprio per superare questa frammentazione informativa e trasformarla in una struttura centralizzata, coerente e interrogabile. :contentReference[oaicite:1]{index=1}

## Prima forma normale

La prima forma normale richiede che ogni attributo contenga valori atomici e che non esistano gruppi ripetuti all’interno di uno stesso record.

Questo principio è stato rispettato in tutto lo schema. Ogni colonna contiene un solo valore per riga e non sono presenti campi che raccolgono insiemi di valori, elenchi multipli o dati compositi non strutturati. Le informazioni ripetibili sono state spostate in tabelle dedicate.

Per esempio, i contatti associati a un servizio non sono stati inseriti come campi multipli nella tabella `service`, ma sono stati gestiti tramite la tabella `service_contact`. Allo stesso modo, la relazione tra servizi e asset non è stata rappresentata inserendo più riferimenti nello stesso campo, ma è stata modellata tramite la tabella ponte `service_asset`.

Questa scelta permette di mantenere i dati ordinati, interrogabili e coerenti, evitando strutture ambigue o difficili da aggiornare.

## Seconda forma normale

La seconda forma normale richiede che gli attributi non chiave dipendano dall’intera chiave primaria, soprattutto nelle tabelle che presentano una chiave composta.

Questo principio è stato applicato in particolare nelle tabelle ponte, cioè:
- `service_asset`
- `service_contact`
- `asset_contact`

In queste tabelle, gli attributi descrittivi non dipendono solo da una parte della chiave, ma dalla relazione completa tra i due elementi collegati. Nella tabella `service_asset`, ad esempio, il campo `relation_type` ha significato solo se riferito contemporaneamente a uno specifico servizio e a uno specifico asset. Analogamente, nelle tabelle `service_contact` e `asset_contact`, il tipo di contatto è significativo solo nel contesto dell’associazione completa tra entità.

Questa impostazione evita dipendenze parziali e rende le tabelle di relazione coerenti con i principi della progettazione relazionale.

## Terza forma normale

La terza forma normale richiede che gli attributi non chiave non dipendano transitivamente da altri attributi non chiave.

Lo schema progettato rispetta questo principio perché le principali categorie informative sono state separate in tabelle autonome. Le informazioni anagrafiche delle aziende sono contenute in `company`; i dati delle persone sono collocati in `person`; i ruoli organizzativi sono memorizzati in `role`; i fornitori terzi sono descritti in `supplier`; le dipendenze operative verso l’esterno sono modellate in `dependency`.

Questa scelta evita, ad esempio, di ripetere il nome del ruolo in ogni record della tabella `person`, oppure di duplicare i dati del fornitore in ogni record di servizio che dipende da esso. Invece di moltiplicare le stesse informazioni, il modello utilizza riferimenti tra tabelle, migliorando la coerenza complessiva del sistema.

La terza forma normale risulta particolarmente adatta a un progetto come questo, perché il valore del database non sta solo nella memorizzazione dei dati, ma nella possibilità di mantenerli coerenti nel tempo, aggiornarli correttamente ed estrarli in modo strutturato.

## Entità principali e ragioni della loro separazione

### `company`

La tabella `company` rappresenta l’entità organizzativa di base. È stata mantenuta separata perché una stessa azienda può essere collegata a più servizi, a più asset e a più persone. Se i dati aziendali fossero stati ripetuti in tutte queste tabelle, si sarebbe generata una forte ridondanza, con il rischio di incoerenze in caso di modifica di denominazione, indirizzo o altri dati identificativi.

### `service`

La tabella `service` contiene esclusivamente le informazioni relative ai servizi erogati. Essa permette di rappresentare il nome del servizio, la criticità, lo stato e gli impatti su riservatezza, integrità e disponibilità. Tenere separati i servizi dagli asset è fondamentale, perché i due concetti hanno funzioni diverse: il servizio rappresenta ciò che viene erogato o reso disponibile, mentre l’asset rappresenta ciò che lo supporta o lo rende possibile.

### `asset`

La tabella `asset` raccoglie le informazioni tecniche, organizzative e descrittive sugli asset. La sua separazione da `service` è necessaria perché un asset può essere condiviso da più servizi e, viceversa, un servizio può dipendere da più asset. Inoltre, gli attributi tipici di un asset, come tipo, seriale, modello, stato o ubicazione, non appartengono concettualmente alla descrizione di un servizio.

### `person` e `role`

Le persone e i ruoli sono stati modellati in tabelle distinte. La tabella `person` descrive i soggetti coinvolti, mentre `role` definisce il ruolo organizzativo che una persona può ricoprire. Questa separazione evita di duplicare le informazioni sui ruoli e rende più semplice la loro riutilizzabilità. Se, per esempio, più persone ricoprono lo stesso ruolo, non è necessario riscrivere ogni volta la descrizione del ruolo stesso.

### `supplier`

La tabella `supplier` è stata separata perché uno stesso fornitore può essere collegato a più dipendenze e a più servizi. Inserire i dati del fornitore direttamente dentro le tabelle operative avrebbe creato ripetizioni e avrebbe complicato eventuali aggiornamenti.

### `dependency`

La tabella `dependency` modella il legame tra un servizio e un fornitore terzo, includendo anche la criticità della dipendenza, il tipo di relazione e l’eventuale presenza di un punto singolo di guasto. La sua esistenza è cruciale, perché la traccia richiede esplicitamente di descrivere le dipendenze da terze parti come parte del profilo ACN. :contentReference[oaicite:2]{index=2}

## Tabelle ponte e relazioni molti-a-molti

Una parte importante della normalizzazione riguarda la gestione delle relazioni molti-a-molti. In un modello relazionale corretto, tali relazioni non possono essere rappresentate inserendo più valori in un singolo campo o duplicando record in modo improprio. Per questo motivo sono state introdotte apposite tabelle ponte.

### `service_asset`

La tabella `service_asset` rappresenta la relazione tra servizi e asset. È necessaria perché un servizio può dipendere da più asset e uno stesso asset può supportare più servizi. In questa tabella è stato inserito anche l’attributo `relation_type`, che specifica la natura del legame, ad esempio supporto, dipendenza, protezione o replica.

### `service_contact`

La tabella `service_contact` consente di associare più contatti allo stesso servizio. Questa soluzione è preferibile rispetto all’aggiunta di campi fissi nella tabella `service`, perché rende il modello più flessibile, più pulito e più facilmente estendibile. Un servizio può infatti avere diversi punti di contatto con funzioni differenti, come service owner, referente sicurezza o contatto di escalation.

### `asset_contact`

La stessa logica è stata adottata per gli asset. Anche un asset può avere più referenti e responsabilità differenti, perciò la tabella `asset_contact` consente di modellare il rapporto in modo corretto e senza ridondanze.

## Storico e versioning

Le tabelle `asset_history` e `service_history` sono state introdotte per soddisfare il requisito di supporto al versioning e allo storico delle registrazioni. Queste tabelle non seguono una logica di minimizzazione assoluta della ridondanza, perché il loro scopo non è rappresentare l’attuale struttura concettuale del dominio, ma conservare una fotografia completa dello stato precedente dei record.

In altri termini, mentre le tabelle operative sono progettate per evitare duplicazioni, le tabelle di storico replicano consapevolmente diversi attributi delle tabelle principali. Questa scelta è giustificata dalla necessità di tracciare le modifiche nel tempo, supportare attività di audit e consentire la ricostruzione dello stato precedente di un servizio o di un asset.

Si tratta quindi di una ridondanza intenzionale e funzionale, non di un errore progettuale.

## Vincoli di integrità come supporto al modello

La correttezza della struttura normalizzata è stata rafforzata mediante l’uso di vincoli di integrità. In particolare sono stati utilizzati:
- chiavi primarie, per identificare univocamente i record;
- chiavi esterne, per collegare correttamente le tabelle;
- vincoli di unicità, per evitare duplicazioni non consentite;
- vincoli `CHECK`, per controllare che alcuni campi assumano solo valori ammessi;
- attributi `NOT NULL`, per garantire la presenza dei dati obbligatori.

Questi strumenti rendono il modello non solo logicamente corretto, ma anche affidabile in fase di utilizzo. Ad esempio, un servizio non può riferirsi a un’azienda inesistente, una dipendenza non può essere collegata a un fornitore non presente nel sistema, e i livelli di criticità devono appartenere a un insieme coerente di valori.

## Principali trade-off progettuali

### 1. Maggiore articolazione del modello

La normalizzazione ha comportato un numero relativamente elevato di tabelle. Questo rende il modello più articolato da leggere a prima vista, ma aumenta la coerenza dei dati e ne migliora la manutenibilità nel tempo. Il maggior livello di dettaglio è un costo accettabile rispetto ai benefici in termini di qualità informativa.

### 2. Necessità di join nelle interrogazioni

Poiché le informazioni sono distribuite tra tabelle diverse, le query richiedono più join. Questo aumenta la complessità tecnica delle interrogazioni, ma è una conseguenza naturale di un modello relazionale ben normalizzato. Inoltre, l’uso di indici e viste dedicate riduce l’impatto operativo di questa complessità.

### 3. Ridondanza controllata nello storico

Come già osservato, le tabelle di storico introducono una duplicazione intenzionale dei dati. Questa scelta rappresenta un compromesso tra purezza teorica del modello e necessità operative di tracciabilità. In un progetto orientato anche all’audit e alla manutenzione, tale soluzione è del tutto giustificata.

### 4. Appiattimento nell’export finale

La vista `vw_acn_profile_export` e la funzione `fn_acn_profile_export` trasformano un modello relazionale articolato in una struttura tabellare esportabile. Questo comporta la possibile ripetizione di alcune informazioni: ad esempio, lo stesso servizio può comparire più volte se associato a più asset, dipendenze o contatti. Anche questo è un compromesso previsto: l’obiettivo dell’export non è rappresentare la normalizzazione, ma produrre un output leggibile ed esportabile.

## Conclusione

Lo schema relazionale del progetto è stato progettato secondo una logica coerente con la terza forma normale, separando le entità fondamentali e modellando correttamente le relazioni tra esse. La struttura ottenuta riduce le ridondanze, migliora l’integrità dei dati e rende possibile una gestione più affidabile di asset, servizi, dipendenze e responsabilità organizzative.

Le eccezioni alla logica strettamente normalizzata, come le tabelle di storico e l’export finale, sono state introdotte consapevolmente per soddisfare esigenze operative specifiche: tracciabilità delle modifiche, audit interno e produzione di output strutturati utili al profilo ACN.