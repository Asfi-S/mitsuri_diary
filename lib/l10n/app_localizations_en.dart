// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Mitsuri Diary';

  @override
  String get homeTitle => 'Mitsuri Diary';

  @override
  String get emptyList => 'Oops! It\'s lonely here 😭';

  @override
  String get newEntry => 'New entry';

  @override
  String get settings => 'Settings';

  @override
  String get about => 'About app';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'System';

  @override
  String get createTitleHint => 'Title';

  @override
  String get createContentHint => 'Write your thoughts here...';

  @override
  String get saveEntry => 'Save';

  @override
  String get entrySaved => 'Entry saved';

  @override
  String get backupPasswordTitle => 'Backup password';

  @override
  String get enterPassword => 'Enter password';

  @override
  String get backupCreated => 'Backup created!';

  @override
  String get backupError => 'Backup error';

  @override
  String get invalidBackupFile => 'The file must be .mitsu or .zip';

  @override
  String get backupRestored => 'Backup restored!';

  @override
  String get importError => 'Import error';

  @override
  String get setPinTitle => 'Set PIN';

  @override
  String get enterPin => 'Enter PIN';

  @override
  String get pinSaved => 'PIN saved!';

  @override
  String get removePinQuestion => 'Remove PIN?';

  @override
  String get removePinDescription => 'App protection will be disabled.';

  @override
  String get pinRemoved => 'PIN removed.';

  @override
  String get clearAllTitle => 'Delete all notes?';

  @override
  String get clearAllWarning => 'This action cannot be undone.';

  @override
  String get allNotesDeleted => 'All notes have been deleted.';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get current => 'Current';

  @override
  String get none => 'none';

  @override
  String get enabled => 'enabled';

  @override
  String get setOrChangePin => 'Set / change PIN';

  @override
  String get removePin => 'Remove PIN';

  @override
  String get removeProtection => 'Disable protection';

  @override
  String get createBackup => 'Create backup';

  @override
  String get zipOrMitsu => 'ZIP or .mitsu';

  @override
  String get restoreBackup => 'Restore from backup';

  @override
  String get selectBackupFile => 'Select backup file';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get aboutApp => 'About Mitsuri Diary';

  @override
  String get clearAllNotes => 'Delete all notes';

  @override
  String get irreversibleAction => 'This action is irreversible';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get createdAt => 'Created';

  @override
  String get updatedAt => 'Updated';

  @override
  String get titleRequired => 'Enter a title';

  @override
  String get contentRequired => 'Write something in the entry';

  @override
  String get saving => 'Saving…';

  @override
  String get aboutDescription => 'A personal encrypted diary with the gentle atmosphere of Asfinia.';

  @override
  String get developer => 'Developer';

  @override
  String get appVersion => 'App version';

  @override
  String get luminRecords => 'Your Luminary Entries';

  @override
  String get pinTitle => 'Enter PIN';

  @override
  String get pinLabel => 'PIN code';

  @override
  String get pinButton => 'Unlock';

  @override
  String get wrongPin => 'Incorrect PIN';

  @override
  String get pinInvalid => 'PIN must be 4–6 digits';

  @override
  String pinLocked(int seconds) {
    return 'Too many attempts. Try again in $seconds s';
  }

  @override
  String get all => 'All';

  @override
  String get pin => 'Pin';

  @override
  String get tags => 'Tags';

  @override
  String get mood => 'Mood';

  @override
  String get insertDate => 'Insert date';

  @override
  String get reminder => 'Reminder';

  @override
  String reminderAt(String date) {
    return 'Reminder: $date';
  }

  @override
  String get removeReminder => 'Remove reminder';

  @override
  String get reminderInPast => '⛔ This time has already passed';

  @override
  String get notificationsDenied => 'Notifications are disabled — the reminder won\'t appear';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'You have unsaved text.';

  @override
  String get exit => 'Exit';

  @override
  String get calendarTitle => 'Entries calendar';

  @override
  String get pickDay => 'Pick a day 📅';

  @override
  String get saveBackupDialog => 'Save Mitsuri Diary backup';

  @override
  String get repeatPassword => 'Repeat password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get wrongBackupPassword => 'Wrong password';

  @override
  String get badBackupFile => 'The file is damaged or isn\'t a Mitsuri backup';

  @override
  String get storageRecovered => 'Couldn\'t open the diary database. The old file was kept — restore your entries from a backup.';

  @override
  String get startupError => 'Couldn\'t start Mitsuri Diary';

  @override
  String get tagNameHint => 'Tag name';

  @override
  String get newTag => 'New tag';

  @override
  String get renameTag => 'Rename tag';

  @override
  String mergeTagsQuestion(String from, String to) {
    return 'Tag #$to already exists. Merge #$from into it?';
  }

  @override
  String deleteTagQuestion(String tag, int count) {
    return 'Delete tag #$tag? It will be removed from $count entries. The entries themselves stay.';
  }

  @override
  String get manageTags => 'Tags';

  @override
  String get manageTagsHint => 'Add, rename or delete tags';

  @override
  String get noTags => 'No tags yet';

  @override
  String entriesCount(int count) {
    return 'Entries: $count';
  }

  @override
  String get moodStats => 'Mood stats';

  @override
  String get noEntriesForPeriod => 'No entries for this period';

  @override
  String get moodTrend => 'Mood over time';

  @override
  String get moodDistribution => 'How often';

  @override
  String get moodByTag => 'Mood by tag';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get periodYear => 'Year';

  @override
  String get periodAll => 'All';

  @override
  String get entriesLabel => 'entries';

  @override
  String get averageMood => 'average mood';

  @override
  String get streakDays => 'days in a row';

  @override
  String get biometricReason => 'Unlock Mitsuri Diary';

  @override
  String get useBiometrics => 'Use fingerprint / Face ID';

  @override
  String get biometricUnlock => 'Unlock with biometrics';

  @override
  String get biometricUnlockHint => 'Fingerprint or Face ID instead of the PIN';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String dailyReminderAt(String time) {
    return 'Every day at $time';
  }

  @override
  String get dailyReminderHint => 'A nudge to write about your day';

  @override
  String get dailyReminderTime => 'Reminder time';

  @override
  String get dailyReminderNotifTitle => '💖 How was your day?';

  @override
  String get dailyReminderNotifBody => 'Take a minute to write it down in Mitsuri Diary';

  @override
  String get movedToTrash => 'Entry moved to trash';

  @override
  String get undo => 'Undo';

  @override
  String get trash => 'Recently deleted';

  @override
  String get trashSubtitle => 'Deleted entries are kept for 30 days';

  @override
  String get trashHint => 'Entries here are deleted for good after 30 days.';

  @override
  String get trashEmpty => 'Nothing here — no deleted entries';

  @override
  String trashDaysLeft(int days) {
    return 'Deleted for good in $days d';
  }

  @override
  String get restoreEntry => 'Restore';

  @override
  String get entryRestored => 'Entry restored';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String get deleteForeverQuestion => 'This entry will be deleted for good. This can\'t be undone.';

  @override
  String get emptyTrash => 'Empty trash';

  @override
  String emptyTrashQuestion(int count) {
    return 'Delete all $count entries in the trash for good? This can\'t be undone.';
  }

  @override
  String get draftRestored => 'Unsaved draft restored';

  @override
  String get discardDraft => 'Discard';

  @override
  String get dateInFuture => '⛔ This time hasn\'t come yet';

  @override
  String get newEntryForDay => 'New entry for this day';
}
