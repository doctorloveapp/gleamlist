# Regole di lavoro per Gleamlist

## Piano e perimetro

- Seguire [piano-fasi-spesa.md](piano-fasi-spesa.md) e i requisiti di [prompt-app-lista-spesa.md](prompt-app-lista-spesa.md), applicando le correzioni dell’utente registrate nel piano. Consegnare il lavoro della fase assegnata e chiuderne il cancello prima di procedere.
- Usare Flutter e Dart per Android e mantenere il lavoro entro il perimetro richiesto. Confinare l’integrazione nativa negli adapter Android.

## Localizzazione e dati

- Ogni testo visibile o annunciato nell’app e nei PDF di produzione deve passare da `gen_l10n` e risorse ARB. Applicare la regola a label, testo di errore, date, plurali, quantità, unità e semantica. Conservare il testo inserito dall’utente. I prodotti sintetici di una fixture sono dati di test.
- Organizzare lessici, sinonimi, unità e regole OCR per locale. Condividere tra UI e PDF la proiezione della lista. Conservare la spesa in corso con mutazioni atomiche e test delle regressioni rilevanti.

## Test e consegna

- Usare prima PC ed emulatore. Solo il proprietario usa il Samsung S26 quando un esito su hardware fisico è indispensabile al cancello corrente. Accorpare i collaudi manuali previsti a fine fase.
- A fine task riportare file e artefatti, test, ambienti, risultati e stato del cancello. Indicare se serve un test reale sul Samsung S26 e, in quel caso, precisare artefatto, passaggi minimi e risultato atteso.
- Tenere aggiornato `.gitignore` quando si introducono cache, output o configurazioni locali. Conservare i lockfile. Chiavi release e credenziali restano fuori da Git. I file `key.jks` e `key.properties` di Musify sono esclusi da lettura, uso e modifica. Nessun commit o push automatico.
