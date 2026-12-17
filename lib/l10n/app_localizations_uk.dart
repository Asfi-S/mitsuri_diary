// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Mitsuri Diary';

  @override
  String get homeTitle => 'Mitsuri Diary';

  @override
  String get emptyList => 'Упс! Тут самотньо 😭';

  @override
  String get newEntry => 'Новий запис';

  @override
  String get settings => 'Налаштування';

  @override
  String get about => 'Про застосунок';

  @override
  String get theme => 'Тема';

  @override
  String get language => 'Мова';

  @override
  String get lightTheme => 'Світла';

  @override
  String get darkTheme => 'Темна';

  @override
  String get systemTheme => 'Системна';

  @override
  String get createTitleHint => 'Заголовок';

  @override
  String get createContentHint => 'Напиши свої думки тут...';

  @override
  String get saveEntry => 'Зберегти';

  @override
  String get entrySaved => 'Запис збережено';

  @override
  String get backupPasswordTitle => 'Пароль для бекапу';

  @override
  String get enterPassword => 'Введи пароль';

  @override
  String get backupCreated => 'Бекап створено!';

  @override
  String get backupError => 'Помилка бекапу';

  @override
  String get invalidBackupFile => 'Файл має бути .mitsu або .zip';

  @override
  String get backupRestored => 'Бекап імпортовано!';

  @override
  String get importError => 'Помилка імпорту';

  @override
  String get setPinTitle => 'Встановити PIN';

  @override
  String get enterPin => 'Введи PIN';

  @override
  String get pinSaved => 'PIN збережено!';

  @override
  String get removePinQuestion => 'Видалити PIN?';

  @override
  String get removePinDescription => 'Захист застосунку буде вимкнено.';

  @override
  String get pinRemoved => 'PIN видалено.';

  @override
  String get clearAllTitle => 'Очистити всі записи?';

  @override
  String get clearAllWarning => 'Це незворотна дія.';

  @override
  String get allNotesDeleted => 'Усі записи видалено.';

  @override
  String get ok => 'ОК';

  @override
  String get cancel => 'Скасувати';

  @override
  String get delete => 'Видалити';

  @override
  String get current => 'Поточний';

  @override
  String get none => 'немає';

  @override
  String get enabled => 'встановлено';

  @override
  String get setOrChangePin => 'Встановити / змінити PIN';

  @override
  String get removePin => 'Видалити PIN';

  @override
  String get removeProtection => 'Зняти захист';

  @override
  String get createBackup => 'Створити резервну копію';

  @override
  String get zipOrMitsu => 'ZIP або .mitsu';

  @override
  String get restoreBackup => 'Відновити з бекапу';

  @override
  String get selectBackupFile => 'Обрати файл';

  @override
  String get changeLanguage => 'Змінити мову';

  @override
  String get aboutApp => 'Інформація про Mitsuri Diary';

  @override
  String get clearAllNotes => 'Очистити всі нотатки';

  @override
  String get irreversibleAction => 'Незворотна дія';

  @override
  String get editEntry => 'Редагувати запис';

  @override
  String get createdAt => 'Створено';

  @override
  String get updatedAt => 'Оновлено';

  @override
  String get titleRequired => 'Вкажи заголовок';

  @override
  String get contentRequired => 'Напиши щось у записі';

  @override
  String get saving => 'Збереження…';

  @override
  String get aboutDescription => 'Особистий зашифрований щоденник з атмосферою Асфінії.';

  @override
  String get developer => 'Розробник';

  @override
  String get appVersion => 'Версія застосунку';

  @override
  String get luminRecords => 'Ваші Люмінарні Записи';

  @override
  String get pinTitle => 'Введи PIN';

  @override
  String get pinLabel => 'PIN-код';

  @override
  String get pinButton => 'Увійти';

  @override
  String get wrongPin => 'Невірний PIN';

  @override
  String get pinInvalid => 'PIN має містити 4–6 цифр';

  @override
  String pinLocked(int seconds) {
    return 'Забагато спроб. Спробуй через $seconds с';
  }

  @override
  String get all => 'Усі';

  @override
  String get pin => 'Закріпити';

  @override
  String get tags => 'Теги';

  @override
  String get mood => 'Настрій';

  @override
  String get insertDate => 'Вставити дату';

  @override
  String get reminder => 'Нагадування';

  @override
  String reminderAt(String date) {
    return 'Нагадування: $date';
  }

  @override
  String get removeReminder => 'Прибрати нагадування';

  @override
  String get reminderInPast => '⛔ Цей час уже минув';

  @override
  String get notificationsDenied => 'Сповіщення вимкнені — нагадування не з\'явиться';

  @override
  String get discardTitle => 'Скасувати зміни?';

  @override
  String get discardBody => 'У тебе є незбережений текст.';

  @override
  String get exit => 'Вийти';

  @override
  String get calendarTitle => 'Календар записів';

  @override
  String get pickDay => 'Вибери день 📅';

  @override
  String get saveBackupDialog => 'Зберегти бекап Mitsuri Diary';

  @override
  String get repeatPassword => 'Повтори пароль';

  @override
  String get passwordsDontMatch => 'Паролі не збігаються';

  @override
  String get wrongBackupPassword => 'Невірний пароль';

  @override
  String get badBackupFile => 'Файл пошкоджений або це не бекап Mitsuri';

  @override
  String get storageRecovered => 'Не вдалося відкрити базу щоденника. Старий файл збережено — віднови записи з бекапу.';

  @override
  String get startupError => 'Не вдалося запустити Mitsuri Diary';

  @override
  String get tagNameHint => 'Назва тегу';

  @override
  String get newTag => 'Новий тег';

  @override
  String get renameTag => 'Перейменувати тег';

  @override
  String mergeTagsQuestion(String from, String to) {
    return 'Тег #$to вже існує. Об\'єднати з ним #$from?';
  }

  @override
  String deleteTagQuestion(String tag, int count) {
    return 'Видалити тег #$tag? Його буде прибрано із записів: $count. Самі записи залишаться.';
  }

  @override
  String get manageTags => 'Теги';

  @override
  String get manageTagsHint => 'Додати, перейменувати чи видалити теги';

  @override
  String get noTags => 'Тегів поки немає';

  @override
  String entriesCount(int count) {
    return 'Записів: $count';
  }

  @override
  String get moodStats => 'Статистика настрою';

  @override
  String get noEntriesForPeriod => 'За цей період записів немає';

  @override
  String get moodTrend => 'Настрій у часі';

  @override
  String get moodDistribution => 'Як часто';

  @override
  String get moodByTag => 'Настрій за тегами';

  @override
  String get periodWeek => 'Тиждень';

  @override
  String get periodMonth => 'Місяць';

  @override
  String get periodYear => 'Рік';

  @override
  String get periodAll => 'Усе';

  @override
  String get entriesLabel => 'записів';

  @override
  String get averageMood => 'середній настрій';

  @override
  String get streakDays => 'днів поспіль';

  @override
  String get biometricReason => 'Розблокувати Mitsuri Diary';

  @override
  String get useBiometrics => 'Увійти за відбитком / Face ID';

  @override
  String get biometricUnlock => 'Вхід за біометрією';

  @override
  String get biometricUnlockHint => 'Відбиток або Face ID замість PIN';

  @override
  String get dailyReminder => 'Щоденне нагадування';

  @override
  String dailyReminderAt(String time) {
    return 'Щодня о $time';
  }

  @override
  String get dailyReminderHint => 'Нагадає записати, як минув день';

  @override
  String get dailyReminderTime => 'Час нагадування';

  @override
  String get dailyReminderNotifTitle => '💖 Як минув твій день?';

  @override
  String get dailyReminderNotifBody => 'Знайди хвилинку записати це в Mitsuri Diary';

  @override
  String get movedToTrash => 'Запис переміщено в кошик';

  @override
  String get undo => 'Скасувати';

  @override
  String get trash => 'Нещодавно видалені';

  @override
  String get trashSubtitle => 'Видалені записи зберігаються 30 днів';

  @override
  String get trashHint => 'Записи звідси видаляються назавжди через 30 днів.';

  @override
  String get trashEmpty => 'Тут порожньо — видалених записів немає';

  @override
  String trashDaysLeft(int days) {
    return 'Зникне назавжди через $days дн.';
  }

  @override
  String get restoreEntry => 'Відновити';

  @override
  String get entryRestored => 'Запис відновлено';

  @override
  String get deleteForever => 'Видалити назавжди';

  @override
  String get deleteForeverQuestion => 'Запис буде видалено назавжди. Цю дію не можна скасувати.';

  @override
  String get emptyTrash => 'Очистити кошик';

  @override
  String emptyTrashQuestion(int count) {
    return 'Видалити назавжди всі записи з кошика ($count)? Цю дію не можна скасувати.';
  }

  @override
  String get draftRestored => 'Відновлено незбережену чернетку';

  @override
  String get discardDraft => 'Відкинути';

  @override
  String get dateInFuture => '⛔ Цей час ще не настав';

  @override
  String get newEntryForDay => 'Новий запис на цей день';
}
