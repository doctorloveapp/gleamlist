import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_it.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('it')];

  /// No description provided for @appName.
  ///
  /// In it, this message translates to:
  /// **'Gleamlist'**
  String get appName;

  /// No description provided for @settingsTitle.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni'**
  String get settingsTitle;

  /// No description provided for @ocrImportMode.
  ///
  /// In it, this message translates to:
  /// **'Modalità di importazione OCR'**
  String get ocrImportMode;

  /// No description provided for @ocrMerge.
  ///
  /// In it, this message translates to:
  /// **'Unisci'**
  String get ocrMerge;

  /// No description provided for @ocrReplace.
  ///
  /// In it, this message translates to:
  /// **'Sostituisci'**
  String get ocrReplace;

  /// No description provided for @autoAssignStores.
  ///
  /// In it, this message translates to:
  /// **'Assegnazione automatica ai supermercati'**
  String get autoAssignStores;

  /// No description provided for @enabled.
  ///
  /// In it, this message translates to:
  /// **'Attiva'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In it, this message translates to:
  /// **'Disattiva'**
  String get disabled;

  /// No description provided for @settingsLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento delle impostazioni'**
  String get settingsLoading;

  /// No description provided for @settingsLoadFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile caricare le impostazioni.'**
  String get settingsLoadFailed;

  /// No description provided for @retry.
  ///
  /// In it, this message translates to:
  /// **'Riprova'**
  String get retry;

  /// No description provided for @ocrProbeTitle.
  ///
  /// In it, this message translates to:
  /// **'Prova OCR'**
  String get ocrProbeTitle;

  /// No description provided for @ocrProbeChooseImage.
  ///
  /// In it, this message translates to:
  /// **'Scegli screenshot'**
  String get ocrProbeChooseImage;

  /// No description provided for @ocrProbeInstruction.
  ///
  /// In it, this message translates to:
  /// **'Scegli uno screenshot della lista Amazon per leggere il testo sul dispositivo.'**
  String get ocrProbeInstruction;

  /// No description provided for @ocrProbeReading.
  ///
  /// In it, this message translates to:
  /// **'Lettura dello screenshot'**
  String get ocrProbeReading;

  /// No description provided for @ocrProbeNoText.
  ///
  /// In it, this message translates to:
  /// **'Non è stato riconosciuto alcun testo.'**
  String get ocrProbeNoText;

  /// No description provided for @ocrProbeInvalidImage.
  ///
  /// In it, this message translates to:
  /// **'L’immagine non è leggibile o è troppo grande.'**
  String get ocrProbeInvalidImage;

  /// No description provided for @ocrProbeUnavailable.
  ///
  /// In it, this message translates to:
  /// **'Il motore OCR non è disponibile su questo dispositivo.'**
  String get ocrProbeUnavailable;

  /// No description provided for @ocrProbeFailed.
  ///
  /// In it, this message translates to:
  /// **'Impossibile leggere lo screenshot.'**
  String get ocrProbeFailed;

  /// No description provided for @ocrProbeResult.
  ///
  /// In it, this message translates to:
  /// **'Testo riconosciuto'**
  String get ocrProbeResult;

  /// No description provided for @shoppingTitle.
  ///
  /// In it, this message translates to:
  /// **'Lista della spesa'**
  String get shoppingTitle;

  /// No description provided for @shoppingEmpty.
  ///
  /// In it, this message translates to:
  /// **'La lista è vuota.'**
  String get shoppingEmpty;

  /// No description provided for @aboutTitle.
  ///
  /// In it, this message translates to:
  /// **'Info'**
  String get aboutTitle;

  /// No description provided for @aboutRepository.
  ///
  /// In it, this message translates to:
  /// **'Repository GitHub'**
  String get aboutRepository;

  /// No description provided for @aboutRepositoryError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aprire il repository GitHub.'**
  String get aboutRepositoryError;

  /// No description provided for @updateCheckAtStartup.
  ///
  /// In it, this message translates to:
  /// **'Controlla aggiornamenti all’avvio'**
  String get updateCheckAtStartup;

  /// No description provided for @updateAvailable.
  ///
  /// In it, this message translates to:
  /// **'Aggiornamento disponibile'**
  String get updateAvailable;

  /// No description provided for @updateInstalledVersion.
  ///
  /// In it, this message translates to:
  /// **'Versione installata {version}'**
  String updateInstalledVersion(String version);

  /// No description provided for @updateNewVersion.
  ///
  /// In it, this message translates to:
  /// **'Nuova versione {version}'**
  String updateNewVersion(String version);

  /// No description provided for @updateNotNow.
  ///
  /// In it, this message translates to:
  /// **'Non ora'**
  String get updateNotNow;

  /// No description provided for @updateOpenRelease.
  ///
  /// In it, this message translates to:
  /// **'Apri release'**
  String get updateOpenRelease;

  /// No description provided for @developerName.
  ///
  /// In it, this message translates to:
  /// **'Dan King'**
  String get developerName;

  /// No description provided for @developerRole.
  ///
  /// In it, this message translates to:
  /// **'Sviluppatore'**
  String get developerRole;

  /// No description provided for @developerPortrait.
  ///
  /// In it, this message translates to:
  /// **'Ritratto di Dan King'**
  String get developerPortrait;

  /// No description provided for @shoppingPurchasedAnnouncement.
  ///
  /// In it, this message translates to:
  /// **'{product} spostato tra i prodotti acquistati.'**
  String shoppingPurchasedAnnouncement(String product);

  /// No description provided for @shoppingNeededAnnouncement.
  ///
  /// In it, this message translates to:
  /// **'{product} da acquistare.'**
  String shoppingNeededAnnouncement(String product);

  /// No description provided for @shoppingStoreChanged.
  ///
  /// In it, this message translates to:
  /// **'{product} assegnato a {store}.'**
  String shoppingStoreChanged(String product, String store);

  /// No description provided for @shoppingStoreCleared.
  ///
  /// In it, this message translates to:
  /// **'Assegnazione rimossa per {product}.'**
  String shoppingStoreCleared(String product);

  /// No description provided for @purchased.
  ///
  /// In it, this message translates to:
  /// **'Prodotti acquistati'**
  String get purchased;

  /// No description provided for @purchaseHistory.
  ///
  /// In it, this message translates to:
  /// **'Storico acquisti'**
  String get purchaseHistory;

  /// No description provided for @purchaseHistoryEmpty.
  ///
  /// In it, this message translates to:
  /// **'Lo storico acquisti è vuoto.'**
  String get purchaseHistoryEmpty;

  /// No description provided for @purchaseHistoryImport.
  ///
  /// In it, this message translates to:
  /// **'Importa'**
  String get purchaseHistoryImport;

  /// No description provided for @purchaseHistorySelectAll.
  ///
  /// In it, this message translates to:
  /// **'Seleziona tutti'**
  String get purchaseHistorySelectAll;

  /// No description provided for @purchaseHistoryDeleteTitle.
  ///
  /// In it, this message translates to:
  /// **'Eliminare gli acquisti selezionati?'**
  String get purchaseHistoryDeleteTitle;

  /// No description provided for @purchaseHistoryDeleteMessage.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{La voce selezionata verrà eliminata dallo storico.} other{Le # voci selezionate verranno eliminate dallo storico.}}'**
  String purchaseHistoryDeleteMessage(int count);

  /// No description provided for @addProduct.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi prodotto'**
  String get addProduct;

  /// No description provided for @productStore.
  ///
  /// In it, this message translates to:
  /// **'Supermercato'**
  String get productStore;

  /// No description provided for @newProductHint.
  ///
  /// In it, this message translates to:
  /// **'Nome o quantità e prodotto'**
  String get newProductHint;

  /// No description provided for @editProduct.
  ///
  /// In it, this message translates to:
  /// **'Modifica prodotto'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In it, this message translates to:
  /// **'Nome'**
  String get productName;

  /// No description provided for @quantity.
  ///
  /// In it, this message translates to:
  /// **'Quantità'**
  String get quantity;

  /// No description provided for @quantityInvalid.
  ///
  /// In it, this message translates to:
  /// **'Inserisci una quantità positiva.'**
  String get quantityInvalid;

  /// No description provided for @requiredName.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome del prodotto.'**
  String get requiredName;

  /// No description provided for @unit.
  ///
  /// In it, this message translates to:
  /// **'Unità'**
  String get unit;

  /// No description provided for @noUnit.
  ///
  /// In it, this message translates to:
  /// **'Senza unità'**
  String get noUnit;

  /// No description provided for @department.
  ///
  /// In it, this message translates to:
  /// **'Reparto'**
  String get department;

  /// No description provided for @departmentOrder.
  ///
  /// In it, this message translates to:
  /// **'Ordine dei reparti'**
  String get departmentOrder;

  /// No description provided for @save.
  ///
  /// In it, this message translates to:
  /// **'Salva'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In it, this message translates to:
  /// **'Annulla'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In it, this message translates to:
  /// **'Elimina'**
  String get remove;

  /// No description provided for @undoRemoval.
  ///
  /// In it, this message translates to:
  /// **'Annulla eliminazione'**
  String get undoRemoval;

  /// No description provided for @shoppingError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aggiornare la lista. Riprova.'**
  String get shoppingError;

  /// No description provided for @shoppingLoading.
  ///
  /// In it, this message translates to:
  /// **'Caricamento della lista'**
  String get shoppingLoading;

  /// No description provided for @moveUp.
  ///
  /// In it, this message translates to:
  /// **'Sposta su'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In it, this message translates to:
  /// **'Sposta giù'**
  String get moveDown;

  /// No description provided for @markPurchased.
  ///
  /// In it, this message translates to:
  /// **'Segna come acquistato'**
  String get markPurchased;

  /// No description provided for @markNeeded.
  ///
  /// In it, this message translates to:
  /// **'Riporta nella lista'**
  String get markNeeded;

  /// No description provided for @depProduce.
  ///
  /// In it, this message translates to:
  /// **'Ortofrutta'**
  String get depProduce;

  /// No description provided for @depBakery.
  ///
  /// In it, this message translates to:
  /// **'Pane e forno'**
  String get depBakery;

  /// No description provided for @depDeli.
  ///
  /// In it, this message translates to:
  /// **'Gastronomia'**
  String get depDeli;

  /// No description provided for @depCuredMeatsAndCheeses.
  ///
  /// In it, this message translates to:
  /// **'Salumi e formaggi'**
  String get depCuredMeatsAndCheeses;

  /// No description provided for @depDairyEggsAndChilled.
  ///
  /// In it, this message translates to:
  /// **'Latticini, uova e frigo'**
  String get depDairyEggsAndChilled;

  /// No description provided for @depMeat.
  ///
  /// In it, this message translates to:
  /// **'Carne'**
  String get depMeat;

  /// No description provided for @depFish.
  ///
  /// In it, this message translates to:
  /// **'Pesce'**
  String get depFish;

  /// No description provided for @depFrozen.
  ///
  /// In it, this message translates to:
  /// **'Surgelati'**
  String get depFrozen;

  /// No description provided for @depPantry.
  ///
  /// In it, this message translates to:
  /// **'Dispensa'**
  String get depPantry;

  /// No description provided for @depDrinks.
  ///
  /// In it, this message translates to:
  /// **'Bevande'**
  String get depDrinks;

  /// No description provided for @depHousehold.
  ///
  /// In it, this message translates to:
  /// **'Casa'**
  String get depHousehold;

  /// No description provided for @depPersonalCare.
  ///
  /// In it, this message translates to:
  /// **'Persona'**
  String get depPersonalCare;

  /// No description provided for @depOther.
  ///
  /// In it, this message translates to:
  /// **'Altro'**
  String get depOther;

  /// No description provided for @unitG.
  ///
  /// In it, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitKg.
  ///
  /// In it, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitMl.
  ///
  /// In it, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @unitL.
  ///
  /// In it, this message translates to:
  /// **'L'**
  String get unitL;

  /// No description provided for @productAlreadyInList.
  ///
  /// In it, this message translates to:
  /// **'Prodotto già in lista'**
  String get productAlreadyInList;

  /// No description provided for @productCompleted.
  ///
  /// In it, this message translates to:
  /// **'Prodotto aggiornato'**
  String get productCompleted;

  /// No description provided for @productQuantityConflict.
  ///
  /// In it, this message translates to:
  /// **'La quantità o l’unità nel nome è diversa da quella nei campi. Correggi il nome o i campi prima di salvare.'**
  String get productQuantityConflict;

  /// No description provided for @aboutAppVersion.
  ///
  /// In it, this message translates to:
  /// **'Gleamlist Ver {version}'**
  String aboutAppVersion(String version);

  /// No description provided for @unitPieces.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{pezzo} other{pezzi}}'**
  String unitPieces(int count);

  /// No description provided for @unitPacks.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{confezione} other{confezioni}}'**
  String unitPacks(int count);

  /// No description provided for @rowSemantics.
  ///
  /// In it, this message translates to:
  /// **'{product}, reparto {department}'**
  String rowSemantics(String product, String department);

  /// No description provided for @stores.
  ///
  /// In it, this message translates to:
  /// **'Supermercati'**
  String get stores;

  /// No description provided for @addStore.
  ///
  /// In it, this message translates to:
  /// **'Aggiungi supermercato'**
  String get addStore;

  /// No description provided for @editStore.
  ///
  /// In it, this message translates to:
  /// **'Modifica supermercato'**
  String get editStore;

  /// No description provided for @storeName.
  ///
  /// In it, this message translates to:
  /// **'Nome del supermercato'**
  String get storeName;

  /// No description provided for @storeNameRequired.
  ///
  /// In it, this message translates to:
  /// **'Inserisci il nome del supermercato.'**
  String get storeNameRequired;

  /// No description provided for @duplicateStore.
  ///
  /// In it, this message translates to:
  /// **'Esiste già un supermercato con questo nome.'**
  String get duplicateStore;

  /// No description provided for @storeError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile aggiornare il supermercato.'**
  String get storeError;

  /// No description provided for @storeLogo.
  ///
  /// In it, this message translates to:
  /// **'Scegli logo'**
  String get storeLogo;

  /// No description provided for @removeLogo.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi logo'**
  String get removeLogo;

  /// No description provided for @invalidLogo.
  ///
  /// In it, this message translates to:
  /// **'Immagine non leggibile o troppo grande.'**
  String get invalidLogo;

  /// No description provided for @removeStorePrompt.
  ///
  /// In it, this message translates to:
  /// **'Eliminare questo supermercato? I prodotti resteranno nella lista.'**
  String get removeStorePrompt;

  /// No description provided for @noStores.
  ///
  /// In it, this message translates to:
  /// **'Nessun supermercato configurato.'**
  String get noStores;

  /// No description provided for @noStore.
  ///
  /// In it, this message translates to:
  /// **'Nessun supermercato'**
  String get noStore;

  /// No description provided for @chooseStore.
  ///
  /// In it, this message translates to:
  /// **'Scegli supermercato'**
  String get chooseStore;

  /// No description provided for @storeAssignment.
  ///
  /// In it, this message translates to:
  /// **'Assegna a {store}'**
  String storeAssignment(String store);

  /// No description provided for @removeStoreAssignment.
  ///
  /// In it, this message translates to:
  /// **'Rimuovi assegnazione a {store}'**
  String removeStoreAssignment(String store);

  /// No description provided for @learnedStores.
  ///
  /// In it, this message translates to:
  /// **'Associazioni apprese'**
  String get learnedStores;

  /// No description provided for @noAssociations.
  ///
  /// In it, this message translates to:
  /// **'Nessuna associazione appresa.'**
  String get noAssociations;

  /// No description provided for @pinnedStore.
  ///
  /// In it, this message translates to:
  /// **'Destinazione fissata'**
  String get pinnedStore;

  /// No description provided for @noPinnedStore.
  ///
  /// In it, this message translates to:
  /// **'Usa le osservazioni'**
  String get noPinnedStore;

  /// No description provided for @resetAssociation.
  ///
  /// In it, this message translates to:
  /// **'Azzera associazione'**
  String get resetAssociation;

  /// No description provided for @resetAllAssociations.
  ///
  /// In it, this message translates to:
  /// **'Azzera tutte le associazioni'**
  String get resetAllAssociations;

  /// No description provided for @resetAllPrompt.
  ///
  /// In it, this message translates to:
  /// **'Azzerare le associazioni apprese?'**
  String get resetAllPrompt;

  /// No description provided for @associationVotes.
  ///
  /// In it, this message translates to:
  /// **'{supporting} su {total} osservazioni'**
  String associationVotes(int supporting, int total);

  /// No description provided for @unreliableAssociation.
  ///
  /// In it, this message translates to:
  /// **'Nessuna destinazione affidabile'**
  String get unreliableAssociation;

  /// No description provided for @importScreenshots.
  ///
  /// In it, this message translates to:
  /// **'Importa screenshot'**
  String get importScreenshots;

  /// No description provided for @importingScreenshots.
  ///
  /// In it, this message translates to:
  /// **'Lettura degli screenshot in corso'**
  String get importingScreenshots;

  /// No description provided for @importProgress.
  ///
  /// In it, this message translates to:
  /// **'Screenshot letti {done} di {total}'**
  String importProgress(int done, int total);

  /// No description provided for @importNoProducts.
  ///
  /// In it, this message translates to:
  /// **'Nessun prodotto riconosciuto. La lista è rimasta intatta.'**
  String get importNoProducts;

  /// No description provided for @importFailed.
  ///
  /// In it, this message translates to:
  /// **'Importazione interrotta. Scegli di nuovo gli screenshot.'**
  String get importFailed;

  /// No description provided for @importApplied.
  ///
  /// In it, this message translates to:
  /// **'{count, plural, one{# riga di prodotto riconosciuta} other{# righe di prodotto riconosciute}}'**
  String importApplied(int count);

  /// No description provided for @importPartial.
  ///
  /// In it, this message translates to:
  /// **'Importazione parziale'**
  String get importPartial;

  /// No description provided for @importUndo.
  ///
  /// In it, this message translates to:
  /// **'Annulla importazione'**
  String get importUndo;

  /// No description provided for @importUndoHint.
  ///
  /// In it, this message translates to:
  /// **'Puoi annullare fino alla prossima modifica della spesa.'**
  String get importUndoHint;

  /// No description provided for @importScreenIssue.
  ///
  /// In it, this message translates to:
  /// **'Screenshot {number} · {detail}'**
  String importScreenIssue(int number, String detail);

  /// No description provided for @screenUnreadable.
  ///
  /// In it, this message translates to:
  /// **'immagine non leggibile'**
  String get screenUnreadable;

  /// No description provided for @screenNoRows.
  ///
  /// In it, this message translates to:
  /// **'nessuna riga di prodotto'**
  String get screenNoRows;

  /// No description provided for @screenTop.
  ///
  /// In it, this message translates to:
  /// **'zona alta non letta'**
  String get screenTop;

  /// No description provided for @screenMiddle.
  ///
  /// In it, this message translates to:
  /// **'zona centrale non letta'**
  String get screenMiddle;

  /// No description provided for @screenBottom.
  ///
  /// In it, this message translates to:
  /// **'zona bassa non letta'**
  String get screenBottom;

  /// No description provided for @rememberOcrCorrection.
  ///
  /// In it, this message translates to:
  /// **'Ricorda correzione OCR'**
  String get rememberOcrCorrection;

  /// No description provided for @ocrAliases.
  ///
  /// In it, this message translates to:
  /// **'Correzioni OCR'**
  String get ocrAliases;

  /// No description provided for @noOcrAliases.
  ///
  /// In it, this message translates to:
  /// **'Nessuna correzione OCR salvata.'**
  String get noOcrAliases;

  /// No description provided for @ocrCorrectedName.
  ///
  /// In it, this message translates to:
  /// **'Nome corretto'**
  String get ocrCorrectedName;

  /// No description provided for @sharePdf.
  ///
  /// In it, this message translates to:
  /// **'Condividi PDF'**
  String get sharePdf;

  /// No description provided for @sharePdfError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile condividere il PDF. Riprova.'**
  String get sharePdfError;

  /// No description provided for @shoppingPdfDate.
  ///
  /// In it, this message translates to:
  /// **'{date}'**
  String shoppingPdfDate(DateTime date);

  /// No description provided for @backupExport.
  ///
  /// In it, this message translates to:
  /// **'Esporta impostazioni'**
  String get backupExport;

  /// No description provided for @backupRestore.
  ///
  /// In it, this message translates to:
  /// **'Ripristina impostazioni'**
  String get backupRestore;

  /// No description provided for @backupRestoreDescription.
  ///
  /// In it, this message translates to:
  /// **'Sostituisce le impostazioni dal file scelto. I prodotti e le spunte restano nella lista.'**
  String get backupRestoreDescription;

  /// No description provided for @backupWorking.
  ///
  /// In it, this message translates to:
  /// **'Operazione sulle impostazioni in corso'**
  String get backupWorking;

  /// No description provided for @backupSaved.
  ///
  /// In it, this message translates to:
  /// **'Backup delle impostazioni salvato.'**
  String get backupSaved;

  /// No description provided for @backupRestored.
  ///
  /// In it, this message translates to:
  /// **'Impostazioni ripristinate.'**
  String get backupRestored;

  /// No description provided for @backupInvalid.
  ///
  /// In it, this message translates to:
  /// **'Backup non valido. Scegli un file Gleamlist fino a 64 MiB.'**
  String get backupInvalid;

  /// No description provided for @backupSaveError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile salvare il backup.'**
  String get backupSaveError;

  /// No description provided for @backupRestoreError.
  ///
  /// In it, this message translates to:
  /// **'Impossibile ripristinare le impostazioni.'**
  String get backupRestoreError;

  /// No description provided for @shoppingPdfFile.
  ///
  /// In it, this message translates to:
  /// **'{name}-{day}.pdf'**
  String shoppingPdfFile(String name, String day);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['it'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'it':
      return AppLocalizationsIt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
