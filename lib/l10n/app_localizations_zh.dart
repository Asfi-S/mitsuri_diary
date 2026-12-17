// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Mitsuri日记';

  @override
  String get homeTitle => 'Mitsuri日记';

  @override
  String get emptyList => '这里还空空的呢 😭';

  @override
  String get newEntry => '新建记录';

  @override
  String get settings => '设置';

  @override
  String get about => '关于应用';

  @override
  String get theme => '主题';

  @override
  String get language => '语言';

  @override
  String get lightTheme => '浅色';

  @override
  String get darkTheme => '深色';

  @override
  String get systemTheme => '跟随系统';

  @override
  String get createTitleHint => '标题';

  @override
  String get createContentHint => '在这里写下你的思绪…';

  @override
  String get saveEntry => '保存';

  @override
  String get entrySaved => '已保存';

  @override
  String get backupPasswordTitle => '备份密码';

  @override
  String get enterPassword => '输入密码';

  @override
  String get backupCreated => '备份已创建！';

  @override
  String get backupError => '备份错误';

  @override
  String get invalidBackupFile => '文件必须为 .mitsu 或 .zip 格式';

  @override
  String get backupRestored => '备份已恢复！';

  @override
  String get importError => '导入错误';

  @override
  String get setPinTitle => '设置PIN码';

  @override
  String get enterPin => '输入PIN码';

  @override
  String get pinSaved => 'PIN已保存！';

  @override
  String get removePinQuestion => '移除PIN？';

  @override
  String get removePinDescription => '将关闭应用保护功能。';

  @override
  String get pinRemoved => 'PIN已移除。';

  @override
  String get clearAllTitle => '删除所有笔记？';

  @override
  String get clearAllWarning => '此操作不可撤销。';

  @override
  String get allNotesDeleted => '所有笔记已删除。';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get current => '当前';

  @override
  String get none => '无';

  @override
  String get enabled => '启用';

  @override
  String get setOrChangePin => '设置 / 修改PIN';

  @override
  String get removePin => '移除PIN';

  @override
  String get removeProtection => '关闭保护';

  @override
  String get createBackup => '创建备份';

  @override
  String get zipOrMitsu => 'ZIP 或 .mitsu';

  @override
  String get restoreBackup => '从备份恢复';

  @override
  String get selectBackupFile => '选择备份文件';

  @override
  String get changeLanguage => '更改语言';

  @override
  String get aboutApp => '关于Mitsuri日记';

  @override
  String get clearAllNotes => '删除全部笔记';

  @override
  String get irreversibleAction => '此操作无法恢复';

  @override
  String get editEntry => '编辑';

  @override
  String get createdAt => '创建时间';

  @override
  String get updatedAt => '更新时间';

  @override
  String get titleRequired => '请输入标题';

  @override
  String get contentRequired => '请输入内容';

  @override
  String get saving => '保存中…';

  @override
  String get aboutDescription => '一款具有柔和Asfinia氛围的私人加密日记。';

  @override
  String get developer => '开发者';

  @override
  String get appVersion => '应用版本';

  @override
  String get luminRecords => '你的光之记录';

  @override
  String get pinTitle => '输入PIN';

  @override
  String get pinLabel => 'PIN码';

  @override
  String get pinButton => '解锁';

  @override
  String get wrongPin => 'PIN不正确';

  @override
  String get pinInvalid => 'PIN 必须为 4–6 位数字';

  @override
  String pinLocked(int seconds) {
    return '尝试次数过多，请在 $seconds 秒后重试';
  }

  @override
  String get all => '全部';

  @override
  String get pin => '置顶';

  @override
  String get tags => '标签';

  @override
  String get mood => '心情';

  @override
  String get insertDate => '插入日期';

  @override
  String get reminder => '提醒';

  @override
  String reminderAt(String date) {
    return '提醒：$date';
  }

  @override
  String get removeReminder => '移除提醒';

  @override
  String get reminderInPast => '⛔ 该时间已过';

  @override
  String get notificationsDenied => '通知已关闭，提醒不会显示';

  @override
  String get discardTitle => '放弃更改？';

  @override
  String get discardBody => '你有未保存的内容。';

  @override
  String get exit => '退出';

  @override
  String get calendarTitle => '日记日历';

  @override
  String get pickDay => '选择一天 📅';

  @override
  String get saveBackupDialog => '保存 Mitsuri Diary 备份';

  @override
  String get repeatPassword => '再次输入密码';

  @override
  String get passwordsDontMatch => '两次密码不一致';

  @override
  String get wrongBackupPassword => '密码错误';

  @override
  String get badBackupFile => '文件已损坏或不是 Mitsuri 备份';

  @override
  String get storageRecovered => '无法打开日记数据库。旧文件已保留，请从备份恢复。';

  @override
  String get startupError => '无法启动 Mitsuri Diary';

  @override
  String get tagNameHint => '标签名称';

  @override
  String get newTag => '新标签';

  @override
  String get renameTag => '重命名标签';

  @override
  String mergeTagsQuestion(String from, String to) {
    return '标签 #$to 已存在。要把 #$from 合并进去吗？';
  }

  @override
  String deleteTagQuestion(String tag, int count) {
    return '删除标签 #$tag？它将从 $count 条日记中移除，日记本身会保留。';
  }

  @override
  String get manageTags => '标签';

  @override
  String get manageTagsHint => '添加、重命名或删除标签';

  @override
  String get noTags => '还没有标签';

  @override
  String entriesCount(int count) {
    return '日记：$count';
  }

  @override
  String get moodStats => '心情统计';

  @override
  String get noEntriesForPeriod => '该时间段没有日记';

  @override
  String get moodTrend => '心情变化';

  @override
  String get moodDistribution => '出现频率';

  @override
  String get moodByTag => '各标签的心情';

  @override
  String get periodWeek => '周';

  @override
  String get periodMonth => '月';

  @override
  String get periodYear => '年';

  @override
  String get periodAll => '全部';

  @override
  String get entriesLabel => '条日记';

  @override
  String get averageMood => '平均心情';

  @override
  String get streakDays => '连续天数';

  @override
  String get biometricReason => '解锁 Mitsuri Diary';

  @override
  String get useBiometrics => '使用指纹 / 面容 ID';

  @override
  String get biometricUnlock => '生物识别解锁';

  @override
  String get biometricUnlockHint => '用指纹或面容 ID 代替 PIN';

  @override
  String get dailyReminder => '每日提醒';

  @override
  String dailyReminderAt(String time) {
    return '每天 $time';
  }

  @override
  String get dailyReminderHint => '提醒你记录今天';

  @override
  String get dailyReminderTime => '提醒时间';

  @override
  String get dailyReminderNotifTitle => '💖 今天过得怎么样？';

  @override
  String get dailyReminderNotifBody => '花一分钟记在 Mitsuri Diary 里吧';

  @override
  String get movedToTrash => '日记已移到回收站';

  @override
  String get undo => '撤销';

  @override
  String get trash => '最近删除';

  @override
  String get trashSubtitle => '删除的日记保留 30 天';

  @override
  String get trashHint => '这里的日记将在 30 天后被永久删除。';

  @override
  String get trashEmpty => '这里是空的，没有已删除的日记';

  @override
  String trashDaysLeft(int days) {
    return '$days 天后永久删除';
  }

  @override
  String get restoreEntry => '恢复';

  @override
  String get entryRestored => '日记已恢复';

  @override
  String get deleteForever => '永久删除';

  @override
  String get deleteForeverQuestion => '这条日记将被永久删除，无法撤销。';

  @override
  String get emptyTrash => '清空回收站';

  @override
  String emptyTrashQuestion(int count) {
    return '永久删除回收站中的全部 $count 条日记？此操作无法撤销。';
  }

  @override
  String get draftRestored => '已恢复未保存的草稿';

  @override
  String get discardDraft => '丢弃';

  @override
  String get dateInFuture => '⛔ 这个时间还没到';

  @override
  String get newEntryForDay => '为这一天写日记';
}
