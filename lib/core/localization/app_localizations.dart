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

  /// No description provided for @dashboardTitle.
  ///
  /// In tk, this message translates to:
  /// **'Baş sahypa'**
  String get dashboardTitle;

  /// No description provided for @navDashboard.
  ///
  /// In tk, this message translates to:
  /// **'Baş sahypa'**
  String get navDashboard;

  /// No description provided for @navTransactions.
  ///
  /// In tk, this message translates to:
  /// **'Hereketler'**
  String get navTransactions;

  /// No description provided for @navContacts.
  ///
  /// In tk, this message translates to:
  /// **'Kontaktlar'**
  String get navContacts;

  /// No description provided for @navSettings.
  ///
  /// In tk, this message translates to:
  /// **'Sazlamalar'**
  String get navSettings;

  /// No description provided for @navHasaplar.
  ///
  /// In tk, this message translates to:
  /// **'Depder'**
  String get navHasaplar;

  /// No description provided for @navNotes.
  ///
  /// In tk, this message translates to:
  /// **'Bellikler'**
  String get navNotes;

  /// No description provided for @addSheetTitle.
  ///
  /// In tk, this message translates to:
  /// **'Näme goşmaly?'**
  String get addSheetTitle;

  /// No description provided for @addSheetOpen.
  ///
  /// In tk, this message translates to:
  /// **'Goş'**
  String get addSheetOpen;

  /// No description provided for @addSheetGroupPeople.
  ///
  /// In tk, this message translates to:
  /// **'Algy-Bergi'**
  String get addSheetGroupPeople;

  /// No description provided for @addSheetGroupCash.
  ///
  /// In tk, this message translates to:
  /// **'Kassa'**
  String get addSheetGroupCash;

  /// No description provided for @addSheetTolegSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Karz üçin pul geldi ýa gitdi'**
  String get addSheetTolegSubtitle;

  /// No description provided for @addSheetExpenseSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Kärende, ýangyç…'**
  String get addSheetExpenseSubtitle;

  /// No description provided for @addCashInSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Söwda, goýum'**
  String get addCashInSubtitle;

  /// No description provided for @addCashOutSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Diňe kassadan pul alyndy'**
  String get addCashOutSubtitle;

  /// No description provided for @addSheetKassaTolegSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Nagt töleg'**
  String get addSheetKassaTolegSubtitle;

  /// No description provided for @kassaAdd.
  ///
  /// In tk, this message translates to:
  /// **'Goş'**
  String get kassaAdd;

  /// No description provided for @kassaKindPaymentIn.
  ///
  /// In tk, this message translates to:
  /// **'Töleg alyndy'**
  String get kassaKindPaymentIn;

  /// No description provided for @kassaKindPaymentOut.
  ///
  /// In tk, this message translates to:
  /// **'Töleg berildi'**
  String get kassaKindPaymentOut;

  /// No description provided for @kassaKindSale.
  ///
  /// In tk, this message translates to:
  /// **'Nagt söwda'**
  String get kassaKindSale;

  /// No description provided for @kassaRowCashBuy.
  ///
  /// In tk, this message translates to:
  /// **'Nagt satyn alma'**
  String get kassaRowCashBuy;

  /// No description provided for @dueCashLentLabel.
  ///
  /// In tk, this message translates to:
  /// **'Karz berildi'**
  String get dueCashLentLabel;

  /// No description provided for @dueCashBorrowedLabel.
  ///
  /// In tk, this message translates to:
  /// **'Karz alyndy'**
  String get dueCashBorrowedLabel;

  /// No description provided for @adjustmentInLabel.
  ///
  /// In tk, this message translates to:
  /// **'Pul goýdum'**
  String get adjustmentInLabel;

  /// No description provided for @adjustmentOutLabel.
  ///
  /// In tk, this message translates to:
  /// **'Pul aldym'**
  String get adjustmentOutLabel;

  /// No description provided for @kassaCountAction.
  ///
  /// In tk, this message translates to:
  /// **'Sanadym'**
  String get kassaCountAction;

  /// No description provided for @kassaCountPrompt.
  ///
  /// In tk, this message translates to:
  /// **'Kassada näçe pul bar?'**
  String get kassaCountPrompt;

  /// No description provided for @kassaCountNote.
  ///
  /// In tk, this message translates to:
  /// **'Sanaw düzedişi'**
  String get kassaCountNote;

  /// No description provided for @kassaSetupPrompt.
  ///
  /// In tk, this message translates to:
  /// **'Häzir kassaňyzda näçe pul bar?'**
  String get kassaSetupPrompt;

  /// No description provided for @kassaSetupStart.
  ///
  /// In tk, this message translates to:
  /// **'Başla'**
  String get kassaSetupStart;

  /// No description provided for @kassaLockedBackfill.
  ///
  /// In tk, this message translates to:
  /// **'Nagt hereketleriňiz eýýäm ýazylýar — Pro açylanda kassa taryhyňyz taýýar bolar.'**
  String get kassaLockedBackfill;

  /// No description provided for @settlementLater.
  ///
  /// In tk, this message translates to:
  /// **'Soň tölär'**
  String get settlementLater;

  /// No description provided for @settlementNow.
  ///
  /// In tk, this message translates to:
  /// **'Häzir töledi'**
  String get settlementNow;

  /// No description provided for @settlementQuestion.
  ///
  /// In tk, this message translates to:
  /// **'Töleg?'**
  String get settlementQuestion;

  /// No description provided for @quickNoteSection.
  ///
  /// In tk, this message translates to:
  /// **'Çalt bellik — soň hasaba geçirersiňiz'**
  String get quickNoteSection;

  /// No description provided for @voiceNoteTile.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen bellik'**
  String get voiceNoteTile;

  /// No description provided for @textNoteTile.
  ///
  /// In tk, this message translates to:
  /// **'Tekst bilen bellik'**
  String get textNoteTile;

  /// No description provided for @actionMoneyIn.
  ///
  /// In tk, this message translates to:
  /// **'Pul aldym'**
  String get actionMoneyIn;

  /// No description provided for @actionMoneyOut.
  ///
  /// In tk, this message translates to:
  /// **'Pul berdim'**
  String get actionMoneyOut;

  /// No description provided for @actionGoodsOut.
  ///
  /// In tk, this message translates to:
  /// **'Haryt berdim'**
  String get actionGoodsOut;

  /// No description provided for @actionGoodsIn.
  ///
  /// In tk, this message translates to:
  /// **'Haryt aldym'**
  String get actionGoodsIn;

  /// No description provided for @actionContactPresent.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt bar'**
  String get actionContactPresent;

  /// No description provided for @actionContactPresentSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Karzyna ýa-da nagt söwda we karz tölegleri'**
  String get actionContactPresentSubtitle;

  /// No description provided for @actionContactAbsent.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt ýok'**
  String get actionContactAbsent;

  /// No description provided for @actionContactAbsentSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Nagt haryt söwdasy, çykdajy we kassa hereketleri'**
  String get actionContactAbsentSubtitle;

  /// No description provided for @actionWhoTitle.
  ///
  /// In tk, this message translates to:
  /// **'Kim bilen?'**
  String get actionWhoTitle;

  /// No description provided for @actionNoPerson.
  ///
  /// In tk, this message translates to:
  /// **'Adam ýok'**
  String get actionNoPerson;

  /// No description provided for @actionIntentTitle.
  ///
  /// In tk, this message translates to:
  /// **'Näme boldy?'**
  String get actionIntentTitle;

  /// No description provided for @operationCreditSale.
  ///
  /// In tk, this message translates to:
  /// **'Karzyna haryt satdym'**
  String get operationCreditSale;

  /// No description provided for @operationCashSale.
  ///
  /// In tk, this message translates to:
  /// **'Nagt satdym'**
  String get operationCashSale;

  /// No description provided for @operationCashGoodsSale.
  ///
  /// In tk, this message translates to:
  /// **'Nagt haryt satdym'**
  String get operationCashGoodsSale;

  /// No description provided for @operationCreditPurchase.
  ///
  /// In tk, this message translates to:
  /// **'Karzyna haryt aldym'**
  String get operationCreditPurchase;

  /// No description provided for @operationCashPurchase.
  ///
  /// In tk, this message translates to:
  /// **'Nagt aldym'**
  String get operationCashPurchase;

  /// No description provided for @operationCashGoodsPurchase.
  ///
  /// In tk, this message translates to:
  /// **'Nagt haryt aldym'**
  String get operationCashGoodsPurchase;

  /// No description provided for @operationReceivablePayment.
  ///
  /// In tk, this message translates to:
  /// **'Algymdan töleg aldym'**
  String get operationReceivablePayment;

  /// No description provided for @operationPayablePayment.
  ///
  /// In tk, this message translates to:
  /// **'Bergimden töledim'**
  String get operationPayablePayment;

  /// No description provided for @operationLoanGiven.
  ///
  /// In tk, this message translates to:
  /// **'Karz pul berdim'**
  String get operationLoanGiven;

  /// No description provided for @operationLoanReceived.
  ///
  /// In tk, this message translates to:
  /// **'Karz pul aldym'**
  String get operationLoanReceived;

  /// No description provided for @repaymentActions.
  ///
  /// In tk, this message translates to:
  /// **'Karzy azaltmak'**
  String get repaymentActions;

  /// No description provided for @operationCashDeposit.
  ///
  /// In tk, this message translates to:
  /// **'Kassa pul goýdum'**
  String get operationCashDeposit;

  /// No description provided for @operationCashWithdrawal.
  ///
  /// In tk, this message translates to:
  /// **'Kassadan pul aldym'**
  String get operationCashWithdrawal;

  /// No description provided for @intentNewDebt.
  ///
  /// In tk, this message translates to:
  /// **'Karz köpelýär'**
  String get intentNewDebt;

  /// No description provided for @intentDebtPayment.
  ///
  /// In tk, this message translates to:
  /// **'Karz azalýar'**
  String get intentDebtPayment;

  /// No description provided for @intentPaidNow.
  ///
  /// In tk, this message translates to:
  /// **'Karz üýtgemeýär'**
  String get intentPaidNow;

  /// No description provided for @intentIPaidNow.
  ///
  /// In tk, this message translates to:
  /// **'Häzir töledim'**
  String get intentIPaidNow;

  /// No description provided for @intentExpense.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy'**
  String get intentExpense;

  /// No description provided for @intentCashAdjustment.
  ///
  /// In tk, this message translates to:
  /// **'Kassa düzediş'**
  String get intentCashAdjustment;

  /// No description provided for @intentCashDeposit.
  ///
  /// In tk, this message translates to:
  /// **'Kassa goýum'**
  String get intentCashDeposit;

  /// No description provided for @intentNewDebtSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Täze karz döreýär'**
  String get intentNewDebtSubtitle;

  /// No description provided for @intentDebtPaymentSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Öňki karz azalýar'**
  String get intentDebtPaymentSubtitle;

  /// No description provided for @intentPaidNowSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Karz galmaz, kassa üýtgär'**
  String get intentPaidNowSubtitle;

  /// No description provided for @intentExpenseSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt ýok çykdajy'**
  String get intentExpenseSubtitle;

  /// No description provided for @intentCashAdjustmentSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Diňe kassa üýtgär'**
  String get intentCashAdjustmentSubtitle;

  /// No description provided for @kassaMoneyIncreases.
  ///
  /// In tk, this message translates to:
  /// **'Kassa puly köpelýär'**
  String get kassaMoneyIncreases;

  /// No description provided for @kassaMoneyDecreases.
  ///
  /// In tk, this message translates to:
  /// **'Kassa puly azalýar'**
  String get kassaMoneyDecreases;

  /// No description provided for @kassaMoneyUnchanged.
  ///
  /// In tk, this message translates to:
  /// **'Kassa puly üýtgemeýär'**
  String get kassaMoneyUnchanged;

  /// No description provided for @previewOwesMe.
  ///
  /// In tk, this message translates to:
  /// **'Ol maňa {amount} bermeli'**
  String previewOwesMe(String amount);

  /// No description provided for @previewIOwe.
  ///
  /// In tk, this message translates to:
  /// **'Men oňa {amount} bermeli'**
  String previewIOwe(String amount);

  /// No description provided for @previewBalanced.
  ///
  /// In tk, this message translates to:
  /// **'Hasap deň'**
  String get previewBalanced;

  /// No description provided for @actionSaved.
  ///
  /// In tk, this message translates to:
  /// **'Saklandy'**
  String get actionSaved;

  /// No description provided for @textNoteHint.
  ///
  /// In tk, this message translates to:
  /// **'Belligiňizi ýazyň…'**
  String get textNoteHint;

  /// No description provided for @noteSavedToast.
  ///
  /// In tk, this message translates to:
  /// **'Bellige alyndy'**
  String get noteSavedToast;

  /// No description provided for @noteSavedView.
  ///
  /// In tk, this message translates to:
  /// **'Görmek'**
  String get noteSavedView;

  /// No description provided for @hasaplarTabDebts.
  ///
  /// In tk, this message translates to:
  /// **'Algy-bergi'**
  String get hasaplarTabDebts;

  /// No description provided for @quickNoteCardCaption.
  ///
  /// In tk, this message translates to:
  /// **'Bellikler sahypasyna düşer'**
  String get quickNoteCardCaption;

  /// No description provided for @totalReceivable.
  ///
  /// In tk, this message translates to:
  /// **'Algy'**
  String get totalReceivable;

  /// No description provided for @totalPayable.
  ///
  /// In tk, this message translates to:
  /// **'Bergi'**
  String get totalPayable;

  /// No description provided for @total.
  ///
  /// In tk, this message translates to:
  /// **'Jemi'**
  String get total;

  /// No description provided for @expensesThisMonth.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar (bu aý)'**
  String get expensesThisMonth;

  /// No description provided for @overdue.
  ///
  /// In tk, this message translates to:
  /// **'Möhleti geçen'**
  String get overdue;

  /// No description provided for @overdueCount.
  ///
  /// In tk, this message translates to:
  /// **'{count} hasabyň möhleti geçen'**
  String overdueCount(int count);

  /// No description provided for @entries.
  ///
  /// In tk, this message translates to:
  /// **'Algy/Bergi'**
  String get entries;

  /// No description provided for @payments.
  ///
  /// In tk, this message translates to:
  /// **'Tölegler'**
  String get payments;

  /// No description provided for @expenses.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar'**
  String get expenses;

  /// No description provided for @addEntry.
  ///
  /// In tk, this message translates to:
  /// **'Algy/Bergi goş'**
  String get addEntry;

  /// No description provided for @addPayment.
  ///
  /// In tk, this message translates to:
  /// **'Töleg goş'**
  String get addPayment;

  /// No description provided for @addContact.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt goş'**
  String get addContact;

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

  /// No description provided for @edit.
  ///
  /// In tk, this message translates to:
  /// **'Üýtget'**
  String get edit;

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

  /// No description provided for @rate.
  ///
  /// In tk, this message translates to:
  /// **'Kurs'**
  String get rate;

  /// No description provided for @dueDate.
  ///
  /// In tk, this message translates to:
  /// **'Möhleti'**
  String get dueDate;

  /// No description provided for @entryDate.
  ///
  /// In tk, this message translates to:
  /// **'Sene'**
  String get entryDate;

  /// No description provided for @note.
  ///
  /// In tk, this message translates to:
  /// **'Bellik'**
  String get note;

  /// No description provided for @attachments.
  ///
  /// In tk, this message translates to:
  /// **'Goşundylar'**
  String get attachments;

  /// No description provided for @attachPhoto.
  ///
  /// In tk, this message translates to:
  /// **'Surat goş'**
  String get attachPhoto;

  /// No description provided for @attachDocument.
  ///
  /// In tk, this message translates to:
  /// **'Resminama goş'**
  String get attachDocument;

  /// No description provided for @camera.
  ///
  /// In tk, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In tk, this message translates to:
  /// **'Galereýa'**
  String get gallery;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In tk, this message translates to:
  /// **'Faýl 25 MB-dan uly bolup bilmez'**
  String get attachmentTooLarge;

  /// No description provided for @attachmentFailed.
  ///
  /// In tk, this message translates to:
  /// **'Goşundyny goşup bolmady'**
  String get attachmentFailed;

  /// No description provided for @receivable.
  ///
  /// In tk, this message translates to:
  /// **'Algy'**
  String get receivable;

  /// No description provided for @payable.
  ///
  /// In tk, this message translates to:
  /// **'Bergi'**
  String get payable;

  /// No description provided for @customer.
  ///
  /// In tk, this message translates to:
  /// **'Müşderi'**
  String get customer;

  /// No description provided for @supplier.
  ///
  /// In tk, this message translates to:
  /// **'Üpjünçi'**
  String get supplier;

  /// No description provided for @both.
  ///
  /// In tk, this message translates to:
  /// **'Ikisi hem'**
  String get both;

  /// No description provided for @cash.
  ///
  /// In tk, this message translates to:
  /// **'Nagt'**
  String get cash;

  /// No description provided for @bank.
  ///
  /// In tk, this message translates to:
  /// **'Bank'**
  String get bank;

  /// No description provided for @mixed.
  ///
  /// In tk, this message translates to:
  /// **'Garyşyk'**
  String get mixed;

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

  /// No description provided for @remainingLabel.
  ///
  /// In tk, this message translates to:
  /// **'Galan'**
  String get remainingLabel;

  /// No description provided for @statusClosed.
  ///
  /// In tk, this message translates to:
  /// **'Ýapyk'**
  String get statusClosed;

  /// No description provided for @statusOverpaid.
  ///
  /// In tk, this message translates to:
  /// **'Artyk tölenilen'**
  String get statusOverpaid;

  /// No description provided for @creditBalance.
  ///
  /// In tk, this message translates to:
  /// **'Artyk töleg galyndysy'**
  String get creditBalance;

  /// No description provided for @overpaymentCreated.
  ///
  /// In tk, this message translates to:
  /// **'Artyk töleg: {amount} {currency} karz galdy'**
  String overpaymentCreated(String amount, String currency);

  /// No description provided for @licenseCode.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýa kody'**
  String get licenseCode;

  /// No description provided for @voiceEntry.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen giriziş'**
  String get voiceEntry;

  /// No description provided for @recordAudio.
  ///
  /// In tk, this message translates to:
  /// **'Ses ýaz'**
  String get recordAudio;

  /// No description provided for @parseVoice.
  ///
  /// In tk, this message translates to:
  /// **'Sesi derle'**
  String get parseVoice;

  /// No description provided for @voicePreview.
  ///
  /// In tk, this message translates to:
  /// **'Netijäni gözden geçir'**
  String get voicePreview;

  /// No description provided for @voiceConfirm.
  ///
  /// In tk, this message translates to:
  /// **'Tassykla we sakla'**
  String get voiceConfirm;

  /// No description provided for @noInternet.
  ///
  /// In tk, this message translates to:
  /// **'Internet ýok. Ses giriziş elýeterli däl.'**
  String get noInternet;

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

  /// No description provided for @exportJson.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk nusga (JSON)'**
  String get exportJson;

  /// No description provided for @importJson.
  ///
  /// In tk, this message translates to:
  /// **'Ýükle (JSON)'**
  String get importJson;

  /// No description provided for @emptyContacts.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt ýok. Täze kontakt goşuň.'**
  String get emptyContacts;

  /// No description provided for @emptyEntries.
  ///
  /// In tk, this message translates to:
  /// **'Entek algy-bergi ýok. Goşmak üçin «+» basyň.'**
  String get emptyEntries;

  /// No description provided for @emptyPayments.
  ///
  /// In tk, this message translates to:
  /// **'Töleg ýok.'**
  String get emptyPayments;

  /// No description provided for @quickActions.
  ///
  /// In tk, this message translates to:
  /// **'Çalt amallar'**
  String get quickActions;

  /// No description provided for @favoriteContacts.
  ///
  /// In tk, this message translates to:
  /// **'Saýlanan kontaktlar'**
  String get favoriteContacts;

  /// No description provided for @recentTransactions.
  ///
  /// In tk, this message translates to:
  /// **'Soňky hereketler'**
  String get recentTransactions;

  /// No description provided for @contact.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt'**
  String get contact;

  /// No description provided for @selectContact.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt saýlaň'**
  String get selectContact;

  /// No description provided for @entryType.
  ///
  /// In tk, this message translates to:
  /// **'Hasap görnüşi'**
  String get entryType;

  /// No description provided for @settlementType.
  ///
  /// In tk, this message translates to:
  /// **'Hasaplaşyk'**
  String get settlementType;

  /// No description provided for @advancedOptions.
  ///
  /// In tk, this message translates to:
  /// **'Goşmaça'**
  String get advancedOptions;

  /// No description provided for @kassa.
  ///
  /// In tk, this message translates to:
  /// **'Kassa'**
  String get kassa;

  /// No description provided for @kassaBalance.
  ///
  /// In tk, this message translates to:
  /// **'Kassa galyndysy'**
  String get kassaBalance;

  /// No description provided for @cashIn.
  ///
  /// In tk, this message translates to:
  /// **'Girdi'**
  String get cashIn;

  /// No description provided for @cashOut.
  ///
  /// In tk, this message translates to:
  /// **'Çykdy'**
  String get cashOut;

  /// No description provided for @openingCashBalance.
  ///
  /// In tk, this message translates to:
  /// **'Başlangyç nagt galyndy'**
  String get openingCashBalance;

  /// No description provided for @addCashIn.
  ///
  /// In tk, this message translates to:
  /// **'Girdi'**
  String get addCashIn;

  /// No description provided for @addCashOut.
  ///
  /// In tk, this message translates to:
  /// **'Pul çykdy'**
  String get addCashOut;

  /// No description provided for @kassaEmpty.
  ///
  /// In tk, this message translates to:
  /// **'Nagt hereket ýok. Nagt tölegler we çykdajylar şu ýerde görüner.'**
  String get kassaEmpty;

  /// No description provided for @kassaShowLabel.
  ///
  /// In tk, this message translates to:
  /// **'Kassany görkez'**
  String get kassaShowLabel;

  /// No description provided for @upgradeKassa.
  ///
  /// In tk, this message translates to:
  /// **'Kassa Pro bölümi'**
  String get upgradeKassa;

  /// No description provided for @due.
  ///
  /// In tk, this message translates to:
  /// **'Möhletli'**
  String get due;

  /// No description provided for @settlementCash.
  ///
  /// In tk, this message translates to:
  /// **'Nagt söwda'**
  String get settlementCash;

  /// No description provided for @settlementHint.
  ///
  /// In tk, this message translates to:
  /// **'Nagt söwda — şu wagt ýapylýar, kassa düşýär. Möhletli — açyk karz bolup galýar.'**
  String get settlementHint;

  /// No description provided for @fieldRequired.
  ///
  /// In tk, this message translates to:
  /// **'Bu meýdan hökmany'**
  String get fieldRequired;

  /// No description provided for @amountMustBePositive.
  ///
  /// In tk, this message translates to:
  /// **'Mukdar noldan uly bolmaly'**
  String get amountMustBePositive;

  /// No description provided for @rateMustBePositive.
  ///
  /// In tk, this message translates to:
  /// **'Kurs noldan uly bolmaly'**
  String get rateMustBePositive;

  /// No description provided for @applyCreditTitle.
  ///
  /// In tk, this message translates to:
  /// **'Karz galyndysy bar'**
  String get applyCreditTitle;

  /// No description provided for @applyCreditBody.
  ///
  /// In tk, this message translates to:
  /// **'Bu kontaktyň açyk karz galyndysy bar. Täze hasaba ulanmakçymy?'**
  String get applyCreditBody;

  /// No description provided for @editEntry.
  ///
  /// In tk, this message translates to:
  /// **'Hasaby üýtget'**
  String get editEntry;

  /// No description provided for @selectDate.
  ///
  /// In tk, this message translates to:
  /// **'Sene saýlaň'**
  String get selectDate;

  /// No description provided for @received.
  ///
  /// In tk, this message translates to:
  /// **'Alynan'**
  String get received;

  /// No description provided for @sent.
  ///
  /// In tk, this message translates to:
  /// **'Berilen'**
  String get sent;

  /// No description provided for @paymentDirection.
  ///
  /// In tk, this message translates to:
  /// **'Töleg ugry'**
  String get paymentDirection;

  /// No description provided for @paymentDate.
  ///
  /// In tk, this message translates to:
  /// **'Töleg senesi'**
  String get paymentDate;

  /// No description provided for @paymentMethod.
  ///
  /// In tk, this message translates to:
  /// **'Töleg usuly'**
  String get paymentMethod;

  /// No description provided for @methodGoods.
  ///
  /// In tk, this message translates to:
  /// **'Haryt bilen'**
  String get methodGoods;

  /// No description provided for @methodForgiven.
  ///
  /// In tk, this message translates to:
  /// **'Bagyşlandy'**
  String get methodForgiven;

  /// No description provided for @settleOtherWay.
  ///
  /// In tk, this message translates to:
  /// **'Başga usul bilen ýapmak'**
  String get settleOtherWay;

  /// No description provided for @paymentKassaNoChange.
  ///
  /// In tk, this message translates to:
  /// **'Kassa üýtgemez'**
  String get paymentKassaNoChange;

  /// No description provided for @paymentKassaCashInHint.
  ///
  /// In tk, this message translates to:
  /// **'Nagt alnan töleg kassany artdyrýar'**
  String get paymentKassaCashInHint;

  /// No description provided for @paymentKassaCashOutHint.
  ///
  /// In tk, this message translates to:
  /// **'Nagt berlen töleg kassany azaldýar'**
  String get paymentKassaCashOutHint;

  /// No description provided for @paymentKassaBankHint.
  ///
  /// In tk, this message translates to:
  /// **'Bank tölegi kassany üýtgetmez'**
  String get paymentKassaBankHint;

  /// No description provided for @paymentKassaMixedHint.
  ///
  /// In tk, this message translates to:
  /// **'Garyşyk töleg häzir kassa hökmünde hasaplanýar'**
  String get paymentKassaMixedHint;

  /// No description provided for @allocationPreview.
  ///
  /// In tk, this message translates to:
  /// **'Paýlamak gözegçiligi'**
  String get allocationPreview;

  /// No description provided for @paymentReceivedTitle.
  ///
  /// In tk, this message translates to:
  /// **'Töleg alyndy'**
  String get paymentReceivedTitle;

  /// No description provided for @paymentSentTitle.
  ///
  /// In tk, this message translates to:
  /// **'Töleg berildi'**
  String get paymentSentTitle;

  /// No description provided for @allocationApplied.
  ///
  /// In tk, this message translates to:
  /// **'ULANYLDY'**
  String get allocationApplied;

  /// No description provided for @allocationCovered.
  ///
  /// In tk, this message translates to:
  /// **'Örtüldi'**
  String get allocationCovered;

  /// No description provided for @allocationEntryNumber.
  ///
  /// In tk, this message translates to:
  /// **'Hasap #{number}'**
  String allocationEntryNumber(int number);

  /// No description provided for @back.
  ///
  /// In tk, this message translates to:
  /// **'Yza'**
  String get back;

  /// No description provided for @confirmAndSave.
  ///
  /// In tk, this message translates to:
  /// **'Tassyk we sakla'**
  String get confirmAndSave;

  /// No description provided for @overpaymentTitle.
  ///
  /// In tk, this message translates to:
  /// **'Artyk töleg'**
  String get overpaymentTitle;

  /// No description provided for @overpaymentCreditMessage.
  ///
  /// In tk, this message translates to:
  /// **'{amount} artyk tölegine geçer'**
  String overpaymentCreditMessage(String amount);

  /// No description provided for @willBeClosed.
  ///
  /// In tk, this message translates to:
  /// **'Ýapyljak'**
  String get willBeClosed;

  /// No description provided for @willBePartial.
  ///
  /// In tk, this message translates to:
  /// **'Bölekleýin töleniljek'**
  String get willBePartial;

  /// No description provided for @paymentSaved.
  ///
  /// In tk, this message translates to:
  /// **'Töleg saklandy'**
  String get paymentSaved;

  /// No description provided for @editPayment.
  ///
  /// In tk, this message translates to:
  /// **'Tölegi üýtget'**
  String get editPayment;

  /// No description provided for @noOpenEntries.
  ///
  /// In tk, this message translates to:
  /// **'Açyk hasap ýok'**
  String get noOpenEntries;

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

  /// No description provided for @editContact.
  ///
  /// In tk, this message translates to:
  /// **'Kontakty üýtget'**
  String get editContact;

  /// No description provided for @phone.
  ///
  /// In tk, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @favorite.
  ///
  /// In tk, this message translates to:
  /// **'Saýlanan'**
  String get favorite;

  /// No description provided for @exportStatement.
  ///
  /// In tk, this message translates to:
  /// **'Hasabat çykar (PDF)'**
  String get exportStatement;

  /// No description provided for @contactDeleted.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt öçürildi'**
  String get contactDeleted;

  /// No description provided for @deleteContactTitle.
  ///
  /// In tk, this message translates to:
  /// **'Kontakty öçür'**
  String get deleteContactTitle;

  /// No description provided for @deleteContactQuestion.
  ///
  /// In tk, this message translates to:
  /// **'Bu kontakty öçürmekçimi?'**
  String get deleteContactQuestion;

  /// No description provided for @undo.
  ///
  /// In tk, this message translates to:
  /// **'Yza al'**
  String get undo;

  /// No description provided for @contactType.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt görnüşi'**
  String get contactType;

  /// No description provided for @enterPin.
  ///
  /// In tk, this message translates to:
  /// **'PIN giriziň'**
  String get enterPin;

  /// No description provided for @wrongPin.
  ///
  /// In tk, this message translates to:
  /// **'Nädogry PIN'**
  String get wrongPin;

  /// No description provided for @pinLocked.
  ///
  /// In tk, this message translates to:
  /// **'PIN gulplandy — 30 s garaşyň'**
  String get pinLocked;

  /// No description provided for @pinAttemptsRemaining.
  ///
  /// In tk, this message translates to:
  /// **'{count} synanyşyk galdy'**
  String pinAttemptsRemaining(int count);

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

  /// No description provided for @defaultCurrency.
  ///
  /// In tk, this message translates to:
  /// **'Deslapky walýuta'**
  String get defaultCurrency;

  /// No description provided for @defaultRate.
  ///
  /// In tk, this message translates to:
  /// **'Deslapky kurs'**
  String get defaultRate;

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

  /// No description provided for @setPinTitle.
  ///
  /// In tk, this message translates to:
  /// **'PIN belläň'**
  String get setPinTitle;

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

  /// No description provided for @expenseTracking.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy hasaby'**
  String get expenseTracking;

  /// No description provided for @expenseTrackingDesc.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylary yzarlamagy açyp/öçür'**
  String get expenseTrackingDesc;

  /// No description provided for @autoApplyCredit.
  ///
  /// In tk, this message translates to:
  /// **'Artyk tölegi awtomatik ulanmak'**
  String get autoApplyCredit;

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

  /// No description provided for @exportSection.
  ///
  /// In tk, this message translates to:
  /// **'Eksport'**
  String get exportSection;

  /// No description provided for @excelFile.
  ///
  /// In tk, this message translates to:
  /// **'Excel faýly'**
  String get excelFile;

  /// No description provided for @jsonBackupSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'JSON ätiýaçlyk nusgasy'**
  String get jsonBackupSubtitle;

  /// No description provided for @backupCreateAction.
  ///
  /// In tk, this message translates to:
  /// **'Ýaz'**
  String get backupCreateAction;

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

  /// No description provided for @confirmFileRestoreTitle.
  ///
  /// In tk, this message translates to:
  /// **'Faýldan dikeltmek?'**
  String get confirmFileRestoreTitle;

  /// No description provided for @confirmCloudRestoreTitle.
  ///
  /// In tk, this message translates to:
  /// **'Bulutdan dikeltmek?'**
  String get confirmCloudRestoreTitle;

  /// No description provided for @confirmRestoreBody.
  ///
  /// In tk, this message translates to:
  /// **'Häzirki maglumatlaryň hemmesi ätiýaçlyk nusgadaky maglumatlar bilen çalşyrylar.'**
  String get confirmRestoreBody;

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

  /// No description provided for @cloudBackupSection.
  ///
  /// In tk, this message translates to:
  /// **'Bulut ätiýaçlanmasy'**
  String get cloudBackupSection;

  /// No description provided for @cloudAccount.
  ///
  /// In tk, this message translates to:
  /// **'Bulut hasaby'**
  String get cloudAccount;

  /// No description provided for @signIn.
  ///
  /// In tk, this message translates to:
  /// **'Giriş'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In tk, this message translates to:
  /// **'Çykyş'**
  String get signOut;

  /// No description provided for @emailHint.
  ///
  /// In tk, this message translates to:
  /// **'E-poçta'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In tk, this message translates to:
  /// **'Açar söz'**
  String get passwordHint;

  /// No description provided for @signingIn.
  ///
  /// In tk, this message translates to:
  /// **'Girilýär…'**
  String get signingIn;

  /// No description provided for @signInFailed.
  ///
  /// In tk, this message translates to:
  /// **'Giriş başartmady: {error}'**
  String signInFailed(String error);

  /// No description provided for @signedInAs.
  ///
  /// In tk, this message translates to:
  /// **'Giriş edilen: {email}'**
  String signedInAs(String email);

  /// No description provided for @phoneHint.
  ///
  /// In tk, this message translates to:
  /// **'Telefon ýa-da e-poçta'**
  String get phoneHint;

  /// No description provided for @createAccountToggle.
  ///
  /// In tk, this message translates to:
  /// **'Hasabyňyz ýokmy? Dörediň'**
  String get createAccountToggle;

  /// No description provided for @haveAccountToggle.
  ///
  /// In tk, this message translates to:
  /// **'Hasabyňyz barmy? Giriň'**
  String get haveAccountToggle;

  /// No description provided for @createAccountCta.
  ///
  /// In tk, this message translates to:
  /// **'Hasap döret'**
  String get createAccountCta;

  /// No description provided for @forgotPassword.
  ///
  /// In tk, this message translates to:
  /// **'Açar sözi unutdyňyzmy?'**
  String get forgotPassword;

  /// No description provided for @signUpFailed.
  ///
  /// In tk, this message translates to:
  /// **'Hasap döretmek başartmady. Gaýtadan synanyşyň.'**
  String get signUpFailed;

  /// No description provided for @accountExists.
  ///
  /// In tk, this message translates to:
  /// **'Bu telefon ýa-da e-poçta eýýäm hasaba alnan.'**
  String get accountExists;

  /// No description provided for @invalidPhone.
  ///
  /// In tk, this message translates to:
  /// **'Telefon ýa-da e-poçta nädogry.'**
  String get invalidPhone;

  /// No description provided for @passwordTooShort.
  ///
  /// In tk, this message translates to:
  /// **'Açar söz azyndan 6 simwol bolmaly.'**
  String get passwordTooShort;

  /// No description provided for @recoveryCodeTitle.
  ///
  /// In tk, this message translates to:
  /// **'Dikeldiş kody'**
  String get recoveryCodeTitle;

  /// No description provided for @recoveryCodeBody.
  ///
  /// In tk, this message translates to:
  /// **'Açar sözüňizi unutsaňyz, hasabyňyzy diňe şu kod bilen dikeldip bilersiňiz. Ony ygtybarly ýerde saklaň — bu kod gaýtadan görkezilmez.'**
  String get recoveryCodeBody;

  /// No description provided for @copyCode.
  ///
  /// In tk, this message translates to:
  /// **'Nusgala'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In tk, this message translates to:
  /// **'Kod nusgalandy'**
  String get codeCopied;

  /// No description provided for @recoveryCodeSavedCta.
  ///
  /// In tk, this message translates to:
  /// **'Sakladym'**
  String get recoveryCodeSavedCta;

  /// No description provided for @recoverTitle.
  ///
  /// In tk, this message translates to:
  /// **'Açar sözi dikelt'**
  String get recoverTitle;

  /// No description provided for @recoveryCodeHint.
  ///
  /// In tk, this message translates to:
  /// **'Dikeldiş kody'**
  String get recoveryCodeHint;

  /// No description provided for @newPasswordHint.
  ///
  /// In tk, this message translates to:
  /// **'Täze açar söz'**
  String get newPasswordHint;

  /// No description provided for @resetPasswordCta.
  ///
  /// In tk, this message translates to:
  /// **'Açar sözi täzele'**
  String get resetPasswordCta;

  /// No description provided for @recoverFailed.
  ///
  /// In tk, this message translates to:
  /// **'Dikeltmek başartmady. Gaýtadan synanyşyň.'**
  String get recoverFailed;

  /// No description provided for @invalidRecoveryCode.
  ///
  /// In tk, this message translates to:
  /// **'Dikeldiş kody nädogry.'**
  String get invalidRecoveryCode;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Açar söz täzelendi.'**
  String get passwordResetSuccess;

  /// No description provided for @changePhoneTitle.
  ///
  /// In tk, this message translates to:
  /// **'Girişi üýtget'**
  String get changePhoneTitle;

  /// No description provided for @changePhoneNav.
  ///
  /// In tk, this message translates to:
  /// **'Girişi üýtget'**
  String get changePhoneNav;

  /// No description provided for @newPhoneHint.
  ///
  /// In tk, this message translates to:
  /// **'Täze telefon ýa-da e-poçta'**
  String get newPhoneHint;

  /// No description provided for @changePhoneCta.
  ///
  /// In tk, this message translates to:
  /// **'Üýtget'**
  String get changePhoneCta;

  /// No description provided for @changePhoneSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Giriş üýtgedildi.'**
  String get changePhoneSuccess;

  /// No description provided for @changePhoneFailed.
  ///
  /// In tk, this message translates to:
  /// **'Üýtgetmek başartmady. Gaýtadan synanyşyň.'**
  String get changePhoneFailed;

  /// No description provided for @phoneInUse.
  ///
  /// In tk, this message translates to:
  /// **'Bu telefon ýa-da e-poçta eýýäm ulanylýar.'**
  String get phoneInUse;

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

  /// No description provided for @activatingLicense.
  ///
  /// In tk, this message translates to:
  /// **'Işjeňleşdirilýär…'**
  String get activatingLicense;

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

  /// No description provided for @recycleBin.
  ///
  /// In tk, this message translates to:
  /// **'Zyňyndylar gutusy'**
  String get recycleBin;

  /// No description provided for @contacts.
  ///
  /// In tk, this message translates to:
  /// **'Kontaktlar'**
  String get contacts;

  /// No description provided for @restore.
  ///
  /// In tk, this message translates to:
  /// **'Dikelt'**
  String get restore;

  /// No description provided for @permanentDelete.
  ///
  /// In tk, this message translates to:
  /// **'Hemişelik öç'**
  String get permanentDelete;

  /// No description provided for @emptyBin.
  ///
  /// In tk, this message translates to:
  /// **'Gutyny arassala'**
  String get emptyBin;

  /// No description provided for @confirmEmptyBin.
  ///
  /// In tk, this message translates to:
  /// **'Gutyny arassalamak isleýärsiňizmi?'**
  String get confirmEmptyBin;

  /// No description provided for @confirmPermanentDelete.
  ///
  /// In tk, this message translates to:
  /// **'Hemişelik öçürmek isleýärsiňizmi?'**
  String get confirmPermanentDelete;

  /// No description provided for @binIsEmpty.
  ///
  /// In tk, this message translates to:
  /// **'Guty boş'**
  String get binIsEmpty;

  /// No description provided for @exportPdf.
  ///
  /// In tk, this message translates to:
  /// **'PDF çykar'**
  String get exportPdf;

  /// No description provided for @exportExcel.
  ///
  /// In tk, this message translates to:
  /// **'Excel çykar'**
  String get exportExcel;

  /// No description provided for @reports.
  ///
  /// In tk, this message translates to:
  /// **'Hasabatlar'**
  String get reports;

  /// No description provided for @dateRange.
  ///
  /// In tk, this message translates to:
  /// **'Sene aralygy'**
  String get dateRange;

  /// No description provided for @from.
  ///
  /// In tk, this message translates to:
  /// **'Başlangyç'**
  String get from;

  /// No description provided for @to.
  ///
  /// In tk, this message translates to:
  /// **'Ahyry'**
  String get to;

  /// No description provided for @contactStatement.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt hasabaty (PDF)'**
  String get contactStatement;

  /// No description provided for @allEntriesExcel.
  ///
  /// In tk, this message translates to:
  /// **'Ähli ýazgylary (Excel)'**
  String get allEntriesExcel;

  /// No description provided for @uploadToCloud.
  ///
  /// In tk, this message translates to:
  /// **'Buluda ýükle'**
  String get uploadToCloud;

  /// No description provided for @restoreFromCloud.
  ///
  /// In tk, this message translates to:
  /// **'Bulutdan dikelt'**
  String get restoreFromCloud;

  /// No description provided for @cloudUploadSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Ätiýaçlyk nusgasy ýüklendi'**
  String get cloudUploadSuccess;

  /// No description provided for @cloudRestoreSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Maglumatlar dikeldildi'**
  String get cloudRestoreSuccess;

  /// No description provided for @noCloudBackupFound.
  ///
  /// In tk, this message translates to:
  /// **'Bulut nusgasy ýok'**
  String get noCloudBackupFound;

  /// No description provided for @cloudOperationFailed.
  ///
  /// In tk, this message translates to:
  /// **'Ýalňyşlyk: {error}'**
  String cloudOperationFailed(String error);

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

  /// No description provided for @expensesTitle.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar'**
  String get expensesTitle;

  /// No description provided for @navExpenses.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajylar'**
  String get navExpenses;

  /// No description provided for @expense.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy'**
  String get expense;

  /// No description provided for @addExpense.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy goş'**
  String get addExpense;

  /// No description provided for @editExpense.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajyny üýtget'**
  String get editExpense;

  /// No description provided for @expenseAmount.
  ///
  /// In tk, this message translates to:
  /// **'Mukdar'**
  String get expenseAmount;

  /// No description provided for @expenseCategory.
  ///
  /// In tk, this message translates to:
  /// **'Kategoriýa'**
  String get expenseCategory;

  /// No description provided for @expenseMethod.
  ///
  /// In tk, this message translates to:
  /// **'Töleg usuly'**
  String get expenseMethod;

  /// No description provided for @expenseMethodCash.
  ///
  /// In tk, this message translates to:
  /// **'Nagt'**
  String get expenseMethodCash;

  /// No description provided for @expenseMethodBank.
  ///
  /// In tk, this message translates to:
  /// **'Bank'**
  String get expenseMethodBank;

  /// No description provided for @expenseDate.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy senesi'**
  String get expenseDate;

  /// No description provided for @expenseNote.
  ///
  /// In tk, this message translates to:
  /// **'Bellik'**
  String get expenseNote;

  /// No description provided for @totalOut.
  ///
  /// In tk, this message translates to:
  /// **'Jemi çykdajy'**
  String get totalOut;

  /// No description provided for @newCategory.
  ///
  /// In tk, this message translates to:
  /// **'Täze kategoriýa'**
  String get newCategory;

  /// No description provided for @expensesByCategory.
  ///
  /// In tk, this message translates to:
  /// **'Kategoriýa boýunça çykdajylar'**
  String get expensesByCategory;

  /// No description provided for @selectCategory.
  ///
  /// In tk, this message translates to:
  /// **'Kategoriýa saýlaň'**
  String get selectCategory;

  /// No description provided for @categoryShare.
  ///
  /// In tk, this message translates to:
  /// **'{percentage}%'**
  String categoryShare(String percentage);

  /// No description provided for @emptyExpenses.
  ///
  /// In tk, this message translates to:
  /// **'Çykdajy ýok'**
  String get emptyExpenses;

  /// No description provided for @expenseCategoryRent.
  ///
  /// In tk, this message translates to:
  /// **'Kärende'**
  String get expenseCategoryRent;

  /// No description provided for @expenseCategoryTransport.
  ///
  /// In tk, this message translates to:
  /// **'Ulag'**
  String get expenseCategoryTransport;

  /// No description provided for @expenseCategoryUtilities.
  ///
  /// In tk, this message translates to:
  /// **'Jemagat hyzmatlary'**
  String get expenseCategoryUtilities;

  /// No description provided for @expenseCategoryWages.
  ///
  /// In tk, this message translates to:
  /// **'Aýlyk'**
  String get expenseCategoryWages;

  /// No description provided for @expenseCategoryGoods.
  ///
  /// In tk, this message translates to:
  /// **'Harytlar'**
  String get expenseCategoryGoods;

  /// No description provided for @expenseCategoryFood.
  ///
  /// In tk, this message translates to:
  /// **'Iýmit'**
  String get expenseCategoryFood;

  /// No description provided for @expenseCategoryCommunication.
  ///
  /// In tk, this message translates to:
  /// **'Aragatnaşyk'**
  String get expenseCategoryCommunication;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In tk, this message translates to:
  /// **'Beýleki'**
  String get expenseCategoryOther;

  /// No description provided for @thisWeek.
  ///
  /// In tk, this message translates to:
  /// **'Bu hepde'**
  String get thisWeek;

  /// No description provided for @thisMonth.
  ///
  /// In tk, this message translates to:
  /// **'Bu aý'**
  String get thisMonth;

  /// No description provided for @customRange.
  ///
  /// In tk, this message translates to:
  /// **'Saýlanan aralyk'**
  String get customRange;

  /// No description provided for @loading.
  ///
  /// In tk, this message translates to:
  /// **'Ýüklenýär...'**
  String get loading;

  /// No description provided for @errorLoadingData.
  ///
  /// In tk, this message translates to:
  /// **'Maglumat ýüklenip bilmedi'**
  String get errorLoadingData;

  /// No description provided for @unknown.
  ///
  /// In tk, this message translates to:
  /// **'Näbelli'**
  String get unknown;

  /// No description provided for @upgradeTitle.
  ///
  /// In tk, this message translates to:
  /// **'Toý depderi Pro'**
  String get upgradeTitle;

  /// No description provided for @upgradeFreeLimitReached.
  ///
  /// In tk, this message translates to:
  /// **'Mugt çäk doldy'**
  String get upgradeFreeLimitReached;

  /// No description provided for @upgradeProFeature.
  ///
  /// In tk, this message translates to:
  /// **'Bu Pro mümkinçiligi'**
  String get upgradeProFeature;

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

  /// No description provided for @upgradeProBenefits.
  ///
  /// In tk, this message translates to:
  /// **'Pro-da çäksiz kontaktlar, hasaplar, tölegler we çykdajylar'**
  String get upgradeProBenefits;

  /// No description provided for @upgradeGetPro.
  ///
  /// In tk, this message translates to:
  /// **'Pro satyn al'**
  String get upgradeGetPro;

  /// No description provided for @smartAddTitle.
  ///
  /// In tk, this message translates to:
  /// **'Tekst bilen giriziş'**
  String get smartAddTitle;

  /// No description provided for @smartAddHint.
  ///
  /// In tk, this message translates to:
  /// **'Mysal: \'Ahmed 500 manat berdi\''**
  String get smartAddHint;

  /// No description provided for @smartAddExample.
  ///
  /// In tk, this message translates to:
  /// **'Mysal:'**
  String get smartAddExample;

  /// No description provided for @smartAddParse.
  ///
  /// In tk, this message translates to:
  /// **'Derňe'**
  String get smartAddParse;

  /// No description provided for @smartAddParsing.
  ///
  /// In tk, this message translates to:
  /// **'Işlenýär...'**
  String get smartAddParsing;

  /// No description provided for @smartAddProcessing.
  ///
  /// In tk, this message translates to:
  /// **'Tekst işlenýär'**
  String get smartAddProcessing;

  /// No description provided for @smartAddSelectContact.
  ///
  /// In tk, this message translates to:
  /// **'Saýlaň'**
  String get smartAddSelectContact;

  /// No description provided for @smartAddSave.
  ///
  /// In tk, this message translates to:
  /// **'Tassykla we sakla'**
  String get smartAddSave;

  /// No description provided for @optionPayment.
  ///
  /// In tk, this message translates to:
  /// **'Töleg'**
  String get optionPayment;

  /// No description provided for @optionNewDebt.
  ///
  /// In tk, this message translates to:
  /// **'Täze hasap'**
  String get optionNewDebt;

  /// No description provided for @paymentSettleHint.
  ///
  /// In tk, this message translates to:
  /// **'Bar bolan hasaby ýapýar'**
  String get paymentSettleHint;

  /// No description provided for @newDebtHint.
  ///
  /// In tk, this message translates to:
  /// **'Täze algy/bergi açýar'**
  String get newDebtHint;

  /// No description provided for @upgradeExcelExport.
  ///
  /// In tk, this message translates to:
  /// **'Excel çykarmak Pro bölümü'**
  String get upgradeExcelExport;

  /// No description provided for @upgradeIouSharing.
  ///
  /// In tk, this message translates to:
  /// **'Hasabat paýlaşmak Pro bölümü'**
  String get upgradeIouSharing;

  /// No description provided for @upgradeCloudBackup.
  ///
  /// In tk, this message translates to:
  /// **'Bulut ätiýaçlanmasy Pro bölümü'**
  String get upgradeCloudBackup;

  /// No description provided for @upgradeVoice.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen giriziş Pro bölümü'**
  String get upgradeVoice;

  /// No description provided for @upgradeSmartAdd.
  ///
  /// In tk, this message translates to:
  /// **'Tekst bilen giriziş Pro bölümü'**
  String get upgradeSmartAdd;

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

  /// No description provided for @chooseLanguage.
  ///
  /// In tk, this message translates to:
  /// **'Dili saýlaň'**
  String get chooseLanguage;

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

  /// No description provided for @greetingNight.
  ///
  /// In tk, this message translates to:
  /// **'Gijäňiz haýyrly'**
  String get greetingNight;

  /// No description provided for @greetingMorning.
  ///
  /// In tk, this message translates to:
  /// **'Ertiriňiz haýyrly'**
  String get greetingMorning;

  /// No description provided for @greetingDay.
  ///
  /// In tk, this message translates to:
  /// **'Gündiziňiz haýyrly'**
  String get greetingDay;

  /// No description provided for @greetingEvening.
  ///
  /// In tk, this message translates to:
  /// **'Agşamyňyz haýyrly'**
  String get greetingEvening;

  /// No description provided for @netBalance.
  ///
  /// In tk, this message translates to:
  /// **'Sap galyndy'**
  String get netBalance;

  /// No description provided for @appTagline.
  ///
  /// In tk, this message translates to:
  /// **'Maliýe hasap depderiňiz'**
  String get appTagline;

  /// No description provided for @moveToRecycleBinQuestion.
  ///
  /// In tk, this message translates to:
  /// **'Zyňyndylar gutusyna geçirilsinmi?'**
  String get moveToRecycleBinQuestion;

  /// No description provided for @movedToRecycleBin.
  ///
  /// In tk, this message translates to:
  /// **'Zyňyndylar gutusyna geçirildi'**
  String get movedToRecycleBin;

  /// No description provided for @deleteError.
  ///
  /// In tk, this message translates to:
  /// **'Öçürmekde ýalňyşlyk boldy'**
  String get deleteError;

  /// No description provided for @paymentDeleteBlocked.
  ///
  /// In tk, this message translates to:
  /// **'Bu tölegi öçürip bolmady: baglanan karz galyndysy eýýäm ulanyldy.'**
  String get paymentDeleteBlocked;

  /// No description provided for @genericError.
  ///
  /// In tk, this message translates to:
  /// **'Ýalňyşlyk: {error}'**
  String genericError(String error);

  /// No description provided for @confirmTitle.
  ///
  /// In tk, this message translates to:
  /// **'Tassyklaň'**
  String get confirmTitle;

  /// No description provided for @result.
  ///
  /// In tk, this message translates to:
  /// **'NETIJE'**
  String get result;

  /// No description provided for @typeLabel.
  ///
  /// In tk, this message translates to:
  /// **'Görnüş'**
  String get typeLabel;

  /// No description provided for @retry.
  ///
  /// In tk, this message translates to:
  /// **'Täzeden'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In tk, this message translates to:
  /// **'Gaýtadan synanyşyň'**
  String get tryAgain;

  /// No description provided for @today.
  ///
  /// In tk, this message translates to:
  /// **'Şu gün'**
  String get today;

  /// No description provided for @voiceTagline.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen örän aňsat'**
  String get voiceTagline;

  /// No description provided for @voiceLockedBody.
  ///
  /// In tk, this message translates to:
  /// **'Ses bilen hasap girizmek Pro-da elýeterli. Bir gezeklik işjeňleşdiriş.'**
  String get voiceLockedBody;

  /// No description provided for @unlockLicense.
  ///
  /// In tk, this message translates to:
  /// **'Lisenziýany açmak'**
  String get unlockLicense;

  /// No description provided for @voiceSayEntry.
  ///
  /// In tk, this message translates to:
  /// **'Hasaby aýdyň'**
  String get voiceSayEntry;

  /// No description provided for @voiceExample.
  ///
  /// In tk, this message translates to:
  /// **'«Ahmede 500 manat algy» ýaly aýdyň'**
  String get voiceExample;

  /// No description provided for @voiceTapToStop.
  ///
  /// In tk, this message translates to:
  /// **'Saklamak üçin basyň'**
  String get voiceTapToStop;

  /// No description provided for @voiceProcessing.
  ///
  /// In tk, this message translates to:
  /// **'Ses işlenýär'**
  String get voiceProcessing;

  /// No description provided for @voiceTranscriptLabel.
  ///
  /// In tk, this message translates to:
  /// **'Eşidilen söz'**
  String get voiceTranscriptLabel;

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

  /// No description provided for @autoApplyCreditDesc.
  ///
  /// In tk, this message translates to:
  /// **'Artyk töleg indiki açyk hasaba awtomatiki geçer'**
  String get autoApplyCreditDesc;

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

  /// No description provided for @trialDaysLeft.
  ///
  /// In tk, this message translates to:
  /// **'Pro synag: {count} gün galdy'**
  String trialDaysLeft(int count);

  /// No description provided for @trialEndsToday.
  ///
  /// In tk, this message translates to:
  /// **'Pro synag şu gün gutarýar'**
  String get trialEndsToday;

  /// No description provided for @licenseExpiresSoon.
  ///
  /// In tk, this message translates to:
  /// **'Pro {count} günden gutarýar — uzaltmagy unutmaň'**
  String licenseExpiresSoon(int count);

  /// No description provided for @statementTitle.
  ///
  /// In tk, this message translates to:
  /// **'Hasabat'**
  String get statementTitle;

  /// No description provided for @statementDate.
  ///
  /// In tk, this message translates to:
  /// **'Senesi: {date}'**
  String statementDate(String date);

  /// No description provided for @statementOwedToYou.
  ///
  /// In tk, this message translates to:
  /// **'Size bergi: {amount}'**
  String statementOwedToYou(String amount);

  /// No description provided for @statementYouOwe.
  ///
  /// In tk, this message translates to:
  /// **'Siziň bergiňiz: {amount}'**
  String statementYouOwe(String amount);

  /// No description provided for @statementBalanceLabel.
  ///
  /// In tk, this message translates to:
  /// **'Galan'**
  String get statementBalanceLabel;

  /// No description provided for @statementSettledLabel.
  ///
  /// In tk, this message translates to:
  /// **'Ýapylan hasaplar'**
  String get statementSettledLabel;

  /// No description provided for @shareExport.
  ///
  /// In tk, this message translates to:
  /// **'Paýlaş'**
  String get shareExport;

  /// No description provided for @shareExportDesc.
  ///
  /// In tk, this message translates to:
  /// **'Hasabaty PDF ýa-da Excel görnüşinde paýlaş'**
  String get shareExportDesc;

  /// No description provided for @documentLanguage.
  ///
  /// In tk, this message translates to:
  /// **'Resminamanyň dili'**
  String get documentLanguage;

  /// No description provided for @exportFormat.
  ///
  /// In tk, this message translates to:
  /// **'Format'**
  String get exportFormat;

  /// No description provided for @pdfStatement.
  ///
  /// In tk, this message translates to:
  /// **'PDF göçürme'**
  String get pdfStatement;

  /// No description provided for @pdfStatementDesc.
  ///
  /// In tk, this message translates to:
  /// **'Professional hasap göçürmesi'**
  String get pdfStatementDesc;

  /// No description provided for @accountStatement.
  ///
  /// In tk, this message translates to:
  /// **'Hasap göçürmesi'**
  String get accountStatement;

  /// No description provided for @statementActivity.
  ///
  /// In tk, this message translates to:
  /// **'Hereketleriň taryhy'**
  String get statementActivity;

  /// No description provided for @debit.
  ///
  /// In tk, this message translates to:
  /// **'Debet'**
  String get debit;

  /// No description provided for @credit.
  ///
  /// In tk, this message translates to:
  /// **'Kredit'**
  String get credit;

  /// No description provided for @descriptionLabel.
  ///
  /// In tk, this message translates to:
  /// **'Beýany'**
  String get descriptionLabel;

  /// No description provided for @openingBalance.
  ///
  /// In tk, this message translates to:
  /// **'Başlangyç balans'**
  String get openingBalance;

  /// No description provided for @closingBalance.
  ///
  /// In tk, this message translates to:
  /// **'Jemleýji balans'**
  String get closingBalance;

  /// No description provided for @paymentsReceived.
  ///
  /// In tk, this message translates to:
  /// **'Alnan tölegler'**
  String get paymentsReceived;

  /// No description provided for @paymentsSent.
  ///
  /// In tk, this message translates to:
  /// **'Berlen tölegler'**
  String get paymentsSent;

  /// No description provided for @pageOf.
  ///
  /// In tk, this message translates to:
  /// **'Sahypa {current}/{total}'**
  String pageOf(String current, String total);

  /// No description provided for @statusLabel.
  ///
  /// In tk, this message translates to:
  /// **'Ýagdaý'**
  String get statusLabel;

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

  /// No description provided for @fieldLabelFullName.
  ///
  /// In tk, this message translates to:
  /// **'ADY WE FAMILIÝASY'**
  String get fieldLabelFullName;

  /// No description provided for @favoriteSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Iň üstünde görkez'**
  String get favoriteSubtitle;

  /// No description provided for @notePlaceholder.
  ///
  /// In tk, this message translates to:
  /// **'Goşmaça bellik...'**
  String get notePlaceholder;

  /// No description provided for @sectionDetails.
  ///
  /// In tk, this message translates to:
  /// **'Maglumat'**
  String get sectionDetails;

  /// No description provided for @receivableSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Ol maňa bermeli'**
  String get receivableSubtitle;

  /// No description provided for @payableSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Men oňa bermeli'**
  String get payableSubtitle;

  /// No description provided for @directionReceivedLabel.
  ///
  /// In tk, this message translates to:
  /// **'Aldym'**
  String get directionReceivedLabel;

  /// No description provided for @directionReceivedSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Pul geldi'**
  String get directionReceivedSubtitle;

  /// No description provided for @directionSentLabel.
  ///
  /// In tk, this message translates to:
  /// **'Berdim'**
  String get directionSentLabel;

  /// No description provided for @directionSentSubtitle.
  ///
  /// In tk, this message translates to:
  /// **'Pul gitdi'**
  String get directionSentSubtitle;

  /// No description provided for @writeDebtAction.
  ///
  /// In tk, this message translates to:
  /// **'Karz ýaz'**
  String get writeDebtAction;

  /// No description provided for @quickPeopleSection.
  ///
  /// In tk, this message translates to:
  /// **'Adamlar'**
  String get quickPeopleSection;

  /// No description provided for @contactOwesYouChip.
  ///
  /// In tk, this message translates to:
  /// **'{name} size bermeli: {amount}'**
  String contactOwesYouChip(String name, String amount);

  /// No description provided for @youOweContactChip.
  ///
  /// In tk, this message translates to:
  /// **'Siz {name} bermeli: {amount}'**
  String youOweContactChip(String name, String amount);

  /// No description provided for @noOpenDebtChip.
  ///
  /// In tk, this message translates to:
  /// **'Açyk karz ýok — artyk töleg hökmünde ýazylar'**
  String get noOpenDebtChip;

  /// No description provided for @paymentAmountLabel.
  ///
  /// In tk, this message translates to:
  /// **'Töleg mukdary'**
  String get paymentAmountLabel;

  /// No description provided for @whoLabel.
  ///
  /// In tk, this message translates to:
  /// **'Kim'**
  String get whoLabel;

  /// No description provided for @nextAllocate.
  ///
  /// In tk, this message translates to:
  /// **'Indiki: Ýerleşdirmek'**
  String get nextAllocate;

  /// No description provided for @discardTitle.
  ///
  /// In tk, this message translates to:
  /// **'Çykmak?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In tk, this message translates to:
  /// **'Girizen maglumatlaryňyz ýitiriler.'**
  String get discardBody;

  /// No description provided for @discardConfirm.
  ///
  /// In tk, this message translates to:
  /// **'Çyk'**
  String get discardConfirm;

  /// No description provided for @discardCancel.
  ///
  /// In tk, this message translates to:
  /// **'Gal'**
  String get discardCancel;

  /// No description provided for @paymentLockedError.
  ///
  /// In tk, this message translates to:
  /// **'Bu tölegi üýtgedip bolmaýar: karz galyndysy ulanylan.'**
  String get paymentLockedError;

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

  /// No description provided for @welcomeTitle.
  ///
  /// In tk, this message translates to:
  /// **'Hoş geldiňiz!'**
  String get welcomeTitle;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In tk, this message translates to:
  /// **'Adyňyz (islege bagly)'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeNameHint.
  ///
  /// In tk, this message translates to:
  /// **'Adyňyzy ýazyň'**
  String get welcomeNameHint;

  /// No description provided for @welcomeGuideLine.
  ///
  /// In tk, this message translates to:
  /// **'Doly gollanma Sazlamalarda elýeterli.'**
  String get welcomeGuideLine;

  /// No description provided for @welcomeOpenGuide.
  ///
  /// In tk, this message translates to:
  /// **'Gollanmany aç'**
  String get welcomeOpenGuide;

  /// No description provided for @welcomeSkip.
  ///
  /// In tk, this message translates to:
  /// **'Geç'**
  String get welcomeSkip;

  /// No description provided for @inboxTitle.
  ///
  /// In tk, this message translates to:
  /// **'Gelen gutujyk'**
  String get inboxTitle;

  /// No description provided for @inboxEmpty.
  ///
  /// In tk, this message translates to:
  /// **'Hiç zat ýok. Ses ýazyň ýa-da surat düşüriň.'**
  String get inboxEmpty;

  /// No description provided for @inboxPendingCount.
  ///
  /// In tk, this message translates to:
  /// **'{count} ýazgy garaşýar'**
  String inboxPendingCount(int count);

  /// No description provided for @inboxShowDone.
  ///
  /// In tk, this message translates to:
  /// **'Tamamlananlary görkez'**
  String get inboxShowDone;

  /// No description provided for @inboxHideDone.
  ///
  /// In tk, this message translates to:
  /// **'Tamamlananlary gizle'**
  String get inboxHideDone;

  /// No description provided for @inboxCreateEntry.
  ///
  /// In tk, this message translates to:
  /// **'Ýazgy döret'**
  String get inboxCreateEntry;

  /// No description provided for @inboxDeleteCapture.
  ///
  /// In tk, this message translates to:
  /// **'Pozuşy tassykla'**
  String get inboxDeleteCapture;

  /// No description provided for @inboxDeleteCaptureBody.
  ///
  /// In tk, this message translates to:
  /// **'Bu ýazgy we faýl hemişelik öçüriler.'**
  String get inboxDeleteCaptureBody;

  /// No description provided for @captureVoice.
  ///
  /// In tk, this message translates to:
  /// **'Ses ýaz'**
  String get captureVoice;

  /// No description provided for @capturePhoto.
  ///
  /// In tk, this message translates to:
  /// **'Surat düşür'**
  String get capturePhoto;

  /// No description provided for @captureGallery.
  ///
  /// In tk, this message translates to:
  /// **'Galerýadan saýla'**
  String get captureGallery;

  /// No description provided for @captureSaveNote.
  ///
  /// In tk, this message translates to:
  /// **'Belligi sakla'**
  String get captureSaveNote;

  /// No description provided for @captureOptionalNote.
  ///
  /// In tk, this message translates to:
  /// **'Bellik (islege bagly)'**
  String get captureOptionalNote;

  /// No description provided for @captureDiscard.
  ///
  /// In tk, this message translates to:
  /// **'Pozuşy tassykla'**
  String get captureDiscard;

  /// No description provided for @captureDiscardBody.
  ///
  /// In tk, this message translates to:
  /// **'Bu ýazgy pozular.'**
  String get captureDiscardBody;

  /// No description provided for @captureRecording.
  ///
  /// In tk, this message translates to:
  /// **'Ýazgy barýar…'**
  String get captureRecording;

  /// No description provided for @captureTimeCap.
  ///
  /// In tk, this message translates to:
  /// **'Iň köp 90 sek'**
  String get captureTimeCap;

  /// No description provided for @capturePhotoRetake.
  ///
  /// In tk, this message translates to:
  /// **'Täzeden düşür'**
  String get capturePhotoRetake;

  /// No description provided for @capturePhotoPreview.
  ///
  /// In tk, this message translates to:
  /// **'Surat'**
  String get capturePhotoPreview;

  /// No description provided for @captureNotOnDevice.
  ///
  /// In tk, this message translates to:
  /// **'Bu enjamda ýok'**
  String get captureNotOnDevice;

  /// No description provided for @inboxDashboardNudge.
  ///
  /// In tk, this message translates to:
  /// **'{count} ses/surat garaşýar'**
  String inboxDashboardNudge(int count);

  /// No description provided for @autoInsertButton.
  ///
  /// In tk, this message translates to:
  /// **'Awtomatik giriziş'**
  String get autoInsertButton;

  /// No description provided for @autoInsertParseAll.
  ///
  /// In tk, this message translates to:
  /// **'Hemmesini derle'**
  String get autoInsertParseAll;

  /// No description provided for @autoInsertConfirmTitle.
  ///
  /// In tk, this message translates to:
  /// **'Dörediljek ýazgy'**
  String get autoInsertConfirmTitle;

  /// No description provided for @autoInsertConfirmSave.
  ///
  /// In tk, this message translates to:
  /// **'Tassykla we sakla'**
  String get autoInsertConfirmSave;

  /// No description provided for @autoInsertConfirmCancel.
  ///
  /// In tk, this message translates to:
  /// **'Düzet'**
  String get autoInsertConfirmCancel;

  /// No description provided for @autoInsertNoNetwork.
  ///
  /// In tk, this message translates to:
  /// **'Internet ýok. El bilen giriziň.'**
  String get autoInsertNoNetwork;

  /// No description provided for @autoInsertNotConfigured.
  ///
  /// In tk, this message translates to:
  /// **'Serwer sazlanmadyk.'**
  String get autoInsertNotConfigured;

  /// No description provided for @autoInsertError.
  ///
  /// In tk, this message translates to:
  /// **'Ses düşünip bolmady: {reason}'**
  String autoInsertError(String reason);

  /// No description provided for @autoInsertContactUnresolved.
  ///
  /// In tk, this message translates to:
  /// **'Kontakty saýlaň'**
  String get autoInsertContactUnresolved;

  /// No description provided for @autoInsertBatchDone.
  ///
  /// In tk, this message translates to:
  /// **'Hemmesi işlendi'**
  String get autoInsertBatchDone;

  /// No description provided for @proFeatureAutoInsert.
  ///
  /// In tk, this message translates to:
  /// **'Ses ýazgylaryny awtomatik girizmek (Pro)'**
  String get proFeatureAutoInsert;

  /// No description provided for @yesterday.
  ///
  /// In tk, this message translates to:
  /// **'Düýn'**
  String get yesterday;

  /// No description provided for @history.
  ///
  /// In tk, this message translates to:
  /// **'Taryh'**
  String get history;

  /// No description provided for @contactNotFound.
  ///
  /// In tk, this message translates to:
  /// **'Kontakt tapylmady'**
  String get contactNotFound;

  /// No description provided for @deleteAccount.
  ///
  /// In tk, this message translates to:
  /// **'Hasaby öçür'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In tk, this message translates to:
  /// **'Hasaby öçürmeli?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In tk, this message translates to:
  /// **'Hasabyňyz we ähli bulut ätiýaçlyk nusgalary hemişelik öçüriler. Bu yza gaýtaryp bolmaýar.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountError.
  ///
  /// In tk, this message translates to:
  /// **'Hasaby öçürip bolmady'**
  String get deleteAccountError;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In tk, this message translates to:
  /// **'Hasap öçürildi'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteLocalDataTitle.
  ///
  /// In tk, this message translates to:
  /// **'Bu telefondaky maglumatlar hem öçürilsinmi?'**
  String get deleteLocalDataTitle;

  /// No description provided for @deleteLocalDataBody.
  ///
  /// In tk, this message translates to:
  /// **'Hasabyňyz öçürildi. Şu telefonda saklanýan hasaplaşyk maglumatlaryny hem öçürmek isleýärsiňizmi? Bu yza gaýtaryp bolmaýar.'**
  String get deleteLocalDataBody;

  /// No description provided for @deleteLocalDataConfirm.
  ///
  /// In tk, this message translates to:
  /// **'Telefondan öçür'**
  String get deleteLocalDataConfirm;

  /// No description provided for @keepLocalData.
  ///
  /// In tk, this message translates to:
  /// **'Galdyr'**
  String get keepLocalData;

  /// No description provided for @localDataDeleted.
  ///
  /// In tk, this message translates to:
  /// **'Telefondaky maglumatlar öçürildi'**
  String get localDataDeleted;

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
