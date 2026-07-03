// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkmen (`tk`).
class AppLocalizationsTk extends AppLocalizations {
  AppLocalizationsTk([String locale = 'tk']) : super(locale);

  @override
  String get appName => 'Toý depderi';

  @override
  String get navDashboard => 'Baş sahypa';

  @override
  String get total => 'Jemi';

  @override
  String get entries => 'Algy/Bergi';

  @override
  String get expenses => 'Çykdajylar';

  @override
  String get addPayment => 'Töleg goş';

  @override
  String get save => 'Sakla';

  @override
  String get cancel => 'Ýatyr';

  @override
  String get confirm => 'Tassykla';

  @override
  String get delete => 'Poz';

  @override
  String get amount => 'Mukdar';

  @override
  String get currency => 'Walýuta';

  @override
  String get dueDate => 'Möhleti';

  @override
  String get note => 'Bellik';

  @override
  String get statusOpen => 'Açyk';

  @override
  String get statusPartial => 'Bölekleýin';

  @override
  String get statusClosed => 'Ýapyk';

  @override
  String get pinSetup => 'PIN kody belläň';

  @override
  String get pinEnter => 'PIN kody giriziň';

  @override
  String get pinIncorrect => 'Nädogry PIN kody';

  @override
  String get cloudBackup => 'Bulut ätiýaçlyk nusgasy';

  @override
  String get importJson => 'Ýükle (JSON)';

  @override
  String get search => 'Gözleg';

  @override
  String get all => 'Hemmesi';

  @override
  String get phone => 'Telefon';

  @override
  String get undo => 'Yza al';

  @override
  String get pinLocked => 'PIN gulplandy — 30 s garaşyň';

  @override
  String get settings => 'Sazlamalar';

  @override
  String get displayCurrency => 'Görkeziliş walýutasy';

  @override
  String get language => 'Dil';

  @override
  String get turkmen => 'Türkmençe';

  @override
  String get russian => 'Rusça';

  @override
  String get pinSection => 'PIN';

  @override
  String get enablePin => 'PIN-i açmak';

  @override
  String get changePin => 'PIN-i üýtgetmek';

  @override
  String get confirmPinTitle => 'PIN-i tassyklaň';

  @override
  String get pinMismatch => 'PIN-ler deň däl, täzeden synanyşyň';

  @override
  String get pinSet => 'PIN bellendi';

  @override
  String get licenseSection => 'Lisenziýa';

  @override
  String licenseExpires(String date) {
    return 'Möhleti: $date';
  }

  @override
  String get licenseNoExpiry => 'Çäksiz';

  @override
  String get manualEntryEnabled => 'El bilen giriziş: açyk';

  @override
  String get voiceEntryEnabled => 'Ses bilen giriziş: açyk';

  @override
  String get backupSection => 'Ýatlanma we dikeltme';

  @override
  String get backupNow => 'Eksport';

  @override
  String get startFreeTrial => 'Mugt synagy başlat';

  @override
  String get startFreeTrialDesc => '30 günlük Pro synagyny işjeňleşdir';

  @override
  String get trialActivatedMessage => 'Synag işjeňleşdirildi';

  @override
  String get trialActivationFailed =>
      'Synagy işjeňleşdirip bolmady. Soňra synanyşyň.';

  @override
  String get restoreFromFile => 'Import';

  @override
  String get restoreReplacesCurrentData => 'Häzirki maglumatlar çalşyrylar';

  @override
  String get fileRestoreSuccess => 'Ätiýaçlyk dikeldildi';

  @override
  String get restorePreviewTitle => 'Ätiýaçlygy gözden geçir';

  @override
  String get restoreBackupDate => 'Ätiýaçlyk senesi';

  @override
  String get restoreAppVersion => 'Programma wersiýasy';

  @override
  String get restoreSchemaVersion => 'Shema wersiýasy';

  @override
  String get restoreBackupTooNew =>
      'Bu ätiýaçlyk has täze wersiýadan — açyp bolmaýar.';

  @override
  String get restoreBackupInvalid => 'Ätiýaçlyk faýly zaýalanan ýa-da nädogry.';

  @override
  String get licenseActivation => 'Lisenziýa işjeňleşdirmesi';

  @override
  String get activationCode => 'Işjeňleşdiriş kody';

  @override
  String get activate => 'Işjeňleşdirmek';

  @override
  String get licenseActive => 'Lisenziýa işjeň';

  @override
  String get invalidActivationCode => 'Nädogry kod';

  @override
  String get licenseActivated => 'Lisenziýa işjeňleşdirildi';

  @override
  String licensePhoneBound(String phone) {
    return 'Lisenziýa $phone belgä baglandy. Programmany täzeden gurnanyňyzda dikeltmek üçin bu belgini ýadyňyzda saklaň.';
  }

