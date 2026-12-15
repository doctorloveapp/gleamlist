# Gleamlist

App Flutter per la lista della spesa personale su Android. Vedere il [piano attuativo](piano-fasi-spesa.md) e le [regole del progetto](AGENTS.md).

## Toolchain della Fase 1

| Componente | Versione |
| --- | --- |
| Flutter stable | 3.38.5, revisione `f6ff1529fd6d8af5f706051d9251ac9231c83407` |
| Dart | 3.10.4 |
| JDK verificato | Microsoft OpenJDK 17.0.9 |
| Gradle e AGP | 9.3.1 e 9.1.1 |
| Kotlin | 2.2.20 |
| SDK Android | API minima 24, compilazione e target 37, NDK `28.2.13676358` |
| SQLite | Drift e Drift Dev 2.32.0, dipendenze in `pubspec.lock` |
| OCR | Tesseract4Android standard 4.9.0, AAR SHA-256 `bce5d6413a1a5ae3d7240033fbbc851ba3217d0a08d9769400e17a077f42cb2a`, modello `tessdata_fast` 4.1.0, commit `65727574dfcd264acbb0c3e07860e4e9e9b22185` |

## Verifiche

```powershell
flutter pub get
flutter gen-l10n
dart run build_runner build --force-jit
dart run drift_dev schema dump lib/persistence/app_database.dart drift_schemas
dart run drift_dev schema generate drift_schemas test/persistence/generated
flutter analyze
flutter test
flutter build apk --debug --split-per-abi --target-platform android-arm64 --dart-define=GLEAMLIST_OCR_PROBE=true
```

Su Windows con Flutter 3.38.5, i build hook nativi richiedono un percorso di invocazione senza spazi. Se il percorso corrente contiene spazi, usare un’unità virtuale `subst` sul contenitore del workspace e dell’SDK oppure collocare entrambi sotto percorsi senza spazi.

L’APK di collaudo usa la firma di sviluppo ed è destinato a `arm64-v8a`. Aprire **Prova OCR**, scegliere `Documenti/screen_amazon_esempio.jpg` da una posizione accessibile al sistema e attendere **Testo riconosciuto**. L’elaborazione usa il modello incorporato. Il risultato è testo grezzo e temporaneo. Lo screenshot di esempio resta fuori dagli asset dell’APK.

Per il controllo statico a 16 KB verificare gli allineamenti ELF dei segmenti `LOAD` di tutte le librerie native nell’APK e l’allineamento dei membri ZIP con `zipalign -c -P 16 4 <apk>`. Il comportamento su Android con pagine da 16 KB è una prova a runtime distinta.

## Collaudo della Fase 2

```powershell
flutter analyze
flutter test test/app test/persistence test/shopping
flutter build apk --debug --split-per-abi --target-platform android-arm64
```

Il database passa dalla versione 1 alla 2 mantenendo i prodotti e le preferenze. La nuova versione conserva il progressivo delle operazioni e l’ultima eliminazione annullabile. L’APK di questa fase apre direttamente la lista manuale.

## Fase 4

Per riprodurre l’APK di collaudo con firma debug e senza il permesso di rete:

```powershell
flutter build apk --debug --split-per-abi --target-platform android-arm64
```

Per abilitare la rete nelle build locali destinate al debug interattivo, impostare la proprietà Gradle `gleamlistDevNetworking=true`.

Il database v3 conserva il lotto del selettore in corso e, dopo un esito parziale, i dati necessari per ripristinare la lista. Il test geometrico al PC usa lo screenshot reale con una trascrizione posizionale. Il risultato di Tesseract nel flusso di importazione e la prova a runtime con pagine da 16 KB sono verifiche distinte.

## Backup locale

Da Impostazioni, il selettore documenti Android salva o apre un file `Gleamlist-AAAA-MM-GG.gleamlist.json`. Il formato `gleamlist.settings` v1 accetta file UTF-8 fino a 64 MiB e loghi PNG fino a 128 KiB e 256 × 256 pixel. Il ripristino sostituisce le impostazioni preservando i prodotti e le spunte. Se manca un supermercato, i prodotti associati perdono soltanto quell'assegnazione.

## Release ARM64

Per la prima firma, aprire PowerShell nella cartella del progetto ed eseguire il comando seguente.

```powershell
.\tool\Build-GleamlistRelease.ps1 -CreateKeystore
```

Le password si digitano nel terminale locale. Il keystore PKCS12 e il file con il fingerprint pubblico sono in `%LOCALAPPDATA%\Gleamlist\Signing`, fuori dal progetto. Custodire una copia della chiave per firmare gli aggiornamenti. Per le build successive eseguire lo stesso script senza `-CreateKeystore`. Se la configurazione dedicata è già in un altro percorso, indicarla con `GLEAMLIST_SIGNING_PROPERTIES`.

Lo script produce `output/release/Gleamlist-<versione>-arm64.apk` offuscato dopo i controlli su firma, manifest, ABI e allineamento statico a 16 KB. I simboli Dart rimangono in `build/release-symbols/<versione>` per diagnosticare errori della stessa build. La prova a runtime a 16 KB si svolge separatamente.
