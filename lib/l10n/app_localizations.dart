import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('uk'),
    Locale('zh')
  ];

  /// Application name displayed on the top bar
  ///
  /// In en, this message translates to:
  /// **'Mitsuri Diary'**
  String get appName;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mitsuri Diary'**
  String get homeTitle;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Oops! It\'s lonely here 😭'**
  String get emptyList;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About app'**
  String get about;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @createTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get createTitleHint;

  /// No description provided for @createContentHint.
  ///
  /// In en, this message translates to:
  /// **'Write your thoughts here...'**
  String get createContentHint;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveEntry;

  /// No description provided for @entrySaved.
  ///
  /// In en, this message translates to:
  /// **'Entry saved'**
  String get entrySaved;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get backupPasswordTitle;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPassword;

  /// No description provided for @backupCreated.
  ///
  /// In en, this message translates to:
  /// **'Backup created!'**
  String get backupCreated;

  /// No description provided for @backupError.
  ///
  /// In en, this message translates to:
  /// **'Backup error'**
  String get backupError;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'The file must be .mitsu or .zip'**
  String get invalidBackupFile;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored!'**
  String get backupRestored;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Import error'**
  String get importError;

  /// No description provided for @setPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPinTitle;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @pinSaved.
  ///
  /// In en, this message translates to:
  /// **'PIN saved!'**
  String get pinSaved;

  /// No description provided for @removePinQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN?'**
  String get removePinQuestion;

  /// No description provided for @removePinDescription.
  ///
  /// In en, this message translates to:
  /// **'App protection will be disabled.'**
  String get removePinDescription;

  /// No description provided for @pinRemoved.
  ///
  /// In en, this message translates to:
  /// **'PIN removed.'**
  String get pinRemoved;

  /// No description provided for @clearAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all notes?'**
  String get clearAllTitle;

  /// No description provided for @clearAllWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get clearAllWarning;

  /// No description provided for @allNotesDeleted.
  ///
  /// In en, this message translates to:
  /// **'All notes have been deleted.'**
  String get allNotesDeleted;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get none;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'enabled'**
  String get enabled;

  /// No description provided for @setOrChangePin.
  ///
  /// In en, this message translates to:
  /// **'Set / change PIN'**
  String get setOrChangePin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removePin;

  /// No description provided for @removeProtection.
  ///
  /// In en, this message translates to:
  /// **'Disable protection'**
  String get removeProtection;

  /// No description provided for @createBackup.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get createBackup;

  /// No description provided for @zipOrMitsu.
  ///
  /// In en, this message translates to:
  /// **'ZIP or .mitsu'**
  String get zipOrMitsu;

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get restoreBackup;

  /// No description provided for @selectBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Select backup file'**
  String get selectBackupFile;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About Mitsuri Diary'**
  String get aboutApp;

  /// No description provided for @clearAllNotes.
  ///
  /// In en, this message translates to:
  /// **'Delete all notes'**
  String get clearAllNotes;

  /// No description provided for @irreversibleAction.
  ///
  /// In en, this message translates to:
  /// **'This action is irreversible'**
  String get irreversibleAction;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get createdAt;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updatedAt;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a title'**
  String get titleRequired;

  /// No description provided for @contentRequired.
  ///
  /// In en, this message translates to:
  /// **'Write something in the entry'**
  String get contentRequired;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'A personal encrypted diary with the gentle atmosphere of Asfinia.'**
  String get aboutDescription;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get appVersion;

  /// No description provided for @luminRecords.
  ///
  /// In en, this message translates to:
  /// **'Your Luminary Entries'**
  String get luminRecords;

  /// No description provided for @pinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get pinTitle;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN code'**
  String get pinLabel;

  /// No description provided for @pinButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get pinButton;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get wrongPin;

  /// No description provided for @pinInvalid.
  ///
  /// In en, this message translates to:
  /// **'PIN must be 4–6 digits'**
  String get pinInvalid;

  /// No description provided for @pinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds} s'**
  String pinLocked(int seconds);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @mood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get mood;

  /// No description provided for @insertDate.
  ///
  /// In en, this message translates to:
  /// **'Insert date'**
  String get insertDate;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder: {date}'**
  String reminderAt(String date);

  /// No description provided for @removeReminder.
  ///
  /// In en, this message translates to:
  /// **'Remove reminder'**
  String get removeReminder;

  /// No description provided for @reminderInPast.
  ///
  /// In en, this message translates to:
  /// **'⛔ This time has already passed'**
  String get reminderInPast;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are disabled — the reminder won\'t appear'**
  String get notificationsDenied;

  /// No description provided for @discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved text.'**
  String get discardBody;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Entries calendar'**
  String get calendarTitle;

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day 📅'**
  String get pickDay;

  /// No description provided for @saveBackupDialog.
  ///
  /// In en, this message translates to:
  /// **'Save Mitsuri Diary backup'**
  String get saveBackupDialog;

  /// No description provided for @repeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get repeatPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @wrongBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongBackupPassword;

  /// No description provided for @badBackupFile.
  ///
  /// In en, this message translates to:
  /// **'The file is damaged or isn\'t a Mitsuri backup'**
  String get badBackupFile;

  /// No description provided for @storageRecovered.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the diary database. The old file was kept — restore your entries from a backup.'**
  String get storageRecovered;

  /// No description provided for @startupError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start Mitsuri Diary'**
  String get startupError;

  /// No description provided for @tagNameHint.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagNameHint;

  /// No description provided for @newTag.
  ///
  /// In en, this message translates to:
  /// **'New tag'**
  String get newTag;

  /// No description provided for @renameTag.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get renameTag;

  /// No description provided for @mergeTagsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Tag #{to} already exists. Merge #{from} into it?'**
  String mergeTagsQuestion(String from, String to);

  /// No description provided for @deleteTagQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete tag #{tag}? It will be removed from {count} entries. The entries themselves stay.'**
  String deleteTagQuestion(String tag, int count);

  /// No description provided for @manageTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get manageTags;

  /// No description provided for @manageTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Add, rename or delete tags'**
  String get manageTagsHint;

  /// No description provided for @noTags.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get noTags;

  /// No description provided for @entriesCount.
  ///
  /// In en, this message translates to:
  /// **'Entries: {count}'**
  String entriesCount(int count);

  /// No description provided for @moodStats.
  ///
  /// In en, this message translates to:
  /// **'Mood stats'**
  String get moodStats;

  /// No description provided for @noEntriesForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No entries for this period'**
  String get noEntriesForPeriod;

  /// No description provided for @moodTrend.
  ///
  /// In en, this message translates to:
  /// **'Mood over time'**
  String get moodTrend;

  /// No description provided for @moodDistribution.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get moodDistribution;

  /// No description provided for @moodByTag.
  ///
  /// In en, this message translates to:
  /// **'Mood by tag'**
  String get moodByTag;

  /// No description provided for @periodWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get periodMonth;

  /// No description provided for @periodYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get periodYear;

  /// No description provided for @periodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get periodAll;

  /// No description provided for @entriesLabel.
  ///
  /// In en, this message translates to:
  /// **'entries'**
  String get entriesLabel;

  /// No description provided for @averageMood.
  ///
  /// In en, this message translates to:
  /// **'average mood'**
  String get averageMood;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get streakDays;

  /// No description provided for @biometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Mitsuri Diary'**
  String get biometricReason;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint / Face ID'**
  String get useBiometrics;

  /// No description provided for @biometricUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock with biometrics'**
  String get biometricUnlock;

  /// No description provided for @biometricUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or Face ID instead of the PIN'**
  String get biometricUnlockHint;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @dailyReminderAt.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String dailyReminderAt(String time);

  /// No description provided for @dailyReminderHint.
  ///
  /// In en, this message translates to:
  /// **'A nudge to write about your day'**
  String get dailyReminderHint;

  /// No description provided for @dailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get dailyReminderTime;

  /// No description provided for @dailyReminderNotifTitle.
  ///
  /// In en, this message translates to:
  /// **'💖 How was your day?'**
  String get dailyReminderNotifTitle;

  /// No description provided for @dailyReminderNotifBody.
  ///
  /// In en, this message translates to:
  /// **'Take a minute to write it down in Mitsuri Diary'**
  String get dailyReminderNotifBody;

  /// No description provided for @movedToTrash.
  ///
  /// In en, this message translates to:
  /// **'Entry moved to trash'**
  String get movedToTrash;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @trash.
  ///
  /// In en, this message translates to:
  /// **'Recently deleted'**
  String get trash;

  /// No description provided for @trashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted entries are kept for 30 days'**
  String get trashSubtitle;

  /// No description provided for @trashHint.
  ///
  /// In en, this message translates to:
  /// **'Entries here are deleted for good after 30 days.'**
  String get trashHint;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here — no deleted entries'**
  String get trashEmpty;

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'Deleted for good in {days} d'**
  String trashDaysLeft(int days);

  /// No description provided for @restoreEntry.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreEntry;

  /// No description provided for @entryRestored.
  ///
  /// In en, this message translates to:
  /// **'Entry restored'**
  String get entryRestored;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete forever'**
  String get deleteForever;

  /// No description provided for @deleteForeverQuestion.
  ///
  /// In en, this message translates to:
  /// **'This entry will be deleted for good. This can\'t be undone.'**
  String get deleteForeverQuestion;

  /// No description provided for @emptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get emptyTrash;

  /// No description provided for @emptyTrashQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete all {count} entries in the trash for good? This can\'t be undone.'**
  String emptyTrashQuestion(int count);

  /// No description provided for @draftRestored.
  ///
  /// In en, this message translates to:
  /// **'Unsaved draft restored'**
  String get draftRestored;

  /// No description provided for @discardDraft.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardDraft;

  /// No description provided for @dateInFuture.
  ///
  /// In en, this message translates to:
  /// **'⛔ This time hasn\'t come yet'**
  String get dateInFuture;

  /// No description provided for @newEntryForDay.
  ///
  /// In en, this message translates to:
  /// **'New entry for this day'**
  String get newEntryForDay;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ja', 'uk', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ja': return AppLocalizationsJa();
    case 'uk': return AppLocalizationsUk();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
