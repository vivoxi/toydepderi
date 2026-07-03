import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_tk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('tk')
  ];

  /// No description provided for @appName.
  ///
  /// In tk, this message translates to:
  /// **'Toý depderi'**
  String get appName;

  /// No description provided for @navDashboard.
  ///
  /// In tk, this message translates to:
  /// **'Baş sahypa'**
  String get navDashboard;

  /// No description provided for @total.
  ///
  /// In tk, this message translates to:
  /// **'Jemi'**
  String get total;

  /// No description provided for @entries.
  ///
  /// In tk, this message translates to:
  /// **'Algy/Bergi'**
  String get entries;

  /// No description provided for @expenses.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar'**
  String get expenses;

  /// No description provided for @addPayment.
  ///
  /// In tk, this message translates to:
  /// **'Töleg goş'**
  String get addPayment;

  /// No description provided for @save.
  ///
  /// In tk, this message translates to:
  /// **'Sakla'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tk, this message translates to:
  /// **'Ýatyr'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In tk, this message translates to:
  /// **'Tassykla'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In tk, this message translates to:
  /// **'Poz'**
  String get delete;

  /// No description provided for @amount.
  ///
  /// In tk, this message translates to:
  /// **'Mukdar'**
  String get amount;

  /// No description provided for @currency.
  ///
  /// In tk, this message translates to:
  /// **'Walýuta'**
  String get currency;

  /// No description provided for @dueDate.
  ///
  /// In tk, this message translates to:
  /// **'Möhleti'**
  String get dueDate;

  /// No description provided for @note.
  ///
  /// In tk, this message translates to:
  /// **'Bellik'**
  String get note;

  /// No description provided for @statusOpen.
  ///
  /// In tk, this message translates to:
  /// **'Açyk'**
  String get statusOpen;

  /// No description provided for @statusPartial.
  ///
  /// In tk, this message translates to:
  /// **'Bölekleýin'**
  String get statusPartial;

  /// No description provided for @statusClosed.
  ///
  /// In tk, this message translates to:
  /// **'Ýapyk'**
  String get statusClosed;

  /// No description provided for @pinSetup.
  ///
  /// In tk, this message translates to:
  /// **'PIN kody belläň'**
  String get pinSetup;

  /// No description provided for @pinEnter.
  ///
  /// In tk, this message translates to:
  /// **'PIN kody giriziň'**
  String get pinEnter;

  /// No description provided for @pinIncorrect.
  ///
  /// In tk, this message translates to:
  /// **'Nädogry PIN kody'**
  String get pinIncorrect;

  /// No description provided for @cloudBackup.
  ///
  /// In tk, this message translates to:
  /// **'Bulut ätiýaçlyk nusgasy'**
  String get cloudBackup;

  /// No description provided for @importJson.
  ///
  /// In tk, this message translates to:
  /// **'Ýükle (JSON)'**
  String get importJson;

  /// No description provided for @search.
  ///
  /// In tk, this message translates to:
  /// **'Gözleg'**
  String get search;

  /// No description provided for @all.
  ///
  /// In tk, this message translates to:
  /// **'Hemmesi'**
  String get all;

  /// No description provided for @phone.
  ///
  /// In tk, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @undo.
  ///
  /// In tk, this message translates to:
  /// **'Yza al'**
  String get undo;

  /// No description provided for @pinLocked.
  ///
  /// In tk, this message translates to:
  /// **'PIN gulplandy — 30 s garaşyň'**
  String get pinLocked;

  /// No description provided for @settings.
  ///
  /// In tk, this message translates to:
  /// **'Sazlamalar'**
  String get settings;

  /// No description provided for @displayCurrency.
  ///
  /// In tk, this message translates to:
  /// **'Görkeziliş walýutasy'**
  String get displayCurrency;

  /// No description provided for @language.
  ///
  /// In tk, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @turkmen.
  ///
  /// In tk, this message translates to:
  /// **'Türkmençe'**
  String get turkmen;

  /// No description provided for @russian.
  ///
  /// In tk, this message translates to:
  /// **'Rusça'**
  String get russian;

  /// No description provided for @pinSection.
  ///
  /// In tk, this message translates to:
  /// **'PIN'**
  String get pinSection;

  /// No description provided for @enablePin.
  ///
  /// In tk, this message translates to:
  /// **'PIN-i açmak'**
  String get enablePin;

  /// No description provided for @changePin.
  ///
  /// In tk, this message translates to:
  /// **'PIN-i üýtgetmek'**
  String get changePin;

  /// No description provided for @confirmPinTitle.
  ///
  /// In tk, this message translates to:
  /// **'PIN-i tassyklaň'**
  String get confirmPinTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In tk, this message translates to:
  /// **'PIN-ler deň däl, täzeden synanyşyň'**
  String get pinMismatch;

  /// No description provided for @pinSet.
  ///
  /// In tk, this message translates to:
  /// **'PIN bellendi'**
  String get pinSet;

  /// No description provided for @licenseSection.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa'**
  String get licenseSection;

  /// No description provided for @licenseExpires.
  ///
  /// In tk, this message translates to:
  /// **'Möhleti: {date}'**
  String licenseExpires(String date);

  /// No description provided for @licenseNoExpiry.
  ///
  /// In tk, this message translates to:
  /// **'Çäksiz'**
  String get licenseNoExpiry;

  /// No description provided for @manualEntryEnabled.
  ///
  /// In tk, this message translates to:
  /// **'El bilen giriziş: açyk'**
  String get manualEntryEnabled;

  /// No description provided for @voiceEntryEnabled.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen giriziş: açyk'**
  String get voiceEntryEnabled;

  /// No description provided for @backupSection.
  ///
  /// In tk, this message translates to:
  /// **'Ýatlanma we dikeltme'**
  String get backupSection;

  /// No description provided for @backupNow.
  ///
  /// In tk, this message translates to:
  /// **'Eksport'**
  String get backupNow;

  /// No description provided for @startFreeTrial.
  ///
  /// In tk, this message translates to:
  /// **'Mugt synagy başlat'**
  String get startFreeTrial;

  /// No description provided for @startFreeTrialDesc.
  ///
  /// In tk, this message translates to:
  /// **'30 günlük Pro synagyny işjeňleşdir'**
  String get startFreeTrialDesc;

  /// No description provided for @trialActivatedMessage.
  ///
  /// In tk, this message translates to:
  /// **'Synag işjeňleşdirildi'**
  String get trialActivatedMessage;

  /// No description provided for @trialActivationFailed.
  ///
  /// In tk, this message translates to:
  /// **'Synagy işjeňleşdirip bolmady. Soňra synanyşyň.'**
  String get trialActivationFailed;

  /// No description provided for @restoreFromFile.
  ///
  /// In tk, this message translates to:
  /// **'Import'**
  String get restoreFromFile;

  /// No description provided for @restoreReplacesCurrentData.
  ///
  /// In tk, this message translates to:
  /// **'Häzirki maglumatlar çalşyrylar'**
  String get restoreReplacesCurrentData;

  /// No description provided for @fileRestoreSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk dikeldildi'**
  String get fileRestoreSuccess;

  /// No description provided for @restorePreviewTitle.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlygy gözden geçir'**
  String get restorePreviewTitle;

  /// No description provided for @restoreBackupDate.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk senesi'**
  String get restoreBackupDate;

  /// No description provided for @restoreAppVersion.
  ///
  /// In tk, this message translates to:
  /// **'Programma wersiýasy'**
  String get restoreAppVersion;

  /// No description provided for @restoreSchemaVersion.
  ///
  /// In tk, this message translates to:
  /// **'Shema wersiýasy'**
  String get restoreSchemaVersion;

  /// No description provided for @restoreBackupTooNew.
  ///
  /// In tk, this message translates to:
  /// **'Bu ätiýaçlyk has täze wersiýadan — açyp bolmaýar.'**
  String get restoreBackupTooNew;

  /// No description provided for @restoreBackupInvalid.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk faýly zaýalanan ýa-da nädogry.'**
  String get restoreBackupInvalid;

  /// No description provided for @licenseActivation.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa işjeňleşdirmesi'**
  String get licenseActivation;

  /// No description provided for @activationCode.
  ///
  /// In tk, this message translates to:
  /// **'Işjeňleşdiriş kody'**
  String get activationCode;

  /// No description provided for @activate.
  ///
  /// In tk, this message translates to:
  /// **'Işjeňleşdirmek'**
  String get activate;

  /// No description provided for @licenseActive.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa işjeň'**
  String get licenseActive;

  /// No description provided for @invalidActivationCode.
  ///
  /// In tk, this message translates to:
  /// **'Nädogry kod'**
  String get invalidActivationCode;

  /// No description provided for @licenseActivated.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa işjeňleşdirildi'**
  String get licenseActivated;

  /// No description provided for @licensePhoneBound.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa {phone} belgä baglandy. Programmany täzeden gurnanyňyzda dikeltmek üçin bu belgini ýadyňyzda saklaň.'**
  String licensePhoneBound(String phone);

  /// No description provided for @licenseContinue.
  ///
  /// In tk, this message translates to:
  /// **'Dowam etmek'**
  String get licenseContinue;

  /// No description provided for @featuresUnlocked.
  ///
  /// In tk, this message translates to:
  /// **'Açylan mümkinçilikler'**
  String get featuresUnlocked;

  /// No description provided for @restore.
  ///
  /// In tk, this message translates to:
  /// **'Dikelt'**
  String get restore;

  /// No description provided for @about.
  ///
  /// In tk, this message translates to:
  /// **'Programma barada'**
  String get about;

  /// No description provided for @version.
  ///
  /// In tk, this message translates to:
  /// **'Wersiýa'**
  String get version;

  /// No description provided for @addExpense.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy goş'**
  String get addExpense;

  /// No description provided for @loading.
  ///
  /// In tk, this message translates to:
  /// **'Ýüklenýär...'**
  String get loading;

  /// No description provided for @upgradeTitle.
  ///
  /// In tk, this message translates to:
  /// **'Toý depderi Pro'**
  String get upgradeTitle;

  /// No description provided for @upgradeContactToActivate.
  ///
  /// In tk, this message translates to:
  /// **'Işjeňleşdirmek üçin biziň bilen habarlaşyň'**
  String get upgradeContactToActivate;

  /// No description provided for @upgradeHaveCode.
  ///
  /// In tk, this message translates to:
  /// **'Işjeňleşdiriş kodym bar'**
  String get upgradeHaveCode;

  /// No description provided for @upgradeContinueFree.
  ///
  /// In tk, this message translates to:
  /// **'Mugt dowam et'**
  String get upgradeContinueFree;

  /// No description provided for @licensePlayInfo.
  ///
  /// In tk, this message translates to:
  /// **'Pro-ny işjeňleşdirmek üçin alyş kodyňyzy giriziň ýa-da erkin görnüş bilen dowam ediň.'**
  String get licensePlayInfo;

  /// No description provided for @licenseSupportContact.
  ///
  /// In tk, this message translates to:
  /// **'Kömek üçin biziň bilen habarlaşyň'**
  String get licenseSupportContact;

  /// No description provided for @licenseManualPaymentInfo.
  ///
  /// In tk, this message translates to:
  /// **'Pro-ny algynyzyň özi, biziň bilen habarlaşyp alyş kodyny alyp bileňiz.'**
  String get licenseManualPaymentInfo;

  /// No description provided for @onbSkip.
  ///
  /// In tk, this message translates to:
  /// **'Geç'**
  String get onbSkip;

  /// No description provided for @onbNext.
  ///
  /// In tk, this message translates to:
  /// **'Indiki'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In tk, this message translates to:
  /// **'Başla'**
  String get onbStart;

  /// No description provided for @onbPage1Title.
  ///
  /// In tk, this message translates to:
  /// **'Hasap ýöretmek indi aňsat'**
  String get onbPage1Title;

  /// No description provided for @onbPage1Body.
  ///
  /// In tk, this message translates to:
  /// **'Müşderilerden algy, üpjünçilere bergi — bary bir ýerde.'**
  String get onbPage1Body;

  /// No description provided for @onbPage2Title.
  ///
  /// In tk, this message translates to:
  /// **'Hemme zat bir «+» düwmede'**
  String get onbPage2Title;

  /// No description provided for @onbPage2Body.
  ///
  /// In tk, this message translates to:
  /// **'Algy, bergi, töleg we çykdajy — ählisi aşakdaky «+» düwmesinden goşulýar. Töleg girizseňiz, köne hasaplar awtomatik ýapylýar.'**
  String get onbPage2Body;

  /// No description provided for @onbPage3Title.
  ///
  /// In tk, this message translates to:
  /// **'Taýyn!'**
  String get onbPage3Title;

  /// No description provided for @onbPage3Body.
  ///
  /// In tk, this message translates to:
  /// **'Başagaý wagtyňyz ses ýa-da tekst bilen bellik alyň — olar Bellikler sahypasyna düşer, soň bir basym bilen hasaba geçirersiňiz. PIN, ätiýaçlama, eksport — sazlamalarda.'**
  String get onbPage3Body;

  /// No description provided for @appTagline.
  ///
  /// In tk, this message translates to:
  /// **'Toý hasabyňyz — bir depderde'**
  String get appTagline;

  /// No description provided for @workspace.
  ///
  /// In tk, this message translates to:
  /// **'Iş giňişligi'**
  String get workspace;

  /// No description provided for @pinSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'6 sanly kod'**
  String get pinSubtitle;

  /// No description provided for @supportSection.
  ///
  /// In tk, this message translates to:
  /// **'Kömek'**
  String get supportSection;

  /// No description provided for @helpAndSupport.
  ///
  /// In tk, this message translates to:
  /// **'Kömek we goldaw'**
  String get helpAndSupport;

  /// No description provided for @privacyTitle.
  ///
  /// In tk, this message translates to:
  /// **'Gizlinlik'**
  String get privacyTitle;

  /// No description provided for @privacyNote.
  ///
  /// In tk, this message translates to:
  /// **'Ähli ýazgylaryňyz diňe şu telefonda saklanýar. \"Ses\" we \"Tekst bilen giriziş\" aýdan ýa-da ýazan sözleriňizi tanamak üçin Google-a iberýär. Bulut ätiýaçlygy islege bagly — nusga diňe siziň hasabyňyzda gizlin saklanýar.'**
  String get privacyNote;

  /// No description provided for @proPrice.
  ///
  /// In tk, this message translates to:
  /// **'Ýylda 400 TMT'**
  String get proPrice;

  /// No description provided for @proFeatureUnlimited.
  ///
  /// In tk, this message translates to:
  /// **'Çäksiz kontakt, hasap we töleg'**
  String get proFeatureUnlimited;

  /// No description provided for @proFeatureExpenses.
  ///
  /// In tk, this message translates to:
  /// **'Çäksiz çykdajy we öz kategoriýalaryň'**
  String get proFeatureExpenses;

  /// No description provided for @proFeatureSharing.
  ///
  /// In tk, this message translates to:
  /// **'Hasabat paýlaşmak (PDF) we eksport (Excel)'**
  String get proFeatureSharing;

  /// No description provided for @proFeatureCloud.
  ///
  /// In tk, this message translates to:
  /// **'Bulut ätiýaçlama we dikeltme'**
  String get proFeatureCloud;

  /// No description provided for @proFeatureAi.
  ///
  /// In tk, this message translates to:
  /// **'AI bilen tekst giriziş'**
  String get proFeatureAi;

  /// No description provided for @balance.
  ///
  /// In tk, this message translates to:
  /// **'Galyndy'**
  String get balance;

  /// No description provided for @direction.
  ///
  /// In tk, this message translates to:
  /// **'Ugur'**
  String get direction;

  /// No description provided for @guideNavLabel.
  ///
  /// In tk, this message translates to:
  /// **'Gollanma'**
  String get guideNavLabel;

  /// No description provided for @guideTitle.
  ///
  /// In tk, this message translates to:
  /// **'Gollanma'**
  String get guideTitle;

  /// No description provided for @guideSec1Title.
  ///
  /// In tk, this message translates to:
  /// **'Täze ýazgy goşmak'**
  String get guideSec1Title;

  /// No description provided for @guideSec1Body.
  ///
  /// In tk, this message translates to:
  /// **'Aşakdaky «+» düwmesine basyň. Ilki «Kontakt bar» ýa-da «Kontakt ýok» saýlaň, soň eden amalyňyzy görkeziň.'**
  String get guideSec1Body;

  /// No description provided for @guideSec2Title.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt bar'**
  String get guideSec2Title;

  /// No description provided for @guideSec2Body.
  ///
  /// In tk, this message translates to:
  /// **'Müşderini ýa-da üpjünçini saýlaň. Karzyna ýa-da nagt haryt satyp-almagy, algydan töleg almagy ýa-da bergiden tölemegi ýazyp bilersiňiz.'**
  String get guideSec2Body;

  /// No description provided for @guideSec3Title.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt ýok'**
  String get guideSec3Title;

  /// No description provided for @guideSec3Body.
  ///
  /// In tk, this message translates to:
  /// **'Kontaktsyz nagt haryt satmagy ýa-da almagy, çykdajyny, kassa pul goýmagy we kassadan pul almagy ýazyň.'**
  String get guideSec3Body;

  /// No description provided for @guideSec4Title.
  ///
  /// In tk, this message translates to:
  /// **'Karz we kassa nähili üýtgeýär?'**
  String get guideSec4Title;

  /// No description provided for @guideSec4Body.
  ///
  /// In tk, this message translates to:
  /// **'Her kontaktyň bir umumy galyndysy bar. Täze amal karzy köpeldýär, azaldýar ýa-da üýtgetmeýär. Tölegler şol umumy galyndydan aýrylýar; aýratyn karzlary bir-bir ýapmak gerek däl. Saklamazdan öň kassa täsirini hem görersiňiz.'**
  String get guideSec4Body;

  /// No description provided for @guideSec5Title.
  ///
  /// In tk, this message translates to:
  /// **'Bellikler'**
  String get guideSec5Title;

  /// No description provided for @guideSec5Body.
  ///
  /// In tk, this message translates to:
  /// **'«Bellikler» sahypasyndaky «+» düwmesinden ses ýa-da tekst bilen bellik goşuň. Soň belligi açyp degişli hasap ýazgysyna öwrüp bilersiňiz.'**
  String get guideSec5Body;

  /// No description provided for @guideSec6Title.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar'**
  String get guideSec6Title;

  /// No description provided for @guideSec6Body.
  ///
  /// In tk, this message translates to:
  /// **'«Kontakt ýok» içinden «Çykdajy» saýlaň, mukdary we kategoriýany görkeziň. Nagt çykdajy kassa galyndysyny azaldýar.'**
  String get guideSec6Body;

  /// No description provided for @guideSec7Title.
  ///
  /// In tk, this message translates to:
  /// **'Hasabat we PDF'**
  String get guideSec7Title;

  /// No description provided for @guideSec7Body.
  ///
  /// In tk, this message translates to:
  /// **'Her adam boýunça ýa-da umumy hasabat dörediň we PDF görnüşinde paýlaşyň.'**
  String get guideSec7Body;

  /// No description provided for @guideSec8Title.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk we Bulut'**
  String get guideSec8Title;

  /// No description provided for @guideSec8Body.
  ///
  /// In tk, this message translates to:
  /// **'Maglumatlaryňyz diňe telefonda saklanýar. Faýla ätiýaçlyk alyň ýa-da Pro-da bulut hasabyňyza ýükläň.'**
  String get guideSec8Body;

  /// No description provided for @guideSec9Title.
  ///
  /// In tk, this message translates to:
  /// **'Pro we Synag'**
  String get guideSec9Title;

  /// No description provided for @guideSec9Body.
  ///
  /// In tk, this message translates to:
  /// **'Bellikler, giňişleýin mümkinçilikler we bulut — Pro aýratynlyklary. Mugt synag bilen synap görüp bilersiňiz.'**
  String get guideSec9Body;

  /// No description provided for @profileSection.
  ///
  /// In tk, this message translates to:
  /// **'Profil'**
  String get profileSection;

  /// No description provided for @profileNameLabel.
  ///
  /// In tk, this message translates to:
  /// **'Adyňyz'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In tk, this message translates to:
  /// **'Adyňyzy ýazyň'**
  String get profileNameHint;

  /// No description provided for @profileNameUnset.
  ///
  /// In tk, this message translates to:
  /// **'Bellenmedik'**
  String get profileNameUnset;

  /// No description provided for @proFeatureAutoInsert.
  ///
  /// In tk, this message translates to:
  /// **'Ses ýazgylaryny awtomatik girizmek (Pro)'**
  String get proFeatureAutoInsert;

  /// No description provided for @setupTitle.
  ///
  /// In tk, this message translates to:
  /// **'Näme bellemekçi?'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Dabaranyň görnüşini saýlaň — soň üýtgedip bilersiňiz.'**
  String get setupSubtitle;

  /// No description provided for @setupGroupToylar.
  ///
  /// In tk, this message translates to:
  /// **'Toýlar'**
  String get setupGroupToylar;

  /// No description provided for @setupGroupDini.
  ///
  /// In tk, this message translates to:
  /// **'Dini dabaralar'**
  String get setupGroupDini;

  /// No description provided for @setupGroupOther.
  ///
  /// In tk, this message translates to:
  /// **'Beýleki'**
  String get setupGroupOther;

  /// No description provided for @setupEventsCount.
  ///
  /// In tk, this message translates to:
  /// **'{count, plural, other{{count} dabara}}'**
  String setupEventsCount(int count);

  /// No description provided for @setupSingleDay.
  ///
  /// In tk, this message translates to:
  /// **'Bir günlük dabara'**
  String get setupSingleDay;

  /// No description provided for @toyTitle.
  ///
  /// In tk, this message translates to:
  /// **'Toý'**
  String get toyTitle;

  /// No description provided for @toyTotalGuests.
  ///
  /// In tk, this message translates to:
  /// **'Jemi myhman'**
  String get toyTotalGuests;

  /// No description provided for @toyEvents.
  ///
  /// In tk, this message translates to:
  /// **'Dabaralar'**
  String get toyEvents;

  /// No description provided for @toyAddEvent.
  ///
  /// In tk, this message translates to:
  /// **'Dabara goş'**
  String get toyAddEvent;

  /// No description provided for @toyNoEvents.
  ///
  /// In tk, this message translates to:
  /// **'Entek dabara ýok.'**
  String get toyNoEvents;

  /// No description provided for @toyNewEvent.
  ///
  /// In tk, this message translates to:
  /// **'Täze dabara'**
  String get toyNewEvent;

  /// No description provided for @toyEventNameHint.
  ///
  /// In tk, this message translates to:
  /// **'Dabaranyň ady'**
  String get toyEventNameHint;

  /// No description provided for @toyAddButton.
  ///
  /// In tk, this message translates to:
  /// **'Goş'**
  String get toyAddButton;

  /// No description provided for @toyRenameEvent.
  ///
  /// In tk, this message translates to:
  /// **'Dabarany üýtget'**
  String get toyRenameEvent;

  /// No description provided for @toyDeleteEventTitle.
  ///
  /// In tk, this message translates to:
  /// **'Dabarany pozmak'**
  String get toyDeleteEventTitle;

  /// No description provided for @toyDeleteEventBody.
  ///
  /// In tk, this message translates to:
  /// **'«{name}» dabarasynda {count} myhman bar. Ony pozmaly?'**
  String toyDeleteEventBody(String name, int count);

  /// No description provided for @toyDeleteConfirm.
  ///
  /// In tk, this message translates to:
  /// **'Poz'**
  String get toyDeleteConfirm;

  /// No description provided for @toyLoadError.
  ///
  /// In tk, this message translates to:
  /// **'Ýalňyşlyk: {error}'**
  String toyLoadError(String error);

  /// No description provided for @batchTitleReceived.
  ///
  /// In tk, this message translates to:
  /// **'Alnan sowgatlar'**
  String get batchTitleReceived;

  /// No description provided for @batchTitleGiven.
  ///
  /// In tk, this message translates to:
  /// **'Berlen sowgatlar'**
  String get batchTitleGiven;

  /// No description provided for @batchDirReceived.
  ///
  /// In tk, this message translates to:
  /// **'Alnan'**
  String get batchDirReceived;

  /// No description provided for @batchDirGiven.
  ///
  /// In tk, this message translates to:
  /// **'Berlen'**
  String get batchDirGiven;

  /// No description provided for @batchEvent.
  ///
  /// In tk, this message translates to:
  /// **'Çäre'**
  String get batchEvent;

  /// No description provided for @batchOccasion.
  ///
  /// In tk, this message translates to:
  /// **'Sebäp (kimiň toýy…)'**
  String get batchOccasion;

  /// No description provided for @batchDate.
  ///
  /// In tk, this message translates to:
  /// **'Sene'**
  String get batchDate;

  /// No description provided for @batchPerson.
  ///
  /// In tk, this message translates to:
  /// **'Şahs'**
  String get batchPerson;

  /// No description provided for @batchCash.
  ///
  /// In tk, this message translates to:
  /// **'Pul'**
  String get batchCash;

  /// No description provided for @batchItems.
  ///
  /// In tk, this message translates to:
  /// **'Zatlar'**
  String get batchItems;

  /// No description provided for @batchAddCustomItem.
  ///
  /// In tk, this message translates to:
  /// **'+ başga'**
  String get batchAddCustomItem;

  /// No description provided for @batchNewPerson.
  ///
  /// In tk, this message translates to:
  /// **'täze şahs dörediler'**
  String get batchNewPerson;

  /// No description provided for @batchDuplicateWarn.
  ///
  /// In tk, this message translates to:
  /// **'Meňzeş şahs bar: {name}'**
  String batchDuplicateWarn(String name);

  /// No description provided for @batchSave.
  ///
  /// In tk, this message translates to:
  /// **'Ýatda sakla'**
  String get batchSave;

  /// No description provided for @batchSessionEmpty.
  ///
  /// In tk, this message translates to:
  /// **'Entek goşulmady'**
  String get batchSessionEmpty;

  /// No description provided for @batchUndo.
  ///
  /// In tk, this message translates to:
  /// **'Poz'**
  String get batchUndo;

  /// No description provided for @batchTally.
  ///
  /// In tk, this message translates to:
  /// **'{count} sowgat'**
  String batchTally(int count);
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
      <String>['ru', 'tk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'tk':
      return AppLocalizationsTk();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
