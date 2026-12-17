// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'ミツリ日記';

  @override
  String get homeTitle => 'ミツリ日記';

  @override
  String get emptyList => 'まだ何もありません… 😭';

  @override
  String get newEntry => '新しい記録';

  @override
  String get settings => '設定';

  @override
  String get about => 'アプリについて';

  @override
  String get theme => 'テーマ';

  @override
  String get language => '言語';

  @override
  String get lightTheme => 'ライト';

  @override
  String get darkTheme => 'ダーク';

  @override
  String get systemTheme => 'システムに合わせる';

  @override
  String get createTitleHint => 'タイトル';

  @override
  String get createContentHint => 'ここに思いを書いてください…';

  @override
  String get saveEntry => '保存';

  @override
  String get entrySaved => '保存しました';

  @override
  String get backupPasswordTitle => 'バックアップのパスワード';

  @override
  String get enterPassword => 'パスワードを入力';

  @override
  String get backupCreated => 'バックアップを作成しました！';

  @override
  String get backupError => 'バックアップエラー';

  @override
  String get invalidBackupFile => 'ファイルは .mitsu または .zip 形式である必要があります';

  @override
  String get backupRestored => 'バックアップを復元しました！';

  @override
  String get importError => 'インポートエラー';

  @override
  String get setPinTitle => 'PINの設定';

  @override
  String get enterPin => 'PINを入力';

  @override
  String get pinSaved => 'PINを保存しました！';

  @override
  String get removePinQuestion => 'PINを削除しますか？';

  @override
  String get removePinDescription => 'アプリの保護が無効になります。';

  @override
  String get pinRemoved => 'PINを削除しました。';

  @override
  String get clearAllTitle => '全てのノートを削除しますか？';

  @override
  String get clearAllWarning => 'この操作は元に戻せません。';

  @override
  String get allNotesDeleted => 'すべてのノートを削除しました。';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get delete => '削除';

  @override
  String get current => '現在';

  @override
  String get none => 'なし';

  @override
  String get enabled => '有効';

  @override
  String get setOrChangePin => 'PINの設定 / 変更';

  @override
  String get removePin => 'PINを削除';

  @override
  String get removeProtection => '保護を無効化';

  @override
  String get createBackup => 'バックアップを作成';

  @override
  String get zipOrMitsu => 'ZIP または .mitsu';

  @override
  String get restoreBackup => 'バックアップから復元';

  @override
  String get selectBackupFile => 'バックアップファイルを選択';

  @override
  String get changeLanguage => '言語を変更';

  @override
  String get aboutApp => 'ミツリ日記について';

  @override
  String get clearAllNotes => '全てのノートを削除';

  @override
  String get irreversibleAction => 'この操作は取り消せません';

  @override
  String get editEntry => '編集';

  @override
  String get createdAt => '作成日';

  @override
  String get updatedAt => '更新日';

  @override
  String get titleRequired => 'タイトルを入力してください';

  @override
  String get contentRequired => '内容を入力してください';

  @override
  String get saving => '保存中…';

  @override
  String get aboutDescription => '優しい雰囲気のアスフィニア世界を感じながら使う、個人用暗号化日記アプリ。';

  @override
  String get developer => '開発者';

  @override
  String get appVersion => 'アプリバージョン';

  @override
  String get luminRecords => 'ルミナリエントリー';

  @override
  String get pinTitle => 'PIN入力';

  @override
  String get pinLabel => 'PINコード';

  @override
  String get pinButton => '解除';

  @override
  String get wrongPin => 'PINが正しくありません';

  @override
  String get pinInvalid => 'PINは4〜6桁の数字にしてください';

  @override
  String pinLocked(int seconds) {
    return '試行回数が多すぎます。$seconds秒後に再試行してください';
  }

  @override
  String get all => 'すべて';

  @override
  String get pin => 'ピン留め';

  @override
  String get tags => 'タグ';

  @override
  String get mood => '気分';

  @override
  String get insertDate => '日付を挿入';

  @override
  String get reminder => 'リマインダー';

  @override
  String reminderAt(String date) {
    return 'リマインダー: $date';
  }

  @override
  String get removeReminder => 'リマインダーを削除';

  @override
  String get reminderInPast => '⛔ この時刻はすでに過ぎています';

  @override
  String get notificationsDenied => '通知がオフのため、リマインダーは表示されません';

  @override
  String get discardTitle => '変更を破棄しますか？';

  @override
  String get discardBody => '保存されていないテキストがあります。';

  @override
  String get exit => '終了';

  @override
  String get calendarTitle => '日記カレンダー';

  @override
  String get pickDay => '日付を選んでね 📅';

  @override
  String get saveBackupDialog => 'Mitsuri Diary のバックアップを保存';

  @override
  String get repeatPassword => 'パスワードを再入力';

  @override
  String get passwordsDontMatch => 'パスワードが一致しません';

  @override
  String get wrongBackupPassword => 'パスワードが違います';

  @override
  String get badBackupFile => 'ファイルが破損しているか、Mitsuriのバックアップではありません';

  @override
  String get storageRecovered => '日記データベースを開けませんでした。古いファイルは保管されています。バックアップから復元してください。';

  @override
  String get startupError => 'Mitsuri Diary を起動できませんでした';

  @override
  String get tagNameHint => 'タグ名';

  @override
  String get newTag => '新しいタグ';

  @override
  String get renameTag => 'タグ名を変更';

  @override
  String mergeTagsQuestion(String from, String to) {
    return 'タグ #$to はすでに存在します。#$from を統合しますか？';
  }

  @override
  String deleteTagQuestion(String tag, int count) {
    return 'タグ #$tag を削除しますか？$count 件のエントリーから外されます。エントリー自体は残ります。';
  }

  @override
  String get manageTags => 'タグ';

  @override
  String get manageTagsHint => 'タグの追加・名前変更・削除';

  @override
  String get noTags => 'タグはまだありません';

  @override
  String entriesCount(int count) {
    return 'エントリー: $count';
  }

  @override
  String get moodStats => '気分の統計';

  @override
  String get noEntriesForPeriod => 'この期間のエントリーはありません';

  @override
  String get moodTrend => '気分の推移';

  @override
  String get moodDistribution => '頻度';

  @override
  String get moodByTag => 'タグ別の気分';

  @override
  String get periodWeek => '週';

  @override
  String get periodMonth => '月';

  @override
  String get periodYear => '年';

  @override
  String get periodAll => 'すべて';

  @override
  String get entriesLabel => 'エントリー';

  @override
  String get averageMood => '平均の気分';

  @override
  String get streakDays => '連続日数';

  @override
  String get biometricReason => 'Mitsuri Diary のロックを解除';

  @override
  String get useBiometrics => '指紋 / Face ID を使う';

  @override
  String get biometricUnlock => '生体認証でロック解除';

  @override
  String get biometricUnlockHint => 'PINの代わりに指紋または Face ID';

  @override
  String get dailyReminder => '毎日のリマインダー';

  @override
  String dailyReminderAt(String time) {
    return '毎日 $time';
  }

  @override
  String get dailyReminderHint => '一日の出来事を書くようお知らせ';

  @override
  String get dailyReminderTime => 'リマインダーの時刻';

  @override
  String get dailyReminderNotifTitle => '💖 今日はどんな一日だった？';

  @override
  String get dailyReminderNotifBody => 'Mitsuri Diary に少し書き留めてみよう';

  @override
  String get movedToTrash => 'エントリーをゴミ箱に移動しました';

  @override
  String get undo => '元に戻す';

  @override
  String get trash => '最近削除した項目';

  @override
  String get trashSubtitle => '削除したエントリーは30日間保管されます';

  @override
  String get trashHint => 'ここにあるエントリーは30日後に完全に削除されます。';

  @override
  String get trashEmpty => '削除したエントリーはありません';

  @override
  String trashDaysLeft(int days) {
    return 'あと$days日で完全に削除';
  }

  @override
  String get restoreEntry => '復元';

  @override
  String get entryRestored => 'エントリーを復元しました';

  @override
  String get deleteForever => '完全に削除';

  @override
  String get deleteForeverQuestion => 'このエントリーは完全に削除されます。元に戻せません。';

  @override
  String get emptyTrash => 'ゴミ箱を空にする';

  @override
  String emptyTrashQuestion(int count) {
    return 'ゴミ箱のエントリー$count件をすべて完全に削除しますか？元に戻せません。';
  }

  @override
  String get draftRestored => '保存されていない下書きを復元しました';

  @override
  String get discardDraft => '破棄';

  @override
  String get dateInFuture => '⛔ まだその時刻になっていません';

  @override
  String get newEntryForDay => 'この日の新しいエントリー';
}
