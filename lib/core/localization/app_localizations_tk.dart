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
  String get dashboardTitle => 'Baş sahypa';

  @override
  String get navDashboard => 'Baş sahypa';

  @override
  String get navTransactions => 'Hereketler';

  @override
  String get navContacts => 'Kontaktlar';

  @override
  String get navSettings => 'Sazlamalar';

  @override
  String get navHasaplar => 'Depder';

  @override
  String get navNotes => 'Bellikler';

  @override
  String get addSheetTitle => 'Näme goşmaly?';

  @override
  String get addSheetOpen => 'Goş';

  @override
  String get addSheetGroupPeople => 'Algy-Bergi';

  @override
  String get addSheetGroupCash => 'Kassa';

  @override
  String get addSheetTolegSubtitle => 'Karz üçin pul geldi ýa gitdi';

  @override
  String get addSheetExpenseSubtitle => 'Kärende, ýangyç…';

  @override
  String get addCashInSubtitle => 'Söwda, goýum';

  @override
  String get addCashOutSubtitle => 'Diňe kassadan pul alyndy';

  @override
  String get addSheetKassaTolegSubtitle => 'Nagt töleg';

  @override
  String get kassaAdd => 'Goş';

  @override
  String get kassaKindPaymentIn => 'Töleg alyndy';

  @override
  String get kassaKindPaymentOut => 'Töleg berildi';

  @override
  String get kassaKindSale => 'Nagt söwda';

  @override
  String get kassaRowCashBuy => 'Nagt satyn alma';

  @override
  String get dueCashLentLabel => 'Karz berildi';

  @override
  String get dueCashBorrowedLabel => 'Karz alyndy';

  @override
  String get adjustmentInLabel => 'Pul goýdum';

  @override
  String get adjustmentOutLabel => 'Pul aldym';

  @override
  String get kassaCountAction => 'Sanadym';

  @override
  String get kassaCountPrompt => 'Kassada näçe pul bar?';

  @override
  String get kassaCountNote => 'Sanaw düzedişi';

  @override
  String get kassaSetupPrompt => 'Häzir kassaňyzda näçe pul bar?';

  @override
  String get kassaSetupStart => 'Başla';

  @override
  String get kassaLockedBackfill =>
      'Nagt hereketleriňiz eýýäm ýazylýar — Pro açylanda kassa taryhyňyz taýýar bolar.';

  @override
  String get settlementLater => 'Soň tölär';

  @override
  String get settlementNow => 'Häzir töledi';

  @override
  String get settlementQuestion => 'Töleg?';

  @override
  String get quickNoteSection => 'Çalt bellik — soň hasaba geçirersiňiz';

  @override
  String get voiceNoteTile => 'Ses bilen bellik';

  @override
  String get textNoteTile => 'Tekst bilen bellik';

  @override
  String get actionMoneyIn => 'Pul aldym';

  @override
  String get actionMoneyOut => 'Pul berdim';

  @override
  String get actionGoodsOut => 'Haryt berdim';

  @override
  String get actionGoodsIn => 'Haryt aldym';

  @override
  String get actionContactPresent => 'Kontakt bar';

  @override
  String get actionContactPresentSubtitle =>
      'Karzyna ýa-da nagt söwda we karz tölegleri';

  @override
  String get actionContactAbsent => 'Kontakt ýok';

  @override
  String get actionContactAbsentSubtitle =>
      'Nagt haryt söwdasy, çykdajy we kassa hereketleri';

  @override
  String get actionWhoTitle => 'Kim bilen?';

  @override
  String get actionNoPerson => 'Adam ýok';

  @override
  String get actionIntentTitle => 'Näme boldy?';

  @override
  String get operationCreditSale => 'Karzyna haryt satdym';

  @override
  String get operationCashSale => 'Nagt satdym';

  @override
  String get operationCashGoodsSale => 'Nagt haryt satdym';

  @override
  String get operationCreditPurchase => 'Karzyna haryt aldym';

  @override
  String get operationCashPurchase => 'Nagt aldym';

  @override
  String get operationCashGoodsPurchase => 'Nagt haryt aldym';

  @override
  String get operationReceivablePayment => 'Algymdan töleg aldym';

  @override
  String get operationPayablePayment => 'Bergimden töledim';

  @override
  String get operationLoanGiven => 'Karz pul berdim';

  @override
  String get operationLoanReceived => 'Karz pul aldym';

  @override
  String get repaymentActions => 'Karzy azaltmak';

  @override
  String get operationCashDeposit => 'Kassa pul goýdum';

  @override
  String get operationCashWithdrawal => 'Kassadan pul aldym';

  @override
  String get intentNewDebt => 'Karz köpelýär';

  @override
  String get intentDebtPayment => 'Karz azalýar';

  @override
  String get intentPaidNow => 'Karz üýtgemeýär';

  @override
  String get intentIPaidNow => 'Häzir töledim';

  @override
  String get intentExpense => 'Çykdajy';

  @override
  String get intentCashAdjustment => 'Kassa düzediş';

  @override
  String get intentCashDeposit => 'Kassa goýum';

  @override
  String get intentNewDebtSubtitle => 'Täze karz döreýär';

  @override
  String get intentDebtPaymentSubtitle => 'Öňki karz azalýar';

  @override
  String get intentPaidNowSubtitle => 'Karz galmaz, kassa üýtgär';

  @override
  String get intentExpenseSubtitle => 'Kontakt ýok çykdajy';

  @override
  String get intentCashAdjustmentSubtitle => 'Diňe kassa üýtgär';

  @override
  String get kassaMoneyIncreases => 'Kassa puly köpelýär';

  @override
  String get kassaMoneyDecreases => 'Kassa puly azalýar';

  @override
  String get kassaMoneyUnchanged => 'Kassa puly üýtgemeýär';

  @override
  String previewOwesMe(String amount) {
    return 'Ol maňa $amount bermeli';
  }

  @override
  String previewIOwe(String amount) {
    return 'Men oňa $amount bermeli';
  }

  @override
  String get previewBalanced => 'Hasap deň';

  @override
  String get actionSaved => 'Saklandy';

  @override
  String get textNoteHint => 'Belligiňizi ýazyň…';

  @override
  String get noteSavedToast => 'Bellige alyndy';

  @override
  String get noteSavedView => 'Görmek';

  @override
  String get hasaplarTabDebts => 'Algy-bergi';

  @override
  String get quickNoteCardCaption => 'Bellikler sahypasyna düşer';

  @override
  String get totalReceivable => 'Algy';

  @override
  String get totalPayable => 'Bergi';

  @override
  String get total => 'Jemi';

  @override
  String get expensesThisMonth => 'Çykdajylar (bu aý)';

  @override
  String get overdue => 'Möhleti geçen';

  @override
  String overdueCount(int count) {
    return '$count hasabyň möhleti geçen';
  }

  @override
  String get entries => 'Algy/Bergi';

  @override
  String get payments => 'Tölegler';

  @override
  String get expenses => 'Çykdajylar';

  @override
  String get addEntry => 'Algy/Bergi goş';

  @override
  String get addPayment => 'Töleg goş';

  @override
  String get addContact => 'Kontakt goş';

  @override
  String get save => 'Sakla';

  @override
  String get cancel => 'Ýatyr';

  @override
  String get confirm => 'Tassykla';

  @override
  String get delete => 'Poz';

  @override
  String get edit => 'Üýtget';

  @override
  String get amount => 'Mukdar';

  @override
  String get currency => 'Walýuta';

  @override
  String get rate => 'Kurs';

  @override
  String get dueDate => 'Möhleti';

  @override
  String get entryDate => 'Sene';

  @override
  String get note => 'Bellik';

  @override
  String get attachments => 'Goşundylar';

  @override
  String get attachPhoto => 'Surat goş';

  @override
  String get attachDocument => 'Resminama goş';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galereýa';

  @override
  String get attachmentTooLarge => 'Faýl 25 MB-dan uly bolup bilmez';

  @override
  String get attachmentFailed => 'Goşundyny goşup bolmady';

  @override
  String get receivable => 'Algy';

  @override
  String get payable => 'Bergi';

  @override
  String get customer => 'Müşderi';

  @override
  String get supplier => 'Üpjünçi';

  @override
  String get both => 'Ikisi hem';

  @override
  String get cash => 'Nagt';

  @override
  String get bank => 'Bank';

  @override
  String get mixed => 'Garyşyk';

  @override
  String get statusOpen => 'Açyk';

  @override
  String get statusPartial => 'Bölekleýin';

  @override
  String get remainingLabel => 'Galan';

  @override
  String get statusClosed => 'Ýapyk';

  @override
  String get statusOverpaid => 'Artyk tölenilen';

  @override
  String get creditBalance => 'Artyk töleg galyndysy';

  @override
  String overpaymentCreated(String amount, String currency) {
    return 'Artyk töleg: $amount $currency karz galdy';
  }

  @override
  String get licenseCode => 'Lisenziýa kody';

  @override
  String get voiceEntry => 'Ses bilen giriziş';

  @override
  String get recordAudio => 'Ses ýaz';

  @override
  String get parseVoice => 'Sesi derle';

  @override
  String get voicePreview => 'Netijäni gözden geçir';

  @override
  String get voiceConfirm => 'Tassykla we sakla';

  @override
  String get noInternet => 'Internet ýok. Ses giriziş elýeterli däl.';

  @override
  String get pinSetup => 'PIN kody belläň';

  @override
  String get pinEnter => 'PIN kody giriziň';

  @override
  String get pinIncorrect => 'Nädogry PIN kody';

  @override
  String get cloudBackup => 'Bulut ätiýaçlyk nusgasy';

  @override
  String get exportJson => 'Ätiýaçlyk nusga (JSON)';

  @override
  String get importJson => 'Ýükle (JSON)';

  @override
  String get emptyContacts => 'Kontakt ýok. Täze kontakt goşuň.';

  @override
  String get emptyEntries => 'Entek algy-bergi ýok. Goşmak üçin «+» basyň.';

  @override
  String get emptyPayments => 'Töleg ýok.';

  @override
  String get quickActions => 'Çalt amallar';

  @override
  String get favoriteContacts => 'Saýlanan kontaktlar';

  @override
  String get recentTransactions => 'Soňky hereketler';

  @override
  String get contact => 'Kontakt';

  @override
  String get selectContact => 'Kontakt saýlaň';

  @override
  String get entryType => 'Hasap görnüşi';

  @override
  String get settlementType => 'Hasaplaşyk';

  @override
  String get advancedOptions => 'Goşmaça';

  @override
  String get kassa => 'Kassa';

  @override
  String get kassaBalance => 'Kassa galyndysy';

  @override
  String get cashIn => 'Girdi';

  @override
  String get cashOut => 'Çykdy';

  @override
  String get openingCashBalance => 'Başlangyç nagt galyndy';

  @override
  String get addCashIn => 'Girdi';

  @override
  String get addCashOut => 'Pul çykdy';

  @override
  String get kassaEmpty =>
      'Nagt hereket ýok. Nagt tölegler we çykdajylar şu ýerde görüner.';

  @override
  String get kassaShowLabel => 'Kassany görkez';

  @override
  String get upgradeKassa => 'Kassa Pro bölümi';

  @override
  String get due => 'Möhletli';

  @override
  String get settlementCash => 'Nagt söwda';

  @override
  String get settlementHint =>
      'Nagt söwda — şu wagt ýapylýar, kassa düşýär. Möhletli — açyk karz bolup galýar.';

  @override
  String get fieldRequired => 'Bu meýdan hökmany';

  @override
  String get amountMustBePositive => 'Mukdar noldan uly bolmaly';

  @override
  String get rateMustBePositive => 'Kurs noldan uly bolmaly';

  @override
  String get applyCreditTitle => 'Karz galyndysy bar';

  @override
  String get applyCreditBody =>
      'Bu kontaktyň açyk karz galyndysy bar. Täze hasaba ulanmakçymy?';

  @override
  String get editEntry => 'Hasaby üýtget';

  @override
  String get selectDate => 'Sene saýlaň';

  @override
  String get received => 'Alynan';

  @override
  String get sent => 'Berilen';

  @override
  String get paymentDirection => 'Töleg ugry';

  @override
  String get paymentDate => 'Töleg senesi';

  @override
  String get paymentMethod => 'Töleg usuly';

  @override
  String get methodGoods => 'Haryt bilen';

  @override
  String get methodForgiven => 'Bagyşlandy';

  @override
  String get settleOtherWay => 'Başga usul bilen ýapmak';

  @override
  String get paymentKassaNoChange => 'Kassa üýtgemez';

  @override
  String get paymentKassaCashInHint => 'Nagt alnan töleg kassany artdyrýar';

  @override
  String get paymentKassaCashOutHint => 'Nagt berlen töleg kassany azaldýar';

  @override
  String get paymentKassaBankHint => 'Bank tölegi kassany üýtgetmez';

  @override
  String get paymentKassaMixedHint =>
      'Garyşyk töleg häzir kassa hökmünde hasaplanýar';

  @override
  String get allocationPreview => 'Paýlamak gözegçiligi';

  @override
  String get paymentReceivedTitle => 'Töleg alyndy';

  @override
  String get paymentSentTitle => 'Töleg berildi';

  @override
  String get allocationApplied => 'ULANYLDY';

  @override
  String get allocationCovered => 'Örtüldi';

  @override
  String allocationEntryNumber(int number) {
    return 'Hasap #$number';
  }

  @override
  String get back => 'Yza';

  @override
  String get confirmAndSave => 'Tassyk we sakla';

  @override
  String get overpaymentTitle => 'Artyk töleg';

  @override
  String overpaymentCreditMessage(String amount) {
    return '$amount artyk tölegine geçer';
  }

  @override
  String get willBeClosed => 'Ýapyljak';

  @override
  String get willBePartial => 'Bölekleýin töleniljek';

  @override
  String get paymentSaved => 'Töleg saklandy';

  @override
  String get editPayment => 'Tölegi üýtget';

  @override
  String get noOpenEntries => 'Açyk hasap ýok';

  @override
  String get search => 'Gözleg';

  @override
  String get all => 'Hemmesi';

  @override
  String get editContact => 'Kontakty üýtget';

  @override
  String get phone => 'Telefon';

  @override
  String get favorite => 'Saýlanan';

  @override
  String get exportStatement => 'Hasabat çykar (PDF)';

  @override
  String get contactDeleted => 'Kontakt öçürildi';

  @override
  String get deleteContactTitle => 'Kontakty öçür';

  @override
  String get deleteContactQuestion => 'Bu kontakty öçürmekçimi?';

  @override
  String get undo => 'Yza al';

  @override
  String get contactType => 'Kontakt görnüşi';

  @override
  String get enterPin => 'PIN giriziň';

  @override
  String get wrongPin => 'Nädogry PIN';

  @override
  String get pinLocked => 'PIN gulplandy — 30 s garaşyň';

  @override
  String pinAttemptsRemaining(int count) {
    return '$count synanyşyk galdy';
  }

  @override
  String get settings => 'Sazlamalar';

  @override
  String get displayCurrency => 'Görkeziliş walýutasy';

  @override
  String get defaultCurrency => 'Deslapky walýuta';

  @override
  String get defaultRate => 'Deslapky kurs';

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
  String get setPinTitle => 'PIN belläň';

  @override
  String get confirmPinTitle => 'PIN-i tassyklaň';

  @override
  String get pinMismatch => 'PIN-ler deň däl, täzeden synanyşyň';

  @override
  String get pinSet => 'PIN bellendi';

  @override
  String get expenseTracking => 'Çykdajy hasaby';

  @override
  String get expenseTrackingDesc => 'Çykdajylary yzarlamagy açyp/öçür';

  @override
  String get autoApplyCredit => 'Artyk tölegi awtomatik ulanmak';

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
  String get exportSection => 'Eksport';

  @override
  String get excelFile => 'Excel faýly';

  @override
  String get jsonBackupSubtitle => 'JSON ätiýaçlyk nusgasy';

  @override
  String get backupCreateAction => 'Ýaz';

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
  String get confirmFileRestoreTitle => 'Faýldan dikeltmek?';

  @override
  String get confirmCloudRestoreTitle => 'Bulutdan dikeltmek?';

  @override
  String get confirmRestoreBody =>
      'Häzirki maglumatlaryň hemmesi ätiýaçlyk nusgadaky maglumatlar bilen çalşyrylar.';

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
  String get cloudBackupSection => 'Bulut ätiýaçlanmasy';

  @override
  String get cloudAccount => 'Bulut hasaby';

  @override
  String get signIn => 'Giriş';

  @override
  String get signOut => 'Çykyş';

  @override
  String get emailHint => 'E-poçta';

  @override
  String get passwordHint => 'Açar söz';

  @override
  String get signingIn => 'Girilýär…';

  @override
  String signInFailed(String error) {
    return 'Giriş başartmady: $error';
  }

  @override
  String signedInAs(String email) {
    return 'Giriş edilen: $email';
  }

  @override
  String get phoneHint => 'Telefon ýa-da e-poçta';

  @override
  String get createAccountToggle => 'Hasabyňyz ýokmy? Dörediň';

  @override
  String get haveAccountToggle => 'Hasabyňyz barmy? Giriň';

  @override
  String get createAccountCta => 'Hasap döret';

  @override
  String get forgotPassword => 'Açar sözi unutdyňyzmy?';

  @override
  String get signUpFailed => 'Hasap döretmek başartmady. Gaýtadan synanyşyň.';

  @override
  String get accountExists => 'Bu telefon ýa-da e-poçta eýýäm hasaba alnan.';

  @override
  String get invalidPhone => 'Telefon ýa-da e-poçta nädogry.';

  @override
  String get passwordTooShort => 'Açar söz azyndan 6 simwol bolmaly.';

  @override
  String get recoveryCodeTitle => 'Dikeldiş kody';

  @override
  String get recoveryCodeBody =>
      'Açar sözüňizi unutsaňyz, hasabyňyzy diňe şu kod bilen dikeldip bilersiňiz. Ony ygtybarly ýerde saklaň — bu kod gaýtadan görkezilmez.';

  @override
  String get copyCode => 'Nusgala';

  @override
  String get codeCopied => 'Kod nusgalandy';

  @override
  String get recoveryCodeSavedCta => 'Sakladym';

  @override
  String get recoverTitle => 'Açar sözi dikelt';

  @override
  String get recoveryCodeHint => 'Dikeldiş kody';

  @override
  String get newPasswordHint => 'Täze açar söz';

  @override
  String get resetPasswordCta => 'Açar sözi täzele';

  @override
  String get recoverFailed => 'Dikeltmek başartmady. Gaýtadan synanyşyň.';

  @override
  String get invalidRecoveryCode => 'Dikeldiş kody nädogry.';

  @override
  String get passwordResetSuccess => 'Açar söz täzelendi.';

  @override
  String get changePhoneTitle => 'Girişi üýtget';

  @override
  String get changePhoneNav => 'Girişi üýtget';

  @override
  String get newPhoneHint => 'Täze telefon ýa-da e-poçta';

  @override
  String get changePhoneCta => 'Üýtget';

  @override
  String get changePhoneSuccess => 'Giriş üýtgedildi.';

  @override
  String get changePhoneFailed => 'Üýtgetmek başartmady. Gaýtadan synanyşyň.';

  @override
  String get phoneInUse => 'Bu telefon ýa-da e-poçta eýýäm ulanylýar.';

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
  String get activatingLicense => 'Işjeňleşdirilýär…';

  @override
  String licensePhoneBound(String phone) {
    return 'Lisenziýa $phone belgä baglandy. Programmany täzeden gurnanyňyzda dikeltmek üçin bu belgini ýadyňyzda saklaň.';
  }

  @override
  String get licenseContinue => 'Dowam etmek';

  @override
  String get featuresUnlocked => 'Açylan mümkinçilikler';

  @override
  String get recycleBin => 'Zyňyndylar gutusy';

  @override
  String get contacts => 'Kontaktlar';

  @override
  String get restore => 'Dikelt';

  @override
  String get permanentDelete => 'Hemişelik öç';

  @override
  String get emptyBin => 'Gutyny arassala';

  @override
  String get confirmEmptyBin => 'Gutyny arassalamak isleýärsiňizmi?';

  @override
  String get confirmPermanentDelete => 'Hemişelik öçürmek isleýärsiňizmi?';

  @override
  String get binIsEmpty => 'Guty boş';

  @override
  String get exportPdf => 'PDF çykar';

  @override
  String get exportExcel => 'Excel çykar';

  @override
  String get reports => 'Hasabatlar';

  @override
  String get dateRange => 'Sene aralygy';

  @override
  String get from => 'Başlangyç';

  @override
  String get to => 'Ahyry';

  @override
  String get contactStatement => 'Kontakt hasabaty (PDF)';

  @override
  String get allEntriesExcel => 'Ähli ýazgylary (Excel)';

  @override
  String get uploadToCloud => 'Buluda ýükle';

  @override
  String get restoreFromCloud => 'Bulutdan dikelt';

  @override
  String get cloudUploadSuccess => 'Ätiýaçlyk nusgasy ýüklendi';

  @override
  String get cloudRestoreSuccess => 'Maglumatlar dikeldildi';

  @override
  String get noCloudBackupFound => 'Bulut nusgasy ýok';

  @override
  String cloudOperationFailed(String error) {
    return 'Ýalňyşlyk: $error';
  }

  @override
  String get about => 'Programma barada';

  @override
  String get version => 'Wersiýa';

  @override
  String get expensesTitle => 'Çykdajylar';

  @override
  String get navExpenses => 'Çykdajylar';

  @override
  String get expense => 'Çykdajy';

  @override
  String get addExpense => 'Çykdajy goş';

  @override
  String get editExpense => 'Çykdajyny üýtget';

  @override
  String get expenseAmount => 'Mukdar';

  @override
  String get expenseCategory => 'Kategoriýa';

  @override
  String get expenseMethod => 'Töleg usuly';

  @override
  String get expenseMethodCash => 'Nagt';

  @override
  String get expenseMethodBank => 'Bank';

  @override
  String get expenseDate => 'Çykdajy senesi';

  @override
  String get expenseNote => 'Bellik';

  @override
  String get totalOut => 'Jemi çykdajy';

  @override
  String get newCategory => 'Täze kategoriýa';

  @override
  String get expensesByCategory => 'Kategoriýa boýunça çykdajylar';

  @override
  String get selectCategory => 'Kategoriýa saýlaň';

  @override
  String categoryShare(String percentage) {
    return '$percentage%';
  }

  @override
  String get emptyExpenses => 'Çykdajy ýok';

  @override
  String get expenseCategoryRent => 'Kärende';

  @override
  String get expenseCategoryTransport => 'Ulag';

  @override
  String get expenseCategoryUtilities => 'Jemagat hyzmatlary';

  @override
  String get expenseCategoryWages => 'Aýlyk';

  @override
  String get expenseCategoryGoods => 'Harytlar';

  @override
  String get expenseCategoryFood => 'Iýmit';

  @override
  String get expenseCategoryCommunication => 'Aragatnaşyk';

  @override
  String get expenseCategoryOther => 'Beýleki';

  @override
  String get thisWeek => 'Bu hepde';

  @override
  String get thisMonth => 'Bu aý';

  @override
  String get customRange => 'Saýlanan aralyk';

  @override
  String get loading => 'Ýüklenýär...';

  @override
  String get errorLoadingData => 'Maglumat ýüklenip bilmedi';

  @override
  String get unknown => 'Näbelli';

  @override
  String get upgradeTitle => 'Toý depderi Pro';

  @override
  String get upgradeFreeLimitReached => 'Mugt çäk doldy';

  @override
  String get upgradeProFeature => 'Bu Pro mümkinçiligi';

  @override
  String get upgradeContactToActivate =>
      'Işjeňleşdirmek üçin biziň bilen habarlaşyň';

  @override
  String get upgradeHaveCode => 'Işjeňleşdiriş kodym bar';

  @override
  String get upgradeContinueFree => 'Mugt dowam et';

  @override
  String get upgradeProBenefits =>
      'Pro-da çäksiz kontaktlar, hasaplar, tölegler we çykdajylar';

  @override
  String get upgradeGetPro => 'Pro satyn al';

  @override
  String get smartAddTitle => 'Tekst bilen giriziş';

  @override
  String get smartAddHint => 'Mysal: \'Ahmed 500 manat berdi\'';

  @override
  String get smartAddExample => 'Mysal:';

  @override
  String get smartAddParse => 'Derňe';

  @override
  String get smartAddParsing => 'Işlenýär...';

  @override
  String get smartAddProcessing => 'Tekst işlenýär';

  @override
  String get smartAddSelectContact => 'Saýlaň';

  @override
  String get smartAddSave => 'Tassykla we sakla';

  @override
  String get optionPayment => 'Töleg';

  @override
  String get optionNewDebt => 'Täze hasap';

  @override
  String get paymentSettleHint => 'Bar bolan hasaby ýapýar';

  @override
  String get newDebtHint => 'Täze algy/bergi açýar';

  @override
  String get upgradeExcelExport => 'Excel çykarmak Pro bölümü';

  @override
  String get upgradeIouSharing => 'Hasabat paýlaşmak Pro bölümü';

  @override
  String get upgradeCloudBackup => 'Bulut ätiýaçlanmasy Pro bölümü';

  @override
  String get upgradeVoice => 'Ses bilen giriziş Pro bölümü';

  @override
  String get upgradeSmartAdd => 'Tekst bilen giriziş Pro bölümü';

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
  String get chooseLanguage => 'Dili saýlaň';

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
  String get greetingNight => 'Gijäňiz haýyrly';

  @override
  String get greetingMorning => 'Ertiriňiz haýyrly';

  @override
  String get greetingDay => 'Gündiziňiz haýyrly';

  @override
  String get greetingEvening => 'Agşamyňyz haýyrly';

  @override
  String get netBalance => 'Sap galyndy';

  @override
  String get appTagline => 'Maliýe hasap depderiňiz';

  @override
  String get moveToRecycleBinQuestion => 'Zyňyndylar gutusyna geçirilsinmi?';

  @override
  String get movedToRecycleBin => 'Zyňyndylar gutusyna geçirildi';

  @override
  String get deleteError => 'Öçürmekde ýalňyşlyk boldy';

  @override
  String get paymentDeleteBlocked =>
      'Bu tölegi öçürip bolmady: baglanan karz galyndysy eýýäm ulanyldy.';

  @override
  String genericError(String error) {
    return 'Ýalňyşlyk: $error';
  }

  @override
  String get confirmTitle => 'Tassyklaň';

  @override
  String get result => 'NETIJE';

  @override
  String get typeLabel => 'Görnüş';

  @override
  String get retry => 'Täzeden';

  @override
  String get tryAgain => 'Gaýtadan synanyşyň';

  @override
  String get today => 'Şu gün';

  @override
  String get voiceTagline => 'Ses bilen örän aňsat';

  @override
  String get voiceLockedBody =>
      'Ses bilen hasap girizmek Pro-da elýeterli. Bir gezeklik işjeňleşdiriş.';

  @override
  String get unlockLicense => 'Lisenziýany açmak';

  @override
  String get voiceSayEntry => 'Hasaby aýdyň';

  @override
  String get voiceExample => '«Ahmede 500 manat algy» ýaly aýdyň';

  @override
  String get voiceTapToStop => 'Saklamak üçin basyň';

  @override
  String get voiceProcessing => 'Ses işlenýär';

  @override
  String get voiceTranscriptLabel => 'Eşidilen söz';

  @override
  String get workspace => 'Iş giňişligi';

  @override
  String get pinSubtitle => '6 sanly kod';

  @override
  String get autoApplyCreditDesc =>
      'Artyk töleg indiki açyk hasaba awtomatiki geçer';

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
  String trialDaysLeft(int count) {
    return 'Pro synag: $count gün galdy';
  }

  @override
  String get trialEndsToday => 'Pro synag şu gün gutarýar';

  @override
  String licenseExpiresSoon(int count) {
    return 'Pro $count günden gutarýar — uzaltmagy unutmaň';
  }

  @override
  String get statementTitle => 'Hasabat';

  @override
  String statementDate(String date) {
    return 'Senesi: $date';
  }

  @override
  String statementOwedToYou(String amount) {
    return 'Size bergi: $amount';
  }

  @override
  String statementYouOwe(String amount) {
    return 'Siziň bergiňiz: $amount';
  }

  @override
  String get statementBalanceLabel => 'Galan';

  @override
  String get statementSettledLabel => 'Ýapylan hasaplar';

  @override
  String get shareExport => 'Paýlaş';

  @override
  String get shareExportDesc => 'Hasabaty PDF ýa-da Excel görnüşinde paýlaş';

  @override
  String get documentLanguage => 'Resminamanyň dili';

  @override
  String get exportFormat => 'Format';

  @override
  String get pdfStatement => 'PDF göçürme';

  @override
  String get pdfStatementDesc => 'Professional hasap göçürmesi';

  @override
  String get accountStatement => 'Hasap göçürmesi';

  @override
  String get statementActivity => 'Hereketleriň taryhy';

  @override
  String get debit => 'Debet';

  @override
  String get credit => 'Kredit';

  @override
  String get descriptionLabel => 'Beýany';

  @override
  String get openingBalance => 'Başlangyç balans';

  @override
  String get closingBalance => 'Jemleýji balans';

  @override
  String get paymentsReceived => 'Alnan tölegler';

  @override
  String get paymentsSent => 'Berlen tölegler';

  @override
  String pageOf(String current, String total) {
    return 'Sahypa $current/$total';
  }

  @override
  String get statusLabel => 'Ýagdaý';

  @override
  String get balance => 'Galyndy';

  @override
  String get direction => 'Ugur';

  @override
  String get fieldLabelFullName => 'ADY WE FAMILIÝASY';

  @override
  String get favoriteSubtitle => 'Iň üstünde görkez';

  @override
  String get notePlaceholder => 'Goşmaça bellik...';

  @override
  String get sectionDetails => 'Maglumat';

  @override
  String get receivableSubtitle => 'Ol maňa bermeli';

  @override
  String get payableSubtitle => 'Men oňa bermeli';

  @override
  String get directionReceivedLabel => 'Aldym';

  @override
  String get directionReceivedSubtitle => 'Pul geldi';

  @override
  String get directionSentLabel => 'Berdim';

  @override
  String get directionSentSubtitle => 'Pul gitdi';

  @override
  String get writeDebtAction => 'Karz ýaz';

  @override
  String get quickPeopleSection => 'Adamlar';

  @override
  String contactOwesYouChip(String name, String amount) {
    return '$name size bermeli: $amount';
  }

  @override
  String youOweContactChip(String name, String amount) {
    return 'Siz $name bermeli: $amount';
  }

  @override
  String get noOpenDebtChip => 'Açyk karz ýok — artyk töleg hökmünde ýazylar';

  @override
  String get paymentAmountLabel => 'Töleg mukdary';

  @override
  String get whoLabel => 'Kim';

  @override
  String get nextAllocate => 'Indiki: Ýerleşdirmek';

  @override
  String get discardTitle => 'Çykmak?';

  @override
  String get discardBody => 'Girizen maglumatlaryňyz ýitiriler.';

  @override
  String get discardConfirm => 'Çyk';

  @override
  String get discardCancel => 'Gal';

  @override
  String get paymentLockedError =>
      'Bu tölegi üýtgedip bolmaýar: karz galyndysy ulanylan.';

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
  String get welcomeTitle => 'Hoş geldiňiz!';

  @override
  String get welcomeNameLabel => 'Adyňyz (islege bagly)';

  @override
  String get welcomeNameHint => 'Adyňyzy ýazyň';

  @override
  String get welcomeGuideLine => 'Doly gollanma Sazlamalarda elýeterli.';

  @override
  String get welcomeOpenGuide => 'Gollanmany aç';

  @override
  String get welcomeSkip => 'Geç';

  @override
  String get inboxTitle => 'Gelen gutujyk';

  @override
  String get inboxEmpty => 'Hiç zat ýok. Ses ýazyň ýa-da surat düşüriň.';

  @override
  String inboxPendingCount(int count) {
    return '$count ýazgy garaşýar';
  }

  @override
  String get inboxShowDone => 'Tamamlananlary görkez';

  @override
  String get inboxHideDone => 'Tamamlananlary gizle';

  @override
  String get inboxCreateEntry => 'Ýazgy döret';

  @override
  String get inboxDeleteCapture => 'Pozuşy tassykla';

  @override
  String get inboxDeleteCaptureBody => 'Bu ýazgy we faýl hemişelik öçüriler.';

  @override
  String get captureVoice => 'Ses ýaz';

  @override
  String get capturePhoto => 'Surat düşür';

  @override
  String get captureGallery => 'Galerýadan saýla';

  @override
  String get captureSaveNote => 'Belligi sakla';

  @override
  String get captureOptionalNote => 'Bellik (islege bagly)';

  @override
  String get captureDiscard => 'Pozuşy tassykla';

  @override
  String get captureDiscardBody => 'Bu ýazgy pozular.';

  @override
  String get captureRecording => 'Ýazgy barýar…';

  @override
  String get captureTimeCap => 'Iň köp 90 sek';

  @override
  String get capturePhotoRetake => 'Täzeden düşür';

  @override
  String get capturePhotoPreview => 'Surat';

  @override
  String get captureNotOnDevice => 'Bu enjamda ýok';

  @override
  String inboxDashboardNudge(int count) {
    return '$count ses/surat garaşýar';
  }

  @override
  String get autoInsertButton => 'Awtomatik giriziş';

  @override
  String get autoInsertParseAll => 'Hemmesini derle';

  @override
  String get autoInsertConfirmTitle => 'Dörediljek ýazgy';

  @override
  String get autoInsertConfirmSave => 'Tassykla we sakla';

  @override
  String get autoInsertConfirmCancel => 'Düzet';

  @override
  String get autoInsertNoNetwork => 'Internet ýok. El bilen giriziň.';

  @override
  String get autoInsertNotConfigured => 'Serwer sazlanmadyk.';

  @override
  String autoInsertError(String reason) {
    return 'Ses düşünip bolmady: $reason';
  }

  @override
  String get autoInsertContactUnresolved => 'Kontakty saýlaň';

  @override
  String get autoInsertBatchDone => 'Hemmesi işlendi';

  @override
  String get proFeatureAutoInsert => 'Ses ýazgylaryny awtomatik girizmek (Pro)';

  @override
  String get yesterday => 'Düýn';

  @override
  String get history => 'Taryh';

  @override
  String get contactNotFound => 'Kontakt tapylmady';

  @override
  String get deleteAccount => 'Hasaby öçür';

  @override
  String get deleteAccountConfirmTitle => 'Hasaby öçürmeli?';

  @override
  String get deleteAccountConfirmBody =>
      'Hasabyňyz we ähli bulut ätiýaçlyk nusgalary hemişelik öçüriler. Bu yza gaýtaryp bolmaýar.';

  @override
  String get deleteAccountError => 'Hasaby öçürip bolmady';

  @override
  String get deleteAccountSuccess => 'Hasap öçürildi';

  @override
  String get deleteLocalDataTitle =>
      'Bu telefondaky maglumatlar hem öçürilsinmi?';

  @override
  String get deleteLocalDataBody =>
      'Hasabyňyz öçürildi. Şu telefonda saklanýan hasaplaşyk maglumatlaryny hem öçürmek isleýärsiňizmi? Bu yza gaýtaryp bolmaýar.';

  @override
  String get deleteLocalDataConfirm => 'Telefondan öçür';

  @override
  String get keepLocalData => 'Galdyr';

  @override
  String get localDataDeleted => 'Telefondaky maglumatlar öçürildi';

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