  @override
  String get licenseContinue => 'Dowam etmek';

  @override
  String get featuresUnlocked => 'Açylan mümkinçilikler';

  @override
  String get restore => 'Dikelt';

  @override
  String get about => 'Programma barada';

  @override
  String get version => 'Wersiýa';

  @override
  String get addExpense => 'Çykdajy goş';

  @override
  String get loading => 'Ýüklenýär...';

  @override
  String get upgradeTitle => 'Toý depderi Pro';

  @override
  String get upgradeContactToActivate =>
      'Işjeňleşdirmek üçin biziň bilen habarlaşyň';

  @override
  String get upgradeHaveCode => 'Işjeňleşdiriş kodym bar';

  @override
  String get upgradeContinueFree => 'Mugt dowam et';

  @override
  String get licensePlayInfo =>
      'Pro-ny işjeňleşdirmek üçin alyş kodyňyzy giriziň ýa-da erkin görnüş bilen dowam ediň.';

  @override
  String get licenseSupportContact => 'Kömek üçin biziň bilen habarlaşyň';

  @override
  String get licenseManualPaymentInfo =>
      'Pro-ny algynyzyň özi, biziň bilen habarlaşyp alyş kodyny alyp bileňiz.';

  @override
  String get onbSkip => 'Geç';

  @override
  String get onbNext => 'Indiki';

  @override
  String get onbStart => 'Başla';

  @override
  String get onbPage1Title => 'Hasap ýöretmek indi aňsat';

  @override
  String get onbPage1Body =>
      'Müşderilerden algy, üpjünçilere bergi — bary bir ýerde.';

  @override
  String get onbPage2Title => 'Hemme zat bir «+» düwmede';

  @override
  String get onbPage2Body =>
      'Algy, bergi, töleg we çykdajy — ählisi aşakdaky «+» düwmesinden goşulýar. Töleg girizseňiz, köne hasaplar awtomatik ýapylýar.';

  @override
  String get onbPage3Title => 'Taýyn!';

  @override
  String get onbPage3Body =>
      'Başagaý wagtyňyz ses ýa-da tekst bilen bellik alyň — olar Bellikler sahypasyna düşer, soň bir basym bilen hasaba geçirersiňiz. PIN, ätiýaçlama, eksport — sazlamalarda.';

  @override
  String get appTagline => 'Toý hasabyňyz — bir depderde';

  @override
  String get workspace => 'Iş giňişligi';

  @override
  String get pinSubtitle => '6 sanly kod';

  @override
  String get supportSection => 'Kömek';

  @override
  String get helpAndSupport => 'Kömek we goldaw';

  @override
  String get privacyTitle => 'Gizlinlik';

  @override
  String get privacyNote =>
      'Ähli ýazgylaryňyz diňe şu telefonda saklanýar. \"Ses\" we \"Tekst bilen giriziş\" aýdan ýa-da ýazan sözleriňizi tanamak üçin Google-a iberýär. Bulut ätiýaçlygy islege bagly — nusga diňe siziň hasabyňyzda gizlin saklanýar.';

  @override
  String get proPrice => 'Ýylda 400 TMT';

  @override
  String get proFeatureUnlimited => 'Çäksiz kontakt, hasap we töleg';

  @override
  String get proFeatureExpenses => 'Çäksiz çykdajy we öz kategoriýalaryň';

  @override
  String get proFeatureSharing => 'Hasabat paýlaşmak (PDF) we eksport (Excel)';

  @override
  String get proFeatureCloud => 'Bulut ätiýaçlama we dikeltme';

  @override
  String get proFeatureAi => 'AI bilen tekst giriziş';

  @override
  String get balance => 'Galyndy';

  @override
  String get direction => 'Ugur';

  @override
  String get guideNavLabel => 'Gollanma';

  @override
  String get guideTitle => 'Gollanma';

  @override
  String get guideSec1Title => 'Täze ýazgy goşmak';

  @override
  String get guideSec1Body =>
      'Aşakdaky «+» düwmesine basyň. Ilki «Kontakt bar» ýa-da «Kontakt ýok» saýlaň, soň eden amalyňyzy görkeziň.';

  @override
  String get guideSec2Title => 'Kontakt bar';

  @override
  String get guideSec2Body =>
      'Müşderini ýa-da üpjünçini saýlaň. Karzyna ýa-da nagt haryt satyp-almagy, algydan töleg almagy ýa-da bergiden tölemegi ýazyp bilersiňiz.';

  @override
  String get guideSec3Title => 'Kontakt ýok';

  @override
  String get guideSec3Body =>
      'Kontaktsyz nagt haryt satmagy ýa-da almagy, çykdajyny, kassa pul goýmagy we kassadan pul almagy ýazyň.';

  @override
  String get guideSec4Title => 'Karz we kassa nähili üýtgeýär?';

