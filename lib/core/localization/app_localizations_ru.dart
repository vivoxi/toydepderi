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
  String get navDashboard => 'Главная';

  @override
  String get total => 'Итого';

  @override
  String get entries => 'Записи';

  @override
  String get expenses => 'Расходы';

  @override
  String get addPayment => 'Добавить платёж';

  @override
  String get save => 'Сохранить';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get delete => 'Удалить';

  @override
  String get amount => 'Сумма';

  @override
  String get currency => 'Валюта';

  @override
  String get dueDate => 'Срок';

  @override
  String get note => 'Примечание';

  @override
  String get statusOpen => 'Открыто';

  @override
  String get statusPartial => 'Частично';

  @override
  String get statusClosed => 'Закрыто';

  @override
  String get pinSetup => 'Задайте PIN-код';

  @override
  String get pinEnter => 'Введите PIN-код';

  @override
  String get pinIncorrect => 'Неверный PIN-код';

  @override
  String get cloudBackup => 'Облачное резервное копирование';

  @override
  String get importJson => 'Восстановить (JSON)';

  @override
  String get search => 'Поиск';

  @override
  String get all => 'Все';

  @override
  String get phone => 'Телефон';

  @override
  String get undo => 'Отменить';

  @override
  String get pinLocked => 'PIN заблокирован — подождите 30 с';

  @override
  String get settings => 'Настройки';

  @override
  String get displayCurrency => 'Отображаемая валюта';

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
  String get confirmPinTitle => 'Подтвердите PIN';

  @override
  String get pinMismatch => 'PIN не совпадают, попробуйте снова';

  @override
  String get pinSet => 'PIN установлен';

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
  String licensePhoneBound(String phone) {
    return 'Лицензия привязана к номеру $phone. Сохраните этот номер, чтобы восстановить доступ после переустановки.';
  }

  @override
  String get licenseContinue => 'Продолжить';

  @override
  String get featuresUnlocked => 'Доступные функции';

  @override
  String get restore => 'Восстановить';

  @override
  String get about => 'О программе';

  @override
  String get version => 'Версия';

  @override
  String get addExpense => 'Добавить расход';

  @override
  String get loading => 'Загрузка...';

  @override
  String get upgradeTitle => 'Toý depderi Pro';

  @override
  String get upgradeContactToActivate => 'Свяжитесь с нами для активации';

  @override
  String get upgradeHaveCode => 'У меня есть код активации';

  @override
  String get upgradeContinueFree => 'Продолжить бесплатно';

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
  String get appTagline => 'Учёт вашего тоя — в одной книге';

  @override
  String get workspace => 'Рабочее пространство';

  @override
  String get pinSubtitle => '6-значный код';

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
  String get balance => 'Остаток';

  @override
  String get direction => 'Направление';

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
  String get proFeatureAutoInsert => 'Авто-вставка голосовых заметок (Pro)';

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
