// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Toý depderi';

  @override
  String get dashboardTitle => 'Главная';

  @override
  String get navDashboard => 'Главная';

  @override
  String get navTransactions => 'Операции';

  @override
  String get navContacts => 'Контакты';

  @override
  String get navSettings => 'Настройки';

  @override
  String get navHasaplar => 'Книга';

  @override
  String get navNotes => 'Заметки';

  @override
  String get addSheetTitle => 'Что добавить?';

  @override
  String get addSheetOpen => 'Добавить';

  @override
  String get addSheetGroupPeople => 'Долги';

  @override
  String get addSheetGroupCash => 'Касса';

  @override
  String get addSheetTolegSubtitle => 'Деньги по долгу — получил или отдал';

  @override
  String get addSheetExpenseSubtitle => 'Аренда, топливо…';

  @override
  String get addCashInSubtitle => 'Продажа, взнос';

  @override
  String get addCashOutSubtitle => 'Только изъятие из кассы';

  @override
  String get addSheetKassaTolegSubtitle => 'Наличный платёж';

  @override
  String get kassaAdd => 'Добавить';

  @override
  String get kassaKindPaymentIn => 'Платёж получен';

  @override
  String get kassaKindPaymentOut => 'Платёж выдан';

  @override
  String get kassaKindSale => 'Наличная сделка';

  @override
  String get kassaRowCashBuy => 'Покупка за наличные';

  @override
  String get dueCashLentLabel => 'Деньги выданы в долг';

  @override
  String get dueCashBorrowedLabel => 'Деньги взяты в долг';

  @override
  String get adjustmentInLabel => 'Положил деньги';

  @override
  String get adjustmentOutLabel => 'Взял деньги';

  @override
  String get kassaCountAction => 'Пересчитал кассу';

  @override
  String get kassaCountPrompt => 'Сколько денег в кассе?';

  @override
  String get kassaCountNote => 'Корректировка по пересчёту';

  @override
  String get kassaSetupPrompt => 'Сколько сейчас денег в кассе?';

  @override
  String get kassaSetupStart => 'Начать';

  @override
  String get kassaLockedBackfill =>
      'Наличные операции уже записываются — при переходе на Pro история кассы будет готова.';

  @override
  String get settlementLater => 'Заплатит позже';

  @override
  String get settlementNow => 'Оплатил сразу';

  @override
  String get settlementQuestion => 'Оплата?';

  @override
  String get quickNoteSection => 'Быстрая заметка — оформите позже';

  @override
  String get voiceNoteTile => 'Голосовая заметка';

  @override
  String get textNoteTile => 'Текстовая заметка';

  @override
  String get actionMoneyIn => 'Получил деньги';

  @override
  String get actionMoneyOut => 'Отдал деньги';

  @override
  String get actionGoodsOut => 'Отдал товар';

  @override
  String get actionGoodsIn => 'Получил товар';

  @override
  String get actionContactPresent => 'С контактом';

  @override
  String get actionContactPresentSubtitle =>
      'Продажи и покупки в долг или за наличные, оплата долгов';

  @override
  String get actionContactAbsent => 'Без контакта';

  @override
  String get actionContactAbsentSubtitle =>
      'Товары за наличные, расходы и операции с кассой';

  @override
  String get actionWhoTitle => 'С кем?';

  @override
  String get actionNoPerson => 'Без человека';

  @override
  String get actionIntentTitle => 'Что произошло?';

  @override
  String get operationCreditSale => 'Продал товар в долг';

  @override
  String get operationCashSale => 'Продал за наличные';

  @override
  String get operationCashGoodsSale => 'Продал товар за наличные';

  @override
  String get operationCreditPurchase => 'Купил товар в долг';

  @override
  String get operationCashPurchase => 'Купил за наличные';

  @override
  String get operationCashGoodsPurchase => 'Купил товар за наличные';

  @override
  String get operationReceivablePayment => 'Получил оплату по долгу';

  @override
  String get operationPayablePayment => 'Оплатил свой долг';

  @override
  String get operationLoanGiven => 'Дал деньги в долг';

  @override
  String get operationLoanReceived => 'Взял деньги в долг';

  @override
  String get repaymentActions => 'Уменьшить долг';

  @override
  String get operationCashDeposit => 'Внёс деньги в кассу';

  @override
  String get operationCashWithdrawal => 'Взял деньги из кассы';

  @override
  String get intentNewDebt => 'Долг увеличится';

  @override
  String get intentDebtPayment => 'Долг уменьшится';

  @override
  String get intentPaidNow => 'Долг не изменится';

  @override
  String get intentIPaidNow => 'Я оплатил сразу';

  @override
  String get intentExpense => 'Расход';

  @override
  String get intentCashAdjustment => 'Корректировка кассы';

  @override
  String get intentCashDeposit => 'Взнос в кассу';

  @override
  String get intentNewDebtSubtitle => 'Появится новый долг';

  @override
  String get intentDebtPaymentSubtitle => 'Старый долг уменьшится';

  @override
  String get intentPaidNowSubtitle => 'Долга не будет, касса изменится';

  @override
  String get intentExpenseSubtitle => 'Расход без контакта';

  @override
  String get intentCashAdjustmentSubtitle => 'Изменится только касса';

  @override
  String get kassaMoneyIncreases => 'Денег в кассе станет больше';

  @override
  String get kassaMoneyDecreases => 'Денег в кассе станет меньше';

  @override
  String get kassaMoneyUnchanged => 'Деньги в кассе не изменятся';

  @override
  String previewOwesMe(String amount) {
    return 'Мне должны $amount';
  }

  @override
  String previewIOwe(String amount) {
    return 'Я должен $amount';
  }

  @override
  String get previewBalanced => 'Баланс ноль';

  @override
  String get actionSaved => 'Сохранено';

  @override
  String get textNoteHint => 'Введите заметку…';

  @override
  String get noteSavedToast => 'Заметка сохранена';

  @override
  String get noteSavedView => 'Открыть';

  @override
  String get hasaplarTabDebts => 'Долги';

  @override
  String get quickNoteCardCaption => 'Попадёт на страницу заметок';

  @override
  String get totalReceivable => 'К получению';

  @override
  String get totalPayable => 'К оплате';

  @override
  String get total => 'Итого';

  @override
  String get expensesThisMonth => 'Расходы (этот месяц)';

  @override
  String get overdue => 'Просрочено';

  @override
  String overdueCount(int count) {
    return '$count просроченных';
  }

  @override
  String get entries => 'Записи';

  @override
  String get payments => 'Платежи';

  @override
  String get expenses => 'Расходы';

  @override
  String get addEntry => 'Добавить запись';

  @override
  String get addPayment => 'Добавить платёж';

  @override
  String get addContact => 'Добавить контакт';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Редактировать';

  @override
  String get amount => 'Сумма';

  @override
  String get currency => 'Валюта';

  @override
  String get rate => 'Курс';

  @override
  String get dueDate => 'Срок';

  @override
  String get entryDate => 'Дата';

  @override
  String get note => 'Примечание';

  @override
  String get attachments => 'Вложения';

  @override
  String get attachPhoto => 'Добавить фото';

  @override
  String get attachDocument => 'Добавить документ';

  @override
  String get camera => 'Камера';

  @override
  String get gallery => 'Галерея';

  @override
  String get attachmentTooLarge => 'Размер файла не должен превышать 25 МБ';

  @override
  String get attachmentFailed => 'Не удалось добавить вложение';

  @override
  String get receivable => 'Мне должны';

  @override
  String get payable => 'Я должен';

  @override
  String get customer => 'Клиент';

  @override
  String get supplier => 'Поставщик';

  @override
  String get both => 'Оба';

  @override
  String get cash => 'Наличные';

  @override
  String get bank => 'Банк';

  @override
  String get mixed => 'Смешанный';

  @override
  String get statusOpen => 'Открыто';

  @override
  String get statusPartial => 'Частично';

  @override
  String get remainingLabel => 'Остаток';

  @override
  String get statusClosed => 'Закрыто';

  @override
  String get statusOverpaid => 'Переплачено';

  @override
  String get creditBalance => 'Остаток кредита';

  @override
  String overpaymentCreated(String amount, String currency) {
    return 'Переплата: остаток $amount $currency';
  }

  @override
  String get licenseCode => 'Код лицензии';

  @override
  String get voiceEntry => 'Голосовой ввод';

  @override
  String get recordAudio => 'Запись звука';

  @override
  String get parseVoice => 'Распознать';

  @override
  String get voicePreview => 'Просмотр результата';

  @override
  String get voiceConfirm => 'Подтвердить и сохранить';

  @override
  String get noInternet => 'Нет интернета. Голосовой ввод недоступен.';

  @override
  String get pinSetup => 'Задайте PIN-код';

  @override
  String get pinEnter => 'Введите PIN-код';

  @override
  String get pinIncorrect => 'Неверный PIN-код';

  @override
  String get cloudBackup => 'Облачное резервное копирование';

  @override
  String get exportJson => 'Резервная копия (JSON)';

  @override
  String get importJson => 'Восстановить (JSON)';

  @override
  String get emptyContacts => 'Нет контактов. Добавьте новый.';

  @override
  String get emptyEntries => 'Пока нет долгов. Нажмите «+», чтобы добавить.';

  @override
  String get emptyPayments => 'Нет платежей.';

  @override
  String get quickActions => 'Быстрые операции';

  @override
  String get favoriteContacts => 'Избранные контакты';

  @override
  String get recentTransactions => 'Последние операции';

  @override
  String get contact => 'Контакт';

  @override
  String get selectContact => 'Выберите контакт';

  @override
  String get entryType => 'Тип записи';

  @override
  String get settlementType => 'Способ расчёта';

  @override
  String get advancedOptions => 'Дополнительно';

  @override
  String get kassa => 'Касса';

  @override
  String get kassaBalance => 'Остаток в кассе';

  @override
  String get cashIn => 'Приход';

  @override
  String get cashOut => 'Расход';

  @override
  String get openingCashBalance => 'Начальный остаток';

  @override
  String get addCashIn => 'Приход';

  @override
  String get addCashOut => 'Изъять наличные';

  @override
  String get kassaEmpty =>
      'Нет движения наличных. Наличные платежи и расходы появятся здесь.';

  @override
  String get kassaShowLabel => 'Показывать кассу';

  @override
  String get upgradeKassa => 'Касса — функция Pro';

  @override
  String get due => 'По сроку';

  @override
  String get settlementCash => 'Наличная сделка';

  @override
  String get settlementHint =>
      'Наличная сделка — закрывается сразу, идёт в кассу. По сроку — остаётся открытым долгом.';

  @override
  String get fieldRequired => 'Обязательное поле';

  @override
  String get amountMustBePositive => 'Сумма должна быть больше нуля';

  @override
  String get rateMustBePositive => 'Курс должен быть больше нуля';

  @override
  String get applyCreditTitle => 'Есть остаток кредита';

  @override
  String get applyCreditBody =>
      'У этого контакта есть открытый остаток кредита. Применить к новой записи?';

  @override
  String get editEntry => 'Редактировать запись';

  @override
  String get selectDate => 'Выберите дату';

  @override
  String get received => 'Получено';

  @override
  String get sent => 'Отправлено';

  @override
  String get paymentDirection => 'Направление платежа';

  @override
  String get paymentDate => 'Дата платежа';

  @override
  String get paymentMethod => 'Способ платежа';

  @override
  String get methodGoods => 'Товаром';

  @override
  String get methodForgiven => 'Прощено';

  @override
  String get settleOtherWay => 'Закрыть долг другим способом';

  @override
  String get paymentKassaNoChange => 'Касса не изменится';

  @override
  String get paymentKassaCashInHint =>
      'Полученный наличный платёж увеличит кассу';

  @override
  String get paymentKassaCashOutHint =>
      'Выданный наличный платёж уменьшит кассу';

  @override
  String get paymentKassaBankHint => 'Банковский платёж не изменит кассу';

  @override
  String get paymentKassaMixedHint =>
      'Смешанный платёж сейчас считается кассовым';

  @override
  String get allocationPreview => 'Предварительный просмотр распределения';

  @override
  String get paymentReceivedTitle => 'Платёж получен';

  @override
  String get paymentSentTitle => 'Платёж отправлен';

  @override
  String get allocationApplied => 'РАСПРЕДЕЛЕНО';

  @override
  String get allocationCovered => 'Погашено';

  @override
  String allocationEntryNumber(int number) {
    return 'Запись №$number';
  }

  @override
  String get back => 'Назад';

  @override
  String get confirmAndSave => 'Подтвердить и сохранить';

  @override
  String get overpaymentTitle => 'Переплата';

  @override
  String overpaymentCreditMessage(String amount) {
    return '$amount будет сохранено как переплата';
  }

  @override
  String get willBeClosed => 'Будет закрыто';

  @override
  String get willBePartial => 'Будет частично погашено';

  @override
  String get paymentSaved => 'Платёж сохранён';

  @override
  String get editPayment => 'Редактировать платёж';

  @override
  String get noOpenEntries => 'Нет открытых записей';

  @override
  String get search => 'Поиск';

  @override
  String get all => 'Все';

  @override
  String get editContact => 'Редактировать контакт';

  @override
  String get phone => 'Телефон';

  @override
  String get favorite => 'Избранное';

  @override
  String get exportStatement => 'Экспорт выписки (PDF)';

  @override
  String get contactDeleted => 'Контакт удалён';

  @override
  String get deleteContactTitle => 'Удалить контакт';

  @override
  String get deleteContactQuestion => 'Удалить этот контакт?';

  @override
  String get undo => 'Отменить';

  @override
  String get contactType => 'Тип контакта';

  @override
  String get enterPin => 'Введите PIN';

  @override
  String get wrongPin => 'Неверный PIN';

  @override
  String get pinLocked => 'PIN заблокирован — подождите 30 с';

  @override
  String pinAttemptsRemaining(int count) {
    return 'Осталось попыток: $count';
  }

  @override
  String get settings => 'Настройки';

  @override
  String get displayCurrency => 'Отображаемая валюта';

  @override
  String get defaultCurrency => 'Валюта по умолчанию';

  @override
  String get defaultRate => 'Курс по умолчанию';

  @override
  String get language => 'Язык';

  @override
  String get turkmen => 'Туркменский';

  @override
  String get russian => 'Русский';

  @override
  String get pinSection => 'PIN';

  @override
  String get enablePin => 'Включить PIN';

  @override
  String get changePin => 'Изменить PIN';

  @override
  String get setPinTitle => 'Установите PIN';

  @override
  String get confirmPinTitle => 'Подтвердите PIN';

  @override
  String get pinMismatch => 'PIN не совпадают, попробуйте снова';

  @override
  String get pinSet => 'PIN установлен';

  @override
  String get expenseTracking => 'Учёт расходов';

  @override
  String get expenseTrackingDesc => 'Включить/выключить отслеживание расходов';

  @override
  String get autoApplyCredit => 'Автоматически применять кредитный баланс';

  @override
  String get licenseSection => 'Лицензия';

  @override
  String licenseExpires(String date) {
    return 'Действует до: $date';
  }

  @override
  String get licenseNoExpiry => 'Бессрочно';

  @override
  String get manualEntryEnabled => 'Ручной ввод: включён';

  @override
  String get voiceEntryEnabled => 'Голосовой ввод: включён';

  @override
  String get backupSection => 'Резервное копирование';

  @override
  String get backupNow => 'Создать резервную копию';

  @override
  String get exportSection => 'Экспорт';

  @override
  String get excelFile => 'Файл Excel';

  @override
  String get jsonBackupSubtitle => 'Резервная копия JSON';

  @override
  String get backupCreateAction => 'Создать';

  @override
  String get startFreeTrial => 'Начать бесплатный период';

  @override
  String get startFreeTrialDesc => 'Активировать 30-дневный Pro-период';

  @override
  String get trialActivatedMessage => 'Пробный период активирован';

  @override
  String get trialActivationFailed =>
      'Не удалось активировать пробный период. Повторите позже.';

  @override
  String get restoreFromFile => 'Восстановить из файла';

  @override
  String get confirmFileRestoreTitle => 'Восстановить из файла?';

  @override
  String get confirmCloudRestoreTitle => 'Восстановить из облака?';

  @override
  String get confirmRestoreBody =>
      'Все текущие данные будут заменены данными из резервной копии.';

  @override
  String get restoreReplacesCurrentData => 'Текущие данные будут заменены';

  @override
  String get fileRestoreSuccess => 'Резервная копия восстановлена';

  @override
  String get restorePreviewTitle => 'Просмотр резервной копии';

  @override
  String get restoreBackupDate => 'Дата копии';

  @override
  String get restoreAppVersion => 'Версия приложения';

  @override
  String get restoreSchemaVersion => 'Версия схемы';

  @override
  String get restoreBackupTooNew =>
      'Эта копия от более новой версии — открыть нельзя.';

  @override
  String get restoreBackupInvalid =>
      'Файл резервной копии повреждён или неверен.';

  @override
  String get cloudBackupSection => 'Облачное резервное копирование';

  @override
  String get cloudAccount => 'Облачный аккаунт';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String get emailHint => 'Эл. почта';

  @override
  String get passwordHint => 'Пароль';

  @override
  String get signingIn => 'Вход…';

  @override
  String signInFailed(String error) {
    return 'Ошибка входа: $error';
  }

  @override
  String signedInAs(String email) {
    return 'Вы вошли как: $email';
  }

  @override
  String get phoneHint => 'Телефон или эл. почта';

  @override
  String get createAccountToggle => 'Нет аккаунта? Создайте';

  @override
  String get haveAccountToggle => 'Уже есть аккаунт? Войдите';

  @override
  String get createAccountCta => 'Создать аккаунт';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get signUpFailed => 'Не удалось создать аккаунт. Попробуйте снова.';

  @override
  String get accountExists =>
      'Этот телефон или эл. почта уже зарегистрированы.';

  @override
  String get invalidPhone => 'Неверный телефон или эл. почта.';

  @override
  String get passwordTooShort => 'Пароль должен быть не короче 6 символов.';

  @override
  String get recoveryCodeTitle => 'Код восстановления';

  @override
  String get recoveryCodeBody =>
      'Если вы забудете пароль, восстановить аккаунт можно только этим кодом. Сохраните его в надёжном месте — код больше не будет показан.';

  @override
  String get copyCode => 'Копировать';

  @override
  String get codeCopied => 'Код скопирован';

  @override
  String get recoveryCodeSavedCta => 'Я сохранил';

  @override
  String get recoverTitle => 'Восстановить пароль';

  @override
  String get recoveryCodeHint => 'Код восстановления';

  @override
  String get newPasswordHint => 'Новый пароль';

  @override
  String get resetPasswordCta => 'Сменить пароль';

  @override
  String get recoverFailed => 'Не удалось восстановить. Попробуйте снова.';

  @override
  String get invalidRecoveryCode => 'Неверный код восстановления.';

  @override
  String get passwordResetSuccess => 'Пароль изменён.';

  @override
  String get changePhoneTitle => 'Изменить вход';

  @override
  String get changePhoneNav => 'Изменить вход';

  @override
  String get newPhoneHint => 'Новый телефон или эл. почта';

  @override
  String get changePhoneCta => 'Изменить';

  @override
  String get changePhoneSuccess => 'Вход изменён.';

  @override
  String get changePhoneFailed => 'Не удалось изменить. Попробуйте снова.';

  @override
  String get phoneInUse => 'Этот телефон или эл. почта уже используются.';

  @override
  String get licenseActivation => 'Активация лицензии';

  @override
  String get activationCode => 'Код активации';

  @override
  String get activate => 'Активировать';

  @override
  String get licenseActive => 'Лицензия активна';

  @override
  String get invalidActivationCode => 'Неверный код';

  @override
  String get licenseActivated => 'Лицензия активирована';

  @override
  String get activatingLicense => 'Активация…';

  @override
  String licensePhoneBound(String phone) {
    return 'Лицензия привязана к номеру $phone. Сохраните этот номер, чтобы восстановить доступ после переустановки.';
  }

  @override
  String get licenseContinue => 'Продолжить';

  @override
  String get featuresUnlocked => 'Доступные функции';

  @override
  String get recycleBin => 'Корзина';

  @override
  String get contacts => 'Контакты';

  @override
  String get restore => 'Восстановить';

  @override
  String get permanentDelete => 'Удалить навсегда';

  @override
  String get emptyBin => 'Очистить корзину';

  @override
  String get confirmEmptyBin => 'Очистить корзину?';

  @override
  String get confirmPermanentDelete => 'Удалить навсегда?';

  @override
  String get binIsEmpty => 'Корзина пуста';

  @override
  String get exportPdf => 'Экспорт PDF';

  @override
  String get exportExcel => 'Экспорт Excel';

  @override
  String get reports => 'Отчёты';

  @override
  String get dateRange => 'Диапазон дат';

  @override
  String get from => 'С';

  @override
  String get to => 'По';

  @override
  String get contactStatement => 'Выписка по контакту (PDF)';

  @override
  String get allEntriesExcel => 'Все записи (Excel)';

  @override
  String get uploadToCloud => 'Загрузить в облако';

  @override
  String get restoreFromCloud => 'Восстановить из облака';

  @override
  String get cloudUploadSuccess => 'Резервная копия загружена';

  @override
  String get cloudRestoreSuccess => 'Данные восстановлены';

  @override
  String get noCloudBackupFound => 'Облачная копия не найдена';

  @override
  String cloudOperationFailed(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get about => 'О программе';

  @override
  String get version => 'Версия';

  @override
  String get expensesTitle => 'Расходы';

  @override
  String get navExpenses => 'Расходы';

  @override
  String get expense => 'Расход';

  @override
  String get addExpense => 'Добавить расход';

  @override
  String get editExpense => 'Изменить расход';

  @override
  String get expenseAmount => 'Сумма';

  @override
  String get expenseCategory => 'Категория';

  @override
  String get expenseMethod => 'Метод';

  @override
  String get expenseMethodCash => 'Наличные';

  @override
  String get expenseMethodBank => 'Банк';

  @override
  String get expenseDate => 'Дата расхода';

  @override
  String get expenseNote => 'Примечание';

  @override
  String get totalOut => 'Всего расходов';

  @override
  String get newCategory => 'Новая категория';

  @override
  String get expensesByCategory => 'Расходы по категориям';

  @override
  String get selectCategory => 'Выберите категорию';

  @override
  String categoryShare(String percentage) {
    return '$percentage%';
  }

  @override
  String get emptyExpenses => 'Нет расходов';

  @override
  String get expenseCategoryRent => 'Аренда';

  @override
  String get expenseCategoryTransport => 'Транспорт';

  @override
  String get expenseCategoryUtilities => 'Коммунальные услуги';

  @override
  String get expenseCategoryWages => 'Зарплата';

  @override
  String get expenseCategoryGoods => 'Товары';

  @override
  String get expenseCategoryFood => 'Еда';

  @override
  String get expenseCategoryCommunication => 'Связь';

  @override
  String get expenseCategoryOther => 'Прочее';

  @override
  String get thisWeek => 'На этой неделе';

  @override
  String get thisMonth => 'В этом месяце';

  @override
  String get customRange => 'Пользовательский диапазон';

  @override
  String get loading => 'Загрузка...';

  @override
  String get errorLoadingData => 'Ошибка: не удалось загрузить данные';

  @override
  String get unknown => 'Неизвестно';

  @override
  String get upgradeTitle => 'Toý depderi Pro';

  @override
  String get upgradeFreeLimitReached => 'Лимит бесплатной версии исчерпан';

  @override
  String get upgradeProFeature => 'Это функция Pro';

  @override
  String get upgradeContactToActivate => 'Свяжитесь с нами для активации';

  @override
  String get upgradeHaveCode => 'У меня есть код активации';

  @override
  String get upgradeContinueFree => 'Продолжить бесплатно';

  @override
  String get upgradeProBenefits =>
      'В Pro неограниченные контакты, записи, платежи и расходы';

  @override
  String get upgradeGetPro => 'Получить Pro';

  @override
  String get smartAddTitle => 'Ввод по тексту';

  @override
  String get smartAddHint => 'Пример: \'Ахмет дал 500 манатов\'';

  @override
  String get smartAddExample => 'Пример:';

  @override
  String get smartAddParse => 'Разобрать';

  @override
  String get smartAddParsing => 'Обработка...';

  @override
  String get smartAddProcessing => 'Текст обрабатывается';

  @override
  String get smartAddSelectContact => 'Выбрать';

  @override
  String get smartAddSave => 'Подтвердить и сохранить';

  @override
  String get optionPayment => 'Платёж';

  @override
  String get optionNewDebt => 'Новый долг';

  @override
  String get paymentSettleHint => 'Погашает существующий долг';

  @override
  String get newDebtHint => 'Создаёт новую запись долга';

  @override
  String get upgradeExcelExport => 'Экспорт в Excel - функция Pro';

  @override
  String get upgradeIouSharing =>
      'Совместное использование выписки - функция Pro';

  @override
  String get upgradeCloudBackup => 'Облачная резервная копия - функция Pro';

  @override
  String get upgradeVoice => 'Голосовой ввод - функция Pro';

  @override
  String get upgradeSmartAdd => 'Умный ввод текста - функция Pro';

  @override
  String get licensePlayInfo =>
      'Введите код активации для активации Pro или продолжайте бесплатно.';

  @override
  String get licenseSupportContact => 'Свяжитесь с нами для получения помощи';

  @override
  String get licenseManualPaymentInfo =>
      'Приобретите Pro сами, связавшись с нами, чтобы получить код активации.';

  @override
  String get onbSkip => 'Пропустить';

  @override
  String get onbNext => 'Далее';

  @override
  String get onbStart => 'Начать';

  @override
  String get chooseLanguage => 'Выберите язык';

  @override
  String get onbPage1Title => 'Вести учёт теперь просто';

  @override
  String get onbPage1Body =>
      'Долги клиентов и долги поставщикам — всё в одном месте.';

  @override
  String get onbPage2Title => 'Всё в одной кнопке «+»';

  @override
  String get onbPage2Body =>
      'Долги, платежи и расходы добавляются кнопкой «+» внизу. Платёж автоматически закрывает старые счета.';

  @override
  String get onbPage3Title => 'Готово!';

  @override
  String get onbPage3Body =>
      'В занятое время делайте голосовые или текстовые заметки — они попадут на страницу «Заметки», а позже превратятся в записи одним нажатием. PIN, резервная копия, экспорт — в настройках.';

  @override
  String get greetingNight => 'Доброй ночи';

  @override
  String get greetingMorning => 'Доброе утро';

  @override
  String get greetingDay => 'Добрый день';

  @override
  String get greetingEvening => 'Добрый вечер';

  @override
  String get netBalance => 'Чистый остаток';

  @override
  String get appTagline => 'Ваша финансовая книга учёта';

  @override
  String get moveToRecycleBinQuestion => 'Переместить в корзину?';

  @override
  String get movedToRecycleBin => 'Перемещено в корзину';

  @override
  String get deleteError => 'Ошибка при удалении';

  @override
  String get paymentDeleteBlocked =>
      'Нельзя удалить платёж: связанный остаток кредита уже использован.';

  @override
  String genericError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get confirmTitle => 'Подтвердите';

  @override
  String get result => 'РЕЗУЛЬТАТ';

  @override
  String get typeLabel => 'Тип';

  @override
  String get retry => 'Заново';

  @override
  String get tryAgain => 'Попробуйте снова';

  @override
  String get today => 'Сегодня';

  @override
  String get voiceTagline => 'Голосом — очень просто';

  @override
  String get voiceLockedBody =>
      'Голосовой ввод доступен в Pro. Разовая активация.';

  @override
  String get unlockLicense => 'Открыть лицензию';

  @override
  String get voiceSayEntry => 'Произнесите запись';

  @override
  String get voiceExample => 'Скажите, например: «Ахмету 500 манат долг»';

  @override
  String get voiceTapToStop => 'Нажмите, чтобы остановить';

  @override
  String get voiceProcessing => 'Обработка голоса';

  @override
  String get voiceTranscriptLabel => 'Распознанный текст';

  @override
  String get workspace => 'Рабочее пространство';

  @override
  String get pinSubtitle => '6-значный код';

  @override
  String get autoApplyCreditDesc =>
      'Переплата автоматически переходит на следующий открытый долг';

  @override
  String get supportSection => 'Поддержка';

  @override
  String get helpAndSupport => 'Помощь и поддержка';

  @override
  String get privacyTitle => 'Конфиденциальность';

  @override
  String get privacyNote =>
      'Все записи хранятся только на этом телефоне. «Голосовой» и «текстовый ввод» отправляют сказанное или введённое в Google для распознавания. Облачная копия — по желанию: она хранится только в вашем аккаунте.';

  @override
  String get proPrice => '400 TMT в год';

  @override
  String get proFeatureUnlimited => 'Безлимит контактов, записей и платежей';

  @override
  String get proFeatureExpenses => 'Безлимит расходов и свои категории';

  @override
  String get proFeatureSharing => 'Отправка выписки (PDF) и экспорт (Excel)';

  @override
  String get proFeatureCloud => 'Облачная копия и восстановление';

  @override
  String get proFeatureAi => 'Текстовый ввод с ИИ';

  @override
  String trialDaysLeft(int count) {
    return 'Пробный Pro: осталось $count дн.';
  }

  @override
  String get trialEndsToday => 'Пробный Pro заканчивается сегодня';

  @override
  String licenseExpiresSoon(int count) {
    return 'Pro истекает через $count дн. — продлите заранее';
  }

  @override
  String get statementTitle => 'Выписка';

  @override
  String statementDate(String date) {
    return 'Дата: $date';
  }

  @override
  String statementOwedToYou(String amount) {
    return 'Вам должны: $amount';
  }

  @override
  String statementYouOwe(String amount) {
    return 'Вы должны: $amount';
  }

  @override
  String get statementBalanceLabel => 'Баланс';

  @override
  String get statementSettledLabel => 'Погашенные записи';

  @override
  String get shareExport => 'Поделиться';

  @override
  String get shareExportDesc => 'Поделиться отчётом в PDF или Excel';

  @override
  String get documentLanguage => 'Язык документа';

  @override
  String get exportFormat => 'Формат';

  @override
  String get pdfStatement => 'PDF-выписка';

  @override
  String get pdfStatementDesc => 'Профессиональная выписка по счёту';

  @override
  String get accountStatement => 'Выписка по счёту';

  @override
  String get statementActivity => 'История операций';

  @override
  String get debit => 'Дебет';

  @override
  String get credit => 'Кредит';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get openingBalance => 'Начальный баланс';

  @override
  String get closingBalance => 'Итоговый баланс';

  @override
  String get paymentsReceived => 'Полученные платежи';

  @override
  String get paymentsSent => 'Выплаченные платежи';

  @override
  String pageOf(String current, String total) {
    return 'Страница $current/$total';
  }

  @override
  String get statusLabel => 'Статус';

  @override
  String get balance => 'Остаток';

  @override
  String get direction => 'Направление';

  @override
  String get fieldLabelFullName => 'ИМЯ И ФАМИЛИЯ';

  @override
  String get favoriteSubtitle => 'Показывать вверху списка';

  @override
  String get notePlaceholder => 'Дополнительная заметка...';

  @override
  String get sectionDetails => 'Детали';

  @override
  String get receivableSubtitle => 'Мне должны';

  @override
  String get payableSubtitle => 'Я должен';

  @override
  String get directionReceivedLabel => 'Получил';

  @override
  String get directionReceivedSubtitle => 'Деньги пришли';

  @override
  String get directionSentLabel => 'Отдал';

  @override
  String get directionSentSubtitle => 'Деньги ушли';

  @override
  String get writeDebtAction => 'Записать долг';

  @override
  String get quickPeopleSection => 'Люди';

  @override
  String contactOwesYouChip(String name, String amount) {
    return '$name должен вам: $amount';
  }

  @override
  String youOweContactChip(String name, String amount) {
    return 'Вы должны $name: $amount';
  }

  @override
  String get noOpenDebtChip =>
      'Открытых долгов нет — будет записано как переплата';

  @override
  String get paymentAmountLabel => 'Сумма платежа';

  @override
  String get whoLabel => 'Кто';

  @override
  String get nextAllocate => 'Далее: Распределить';

  @override
  String get discardTitle => 'Выйти?';

  @override
  String get discardBody => 'Введённые данные будут потеряны.';

  @override
  String get discardConfirm => 'Выйти';

  @override
  String get discardCancel => 'Остаться';

  @override
  String get paymentLockedError =>
      'Изменить платёж нельзя: остаток кредита уже использован.';

  @override
  String get guideNavLabel => 'Руководство';

  @override
  String get guideTitle => 'Руководство';

  @override
  String get guideSec1Title => 'Добавление операции';

  @override
  String get guideSec1Body =>
      'Нажмите «+» внизу экрана. Сначала выберите «С контактом» или «Без контакта», затем укажите выполненную операцию.';

  @override
  String get guideSec2Title => 'С контактом';

  @override
  String get guideSec2Body =>
      'Выберите клиента или поставщика. Можно записать продажу или покупку в долг либо за наличные, получение оплаты по долгу или погашение своего долга.';

  @override
  String get guideSec3Title => 'Без контакта';

  @override
  String get guideSec3Body =>
      'Записывайте продажу или покупку товара за наличные, расход, внесение денег в кассу и получение денег из кассы.';

  @override
  String get guideSec4Title => 'Как меняются долг и касса?';

  @override
  String get guideSec4Body =>
      'У каждого контакта один общий остаток. Новая операция увеличивает, уменьшает или не меняет долг. Платёж вычитается из общего остатка — закрывать каждый долг отдельно не нужно. Перед сохранением также показано влияние на кассу.';

  @override
  String get guideSec5Title => 'Заметки';

  @override
  String get guideSec5Body =>
      'Нажмите «+» на странице «Заметки» и добавьте голосовую или текстовую заметку. Позже её можно открыть и превратить в нужную учётную запись.';

  @override
  String get guideSec6Title => 'Расходы';

  @override
  String get guideSec6Body =>
      'В разделе «Без контакта» выберите «Расход», укажите сумму и категорию. Наличный расход уменьшает остаток кассы.';

  @override
  String get guideSec7Title => 'Отчёты и PDF';

  @override
  String get guideSec7Body =>
      'Создавайте отчёт по контакту или общий и делитесь им в виде PDF.';

  @override
  String get guideSec8Title => 'Резервная копия и облако';

  @override
  String get guideSec8Body =>
      'Данные хранятся только на телефоне. Делайте резервную копию в файл или загружайте в облако (Pro).';

  @override
  String get guideSec9Title => 'Pro и пробный период';

  @override
  String get guideSec9Body =>
      'Заметки, расширенные возможности и облако доступны в Pro. Их можно попробовать в бесплатном пробном периоде.';

  @override
  String get profileSection => 'Профиль';

  @override
  String get profileNameLabel => 'Ваше имя';

  @override
  String get profileNameHint => 'Введите имя';

  @override
  String get profileNameUnset => 'Не задано';

  @override
  String get welcomeTitle => 'Добро пожаловать!';

  @override
  String get welcomeNameLabel => 'Ваше имя (по желанию)';

  @override
  String get welcomeNameHint => 'Введите имя';

  @override
  String get welcomeGuideLine => 'Полное руководство доступно в Настройках.';

  @override
  String get welcomeOpenGuide => 'Открыть руководство';

  @override
  String get welcomeSkip => 'Пропустить';

  @override
  String get inboxTitle => 'Входящие';

  @override
  String get inboxEmpty => 'Ничего нет. Запишите голос или сделайте фото.';

  @override
  String inboxPendingCount(int count) {
    return '$count заметок ожидают';
  }

  @override
  String get inboxShowDone => 'Показать выполненные';

  @override
  String get inboxHideDone => 'Скрыть выполненные';

  @override
  String get inboxCreateEntry => 'Создать запись';

  @override
  String get inboxDeleteCapture => 'Подтвердить удаление';

  @override
  String get inboxDeleteCaptureBody =>
      'Эта заметка и файл будут удалены навсегда.';

  @override
  String get captureVoice => 'Записать голос';

  @override
  String get capturePhoto => 'Сделать фото';

  @override
  String get captureGallery => 'Выбрать из галереи';

  @override
  String get captureSaveNote => 'Сохранить заметку';

  @override
  String get captureOptionalNote => 'Примечание (необязательно)';

  @override
  String get captureDiscard => 'Подтвердить отмену';

  @override
  String get captureDiscardBody => 'Эта запись будет удалена.';

  @override
  String get captureRecording => 'Запись идёт…';

  @override
  String get captureTimeCap => 'Максимум 90 сек';

  @override
  String get capturePhotoRetake => 'Снять заново';

  @override
  String get capturePhotoPreview => 'Фото';

  @override
  String get captureNotOnDevice => 'Нет на этом устройстве';

  @override
  String inboxDashboardNudge(int count) {
    return '$count голос/фото ожидают';
  }

  @override
  String get autoInsertButton => 'Авто-вставка';

  @override
  String get autoInsertParseAll => 'Разобрать все';

  @override
  String get autoInsertConfirmTitle => 'Будет создана запись';

  @override
  String get autoInsertConfirmSave => 'Подтвердить и сохранить';

  @override
  String get autoInsertConfirmCancel => 'Изменить';

  @override
  String get autoInsertNoNetwork => 'Нет интернета. Введите вручную.';

  @override
  String get autoInsertNotConfigured => 'Сервер не настроен.';

  @override
  String autoInsertError(String reason) {
    return 'Не удалось распознать: $reason';
  }

  @override
  String get autoInsertContactUnresolved => 'Выберите контакт';

  @override
  String get autoInsertBatchDone => 'Все обработаны';

  @override
  String get proFeatureAutoInsert => 'Авто-вставка голосовых заметок (Pro)';

  @override
  String get yesterday => 'Вчера';

  @override
  String get history => 'История';

  @override
  String get contactNotFound => 'Контакт не найден';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountConfirmBody =>
      'Ваш аккаунт и все облачные резервные копии будут удалены навсегда. Это действие необратимо.';

  @override
  String get deleteAccountError => 'Не удалось удалить аккаунт';

  @override
  String get deleteAccountSuccess => 'Аккаунт удалён';

  @override
  String get deleteLocalDataTitle => 'Удалить данные и на этом телефоне?';

  @override
  String get deleteLocalDataBody =>
      'Аккаунт удалён. Удалить также данные учёта, сохранённые на этом телефоне? Это действие необратимо.';

  @override
  String get deleteLocalDataConfirm => 'Удалить с телефона';

  @override
  String get keepLocalData => 'Оставить';

  @override
  String get localDataDeleted => 'Данные на телефоне удалены';

  @override
  String get setupTitle => 'Что отмечаете?';

  @override
  String get setupSubtitle => 'Выберите тип торжества — позже можно изменить.';

  @override
  String get setupGroupToylar => 'Торжества';

  @override
  String get setupGroupDini => 'Религиозные обряды';

  @override
  String get setupGroupOther => 'Другие';

  @override
  String setupEventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count мероприятия',
      many: '$count мероприятий',
      few: '$count мероприятия',
      one: '$count мероприятие',
    );
    return '$_temp0';
  }

  @override
  String get setupSingleDay => 'Однодневное торжество';

  @override
  String get toyTitle => 'Той';

  @override
  String get toyTotalGuests => 'Всего гостей';

  @override
  String get toyEvents => 'Мероприятия';

  @override
  String get toyAddEvent => 'Добавить';

  @override
  String get toyNoEvents => 'Пока нет мероприятий.';

  @override
  String get toyNewEvent => 'Новое мероприятие';

  @override
  String get toyEventNameHint => 'Название мероприятия';

  @override
  String get toyAddButton => 'Добавить';

  @override
  String get toyRenameEvent => 'Изменить мероприятие';

  @override
  String get toyDeleteEventTitle => 'Удалить мероприятие';

  @override
  String toyDeleteEventBody(String name, int count) {
    return 'В мероприятии «$name» $count гостей. Удалить его?';
  }

  @override
  String get toyDeleteConfirm => 'Удалить';

  @override
  String toyLoadError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get batchTitleReceived => 'Полученные подарки';

  @override
  String get batchTitleGiven => 'Подаренные подарки';

  @override
  String get batchDirReceived => 'Получено';

  @override
  String get batchDirGiven => 'Подарено';

  @override
  String get batchEvent => 'Событие';

  @override
  String get batchOccasion => 'Повод (чья свадьба…)';

  @override
  String get batchDate => 'Дата';

  @override
  String get batchPerson => 'Человек';

  @override
  String get batchCash => 'Деньги';

  @override
  String get batchItems => 'Вещи';

  @override
  String get batchAddCustomItem => '+ другое';

  @override
  String get batchNewPerson => 'будет создан новый человек';

  @override
  String batchDuplicateWarn(String name) {
    return 'Похожий человек: $name';
  }

  @override
  String get batchSave => 'Сохранить';

  @override
  String get batchSessionEmpty => 'Пока ничего не добавлено';

  @override
  String get batchUndo => 'Удалить';

  @override
  String batchTally(int count) {
    return '$count подарков';
  }
}