  @override
  String get guideSec4Body =>
      'Her kontaktyň bir umumy galyndysy bar. Täze amal karzy köpeldýär, azaldýar ýa-da üýtgetmeýär. Tölegler şol umumy galyndydan aýrylýar; aýratyn karzlary bir-bir ýapmak gerek däl. Saklamazdan öň kassa täsirini hem görersiňiz.';

  @override
  String get guideSec5Title => 'Bellikler';

  @override
  String get guideSec5Body =>
      '«Bellikler» sahypasyndaky «+» düwmesinden ses ýa-da tekst bilen bellik goşuň. Soň belligi açyp degişli hasap ýazgysyna öwrüp bilersiňiz.';

  @override
  String get guideSec6Title => 'Çykdajylar';

  @override
  String get guideSec6Body =>
      '«Kontakt ýok» içinden «Çykdajy» saýlaň, mukdary we kategoriýany görkeziň. Nagt çykdajy kassa galyndysyny azaldýar.';

  @override
  String get guideSec7Title => 'Hasabat we PDF';

  @override
  String get guideSec7Body =>
      'Her adam boýunça ýa-da umumy hasabat dörediň we PDF görnüşinde paýlaşyň.';

  @override
  String get guideSec8Title => 'Ätiýaçlyk we Bulut';

  @override
  String get guideSec8Body =>
      'Maglumatlaryňyz diňe telefonda saklanýar. Faýla ätiýaçlyk alyň ýa-da Pro-da bulut hasabyňyza ýükläň.';

  @override
  String get guideSec9Title => 'Pro we Synag';

  @override
  String get guideSec9Body =>
      'Bellikler, giňişleýin mümkinçilikler we bulut — Pro aýratynlyklary. Mugt synag bilen synap görüp bilersiňiz.';

  @override
  String get profileSection => 'Profil';

  @override
  String get profileNameLabel => 'Adyňyz';

  @override
  String get profileNameHint => 'Adyňyzy ýazyň';

  @override
  String get profileNameUnset => 'Bellenmedik';

  @override
  String get proFeatureAutoInsert => 'Ses ýazgylaryny awtomatik girizmek (Pro)';

  @override
  String get setupTitle => 'Näme bellemekçi?';

  @override
  String get setupSubtitle =>
      'Dabaranyň görnüşini saýlaň — soň üýtgedip bilersiňiz.';

  @override
  String get setupGroupToylar => 'Toýlar';

  @override
  String get setupGroupDini => 'Dini dabaralar';

  @override
  String get setupGroupOther => 'Beýleki';

  @override
  String setupEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dabara',
    );
    return '$_temp0';
  }

  @override
  String get setupSingleDay => 'Bir günlük dabara';

  @override
  String get toyTitle => 'Toý';

  @override
  String get toyTotalGuests => 'Jemi myhman';

  @override
  String get toyEvents => 'Dabaralar';

  @override
  String get toyAddEvent => 'Dabara goş';

  @override
  String get toyNoEvents => 'Entek dabara ýok.';

  @override
  String get toyNewEvent => 'Täze dabara';

  @override
  String get toyEventNameHint => 'Dabaranyň ady';

  @override
  String get toyAddButton => 'Goş';

  @override
  String get toyRenameEvent => 'Dabarany üýtget';

  @override
  String get toyDeleteEventTitle => 'Dabarany pozmak';

  @override
  String toyDeleteEventBody(String name, int count) {
    return '«$name» dabarasynda $count myhman bar. Ony pozmaly?';
  }

  @override
  String get toyDeleteConfirm => 'Poz';

  @override
  String toyLoadError(String error) {
    return 'Ýalňyşlyk: $error';
  }

  @override
  String get batchTitleReceived => 'Alnan sowgatlar';

  @override
  String get batchTitleGiven => 'Berlen sowgatlar';

  @override
  String get batchDirReceived => 'Alnan';

  @override
  String get batchDirGiven => 'Berlen';

  @override
  String get batchEvent => 'Çäre';

  @override
  String get batchOccasion => 'Sebäp (kimiň toýy…)';

  @override
  String get batchDate => 'Sene';

  @override
  String get batchPerson => 'Şahs';

  @override
  String get batchCash => 'Pul';

  @override
  String get batchItems => 'Zatlar';

  @override
  String get batchAddCustomItem => '+ başga';

  @override
  String get batchNewPerson => 'täze şahs dörediler';

  @override
  String batchDuplicateWarn(String name) {
    return 'Meňzeş şahs bar: $name';
  }

  @override
  String get batchSave => 'Ýatda sakla';

  @override
  String get batchSessionEmpty => 'Entek goşulmady';

  @override
  String get batchUndo => 'Poz';

  @override
  String batchTally(int count) {
    return '$count sowgat';
  }
}
