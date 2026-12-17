// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Gleamlist';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get ocrImportMode => 'Modalità di importazione OCR';

  @override
  String get ocrMerge => 'Unisci';

  @override
  String get ocrReplace => 'Sostituisci';

  @override
  String get autoAssignStores => 'Assegnazione automatica ai supermercati';

  @override
  String get enabled => 'Attiva';

  @override
  String get disabled => 'Disattiva';

  @override
  String get settingsLoading => 'Caricamento delle impostazioni';

  @override
  String get settingsLoadFailed => 'Impossibile caricare le impostazioni.';

  @override
  String get retry => 'Riprova';

  @override
  String get ocrProbeTitle => 'Prova OCR';

  @override
  String get ocrProbeChooseImage => 'Scegli screenshot';

  @override
  String get ocrProbeInstruction =>
      'Scegli uno screenshot della lista Amazon per leggere il testo sul dispositivo.';

  @override
  String get ocrProbeReading => 'Lettura dello screenshot';

  @override
  String get ocrProbeNoText => 'Non è stato riconosciuto alcun testo.';

  @override
  String get ocrProbeInvalidImage =>
      'L’immagine non è leggibile o è troppo grande.';

  @override
  String get ocrProbeUnavailable =>
      'Il motore OCR non è disponibile su questo dispositivo.';

  @override
  String get ocrProbeFailed => 'Impossibile leggere lo screenshot.';

  @override
  String get ocrProbeResult => 'Testo riconosciuto';

  @override
  String get shoppingTitle => 'Lista della spesa';

  @override
  String get shoppingEmpty => 'La lista è vuota.';

  @override
  String get aboutTitle => 'Info';

  @override
  String get aboutRepository => 'Repository GitHub';

  @override
  String get aboutRepositoryError => 'Impossibile aprire il repository GitHub.';

  @override
  String get updateCheckAtStartup => 'Controlla aggiornamenti all’avvio';

  @override
  String get updateAvailable => 'Aggiornamento disponibile';

  @override
  String updateInstalledVersion(String version) {
    return 'Versione installata $version';
  }

  @override
  String updateNewVersion(String version) {
    return 'Nuova versione $version';
  }

  @override
  String get updateNotNow => 'Non ora';

  @override
  String get updateOpenRelease => 'Apri release';

  @override
  String get developerName => 'Dan King';

  @override
  String get developerRole => 'Sviluppatore';

  @override
  String get developerPortrait => 'Ritratto di Dan King';

  @override
  String shoppingPurchasedAnnouncement(String product) {
    return '$product spostato tra i prodotti acquistati.';
  }

  @override
  String shoppingNeededAnnouncement(String product) {
    return '$product da acquistare.';
  }

  @override
  String shoppingStoreChanged(String product, String store) {
    return '$product assegnato a $store.';
  }

  @override
  String shoppingStoreCleared(String product) {
    return 'Assegnazione rimossa per $product.';
  }

  @override
  String get purchased => 'Prodotti acquistati';

  @override
  String get purchaseHistory => 'Storico acquisti';

  @override
  String get purchaseHistoryEmpty => 'Lo storico acquisti è vuoto.';

  @override
  String get purchaseHistoryImport => 'Importa';

  @override
  String get purchaseHistorySelectAll => 'Seleziona tutti';

  @override
  String get purchaseHistoryDeleteTitle =>
      'Eliminare gli acquisti selezionati?';

  @override
  String purchaseHistoryDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le # voci selezionate verranno eliminate dallo storico.',
      one: 'La voce selezionata verrà eliminata dallo storico.',
    );
    return '$_temp0';
  }

  @override
  String get addProduct => 'Aggiungi prodotto';

  @override
  String get productStore => 'Supermercato';

  @override
  String get newProductHint => 'Nome o quantità e prodotto';

  @override
  String get editProduct => 'Modifica prodotto';

  @override
  String get productName => 'Nome';

  @override
  String get quantity => 'Quantità';

  @override
  String get quantityInvalid => 'Inserisci una quantità positiva.';

  @override
  String get requiredName => 'Inserisci il nome del prodotto.';

  @override
  String get unit => 'Unità';

  @override
  String get noUnit => 'Senza unità';

  @override
  String get department => 'Reparto';

  @override
  String get departmentOrder => 'Ordine dei reparti';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get remove => 'Elimina';

  @override
  String get undoRemoval => 'Annulla eliminazione';

  @override
  String get shoppingError => 'Impossibile aggiornare la lista. Riprova.';

  @override
  String get shoppingLoading => 'Caricamento della lista';

  @override
  String get moveUp => 'Sposta su';

  @override
  String get moveDown => 'Sposta giù';

  @override
  String get markPurchased => 'Segna come acquistato';

  @override
  String get markNeeded => 'Riporta nella lista';

  @override
  String get depProduce => 'Ortofrutta';

  @override
  String get depBakery => 'Pane e forno';

  @override
  String get depDeli => 'Gastronomia';

  @override
  String get depCuredMeatsAndCheeses => 'Salumi e formaggi';

  @override
  String get depDairyEggsAndChilled => 'Latticini, uova e frigo';

  @override
  String get depMeat => 'Carne';

  @override
  String get depFish => 'Pesce';

  @override
  String get depFrozen => 'Surgelati';

  @override
  String get depPantry => 'Dispensa';

  @override
  String get depDrinks => 'Bevande';

  @override
  String get depHousehold => 'Casa';

  @override
  String get depPersonalCare => 'Persona';

  @override
  String get depOther => 'Altro';

  @override
  String get unitG => 'g';

  @override
  String get unitKg => 'kg';

  @override
  String get unitMl => 'ml';

  @override
  String get unitL => 'L';

  @override
  String get productAlreadyInList => 'Prodotto già in lista';

  @override
  String get productCompleted => 'Prodotto aggiornato';

  @override
  String get productQuantityConflict =>
      'La quantità o l’unità nel nome è diversa da quella nei campi. Correggi il nome o i campi prima di salvare.';

  @override
  String aboutAppVersion(String version) {
    return 'Gleamlist Ver $version';
  }

  @override
  String unitPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pezzi',
      one: 'pezzo',
    );
    return '$_temp0';
  }

  @override
  String unitPacks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'confezioni',
      one: 'confezione',
    );
    return '$_temp0';
  }

  @override
  String rowSemantics(String product, String department) {
    return '$product, reparto $department';
  }

  @override
  String get stores => 'Supermercati';

  @override
  String get addStore => 'Aggiungi supermercato';

  @override
  String get editStore => 'Modifica supermercato';

  @override
  String get storeName => 'Nome del supermercato';

  @override
  String get storeNameRequired => 'Inserisci il nome del supermercato.';

  @override
  String get duplicateStore => 'Esiste già un supermercato con questo nome.';

  @override
  String get storeError => 'Impossibile aggiornare il supermercato.';

  @override
  String get storeLogo => 'Scegli logo';

  @override
  String get removeLogo => 'Rimuovi logo';

  @override
  String get invalidLogo => 'Immagine non leggibile o troppo grande.';

  @override
  String get removeStorePrompt =>
      'Eliminare questo supermercato? I prodotti resteranno nella lista.';

  @override
  String get noStores => 'Nessun supermercato configurato.';

  @override
  String get noStore => 'Nessun supermercato';

  @override
  String get chooseStore => 'Scegli supermercato';

  @override
  String storeAssignment(String store) {
    return 'Assegna a $store';
  }

  @override
  String removeStoreAssignment(String store) {
    return 'Rimuovi assegnazione a $store';
  }

  @override
  String get learnedStores => 'Associazioni apprese';

  @override
  String get noAssociations => 'Nessuna associazione appresa.';

  @override
  String get pinnedStore => 'Destinazione fissata';

  @override
  String get noPinnedStore => 'Usa le osservazioni';

  @override
  String get resetAssociation => 'Azzera associazione';

  @override
  String get resetAllAssociations => 'Azzera tutte le associazioni';

  @override
  String get resetAllPrompt => 'Azzerare le associazioni apprese?';

  @override
  String associationVotes(int supporting, int total) {
    return '$supporting su $total osservazioni';
  }

  @override
  String get unreliableAssociation => 'Nessuna destinazione affidabile';

  @override
  String get importScreenshots => 'Importa screenshot';

  @override
  String get importingScreenshots => 'Lettura degli screenshot in corso';

  @override
  String importProgress(int done, int total) {
    return 'Screenshot letti $done di $total';
  }

  @override
  String get importNoProducts =>
      'Nessun prodotto riconosciuto. La lista è rimasta intatta.';

  @override
  String get importFailed =>
      'Importazione interrotta. Scegli di nuovo gli screenshot.';

  @override
  String importApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# righe di prodotto riconosciute',
      one: '# riga di prodotto riconosciuta',
    );
    return '$_temp0';
  }

  @override
  String get importPartial => 'Importazione parziale';

  @override
  String get importUndo => 'Annulla importazione';

  @override
  String get importUndoHint =>
      'Puoi annullare fino alla prossima modifica della spesa.';

  @override
  String importScreenIssue(int number, String detail) {
    return 'Screenshot $number · $detail';
  }

  @override
  String get screenUnreadable => 'immagine non leggibile';

  @override
  String get screenNoRows => 'nessuna riga di prodotto';

  @override
  String get screenTop => 'zona alta non letta';

  @override
  String get screenMiddle => 'zona centrale non letta';

  @override
  String get screenBottom => 'zona bassa non letta';

  @override
  String get rememberOcrCorrection => 'Ricorda correzione OCR';

  @override
  String get ocrAliases => 'Correzioni OCR';

  @override
  String get noOcrAliases => 'Nessuna correzione OCR salvata.';

  @override
  String get ocrCorrectedName => 'Nome corretto';

  @override
  String get sharePdf => 'Condividi PDF';

  @override
  String get sharePdfError => 'Impossibile condividere il PDF. Riprova.';

  @override
  String shoppingPdfDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String get backupExport => 'Esporta impostazioni';

  @override
  String get backupRestore => 'Ripristina impostazioni';

  @override
  String get backupRestoreDescription =>
      'Sostituisce le impostazioni dal file scelto. I prodotti e le spunte restano nella lista.';

  @override
  String get backupWorking => 'Operazione sulle impostazioni in corso';

  @override
  String get backupSaved => 'Backup delle impostazioni salvato.';

  @override
  String get backupRestored => 'Impostazioni ripristinate.';

  @override
  String get backupInvalid =>
      'Backup non valido. Scegli un file Gleamlist fino a 64 MiB.';

  @override
  String get backupSaveError => 'Impossibile salvare il backup.';

  @override
  String get backupRestoreError => 'Impossibile ripristinare le impostazioni.';

  @override
  String shoppingPdfFile(String name, String day) {
    return '$name-$day.pdf';
  }
}
