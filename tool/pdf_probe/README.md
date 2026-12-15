# Fase 0 — Prova AcroForm

Dal percorso `tool/pdf_probe/`, con Dart 3.10.4 e Python 3, eseguire i comandi seguenti. La fixture usa dati sintetici e scrive i PDF nella cartella `build/` del progetto.

```powershell
dart pub get
dart format --output=none --set-exit-if-changed bin
dart analyze --fatal-infos
dart run bin/generate.dart ../../build/pdf_probe/Gleamlist-AcroForm-fase-0.pdf
python -m pip install --target ../../build/pdf_probe/python pypdf==6.5.0
$env:PYTHONPATH = (Resolve-Path '../../build/pdf_probe/python').Path
python verify.py ../../build/pdf_probe/Gleamlist-AcroForm-fase-0.pdf
```

Il controllo verifica due pagine, tre campi checkbox, le apparenze `/Off` e `/Yes`, i riferimenti di pagina e gli stati iniziali. Le due righe Latte hanno identificativi distinti. La seconda è inizialmente spuntata e Pasta è sulla seconda pagina.

## Esito della fase 0

Su Signet 1.4.1, in un emulatore Android 16, ho attivato la prima casella Latte tramite **Fill form**, salvato una copia locale con **Save filled form**, chiuso il lettore e riaperto la copia salvata. Erano spuntate entrambe le righe Latte e Pasta era ancora da acquistare. I tre campi risultavano ancora modificabili. Il controllo indipendente ha confermato gli stessi stati leggendo la copia Android con `verify.py` e l’opzione `--first-checked`.

Formattazione, analisi Dart e lettura indipendente sono passate. Il test sul Samsung S26 non è necessario per questa fase. Il PDF completo sarà collaudato con Adobe Acrobat Reader, Xodo, condivisione e stampa in fase 5.
