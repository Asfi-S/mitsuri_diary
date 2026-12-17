import 'dart:async';

import 'package:flutter/material.dart';

// локалізації
import '../l10n/app_localizations.dart';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../data/draft_store.dart';
import '../utils/date_format.dart';

// 🆕 додаємо
import '../services/tag_store.dart';
import '../widgets/tag_name_dialog.dart';
import '../widgets/tag_selector.dart';
import '../widgets/mood_picker.dart';

// 🆕 🔔 інтеграція нагадувань
import '../services/notification_service.dart';

class EntryLumin extends StatefulWidget {
  final DiaryEntry? existing;

  /// Для нового запису: на який день він пишеться (з календаря). null — сьогодні.
  final DateTime? initialDate;

  const EntryLumin({super.key, this.existing, this.initialDate});

  @override
  State<EntryLumin> createState() => _EntryLuminState();
}

class _EntryLuminState extends State<EntryLumin> {
  final _form = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _textCtrl = TextEditingController();

  bool _saving = false;

  // Tags
  List<String> _selectedTags = [];

  // Mood
  int _mood = 3;

  // Pin
  bool _isPinned = false;

  // 🆕 Нагадування
  DateTime? _remindAt;

  // 📅 Дата запису (можна змінити — щоб написати про вчора)
  late DateTime _bornAt;

  // 📝 Автозбереження чернетки
  late final String _draftKey = widget.existing?.luminId ?? EntryDraft.newKey;
  Timer? _draftTimer;
  AppLifecycleListener? _lifecycle;
  String? _lastDraftSnapshot;
  bool _finished = false; // запис збережено або зміни відкинуто — чернетку не пишемо

  /// Збережений список тегів + теги з усіх записів
  List<String> get _allTags =>
      mergeTags(TagStore.available(AsfinMemory.getAll()), _selectedTags);

  Future<void> _addTag() async {
    final t = AppLocalizations.of(context)!;
    final raw = await showTagNameDialog(context, title: t.newTag);
    if (raw == null) return;
    final name = await TagStore.add(raw);
    if (name == null || !mounted) return;
    setState(() {
      if (!_selectedTags.contains(name)) _selectedTags = [..._selectedTags, name];
    });
  }

  @override
  void initState() {
    super.initState();

    if (widget.existing != null) {
      final raw = widget.existing!.chronicleText;
      final parts = raw.split('\n');

      _titleCtrl.text = parts.isNotEmpty ? parts.first.trim() : "";
      _textCtrl.text = parts.length > 1 ? parts.sublist(1).join("\n").trim() : "";

      _selectedTags = List<String>.from(widget.existing!.tags);
      _mood = widget.existing!.mood;
      _isPinned = widget.existing!.isPinned;

      if (widget.existing!.remindAt != null) {
        _remindAt = widget.existing!.remindAt;
      }
    }

    _bornAt = widget.existing?.bornAt ?? _initialBornAt();

    _initialSnapshot = _snapshot();
    _lastDraftSnapshot = _initialSnapshot;

    _restoreDraft();

    // Пишемо чернетку раз на 2 с, якщо щось змінилось, і одразу — коли застосунок іде у фон
    _draftTimer = Timer.periodic(const Duration(seconds: 2), (_) => _flushDraft());
    _lifecycle = AppLifecycleListener(onHide: _flushDraft, onInactive: _flushDraft);
  }

  DateTime _initialBornAt() {
    final now = DateTime.now();
    final day = widget.initialDate;
    if (day == null) return now;
    final picked = DateTime(day.year, day.month, day.day, now.hour, now.minute);
    return picked.isAfter(now) ? now : picked;
  }

  /// Якщо від минулого разу лишилась незбережена чернетка — відновлюємо її.
  void _restoreDraft() {
    final draft = DraftStore.load(_draftKey);
    if (draft == null) return;

    // Запис змінили пізніше за чернетку (наприклад, на іншому пристрої через бекап)
    final existing = widget.existing;
    if (existing != null && !draft.savedAt.isAfter(existing.tunedAt)) {
      DraftStore.delete(_draftKey);
      return;
    }

    _titleCtrl.text = draft.title;
    _textCtrl.text = draft.body;
    _selectedTags = List<String>.from(draft.tags);
    _mood = draft.mood;
    _isPinned = draft.isPinned;
    _remindAt = draft.remindAt;
    _bornAt = draft.bornAt;

    if (_snapshot() == _initialSnapshot) {
      DraftStore.delete(_draftKey);
      return;
    }
    _lastDraftSnapshot = _snapshot();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final t = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t.draftRestored),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(label: t.discardDraft, onPressed: _discardDraft),
      ));
    });
  }

  /// «Відкинути» відновлену чернетку — повертаємо форму до збереженого стану.
  void _discardDraft() {
    final e = widget.existing;
    final parts = e?.chronicleText.split('\n') ?? const <String>[];
    setState(() {
      _titleCtrl.text = parts.isNotEmpty ? parts.first.trim() : "";
      _textCtrl.text = parts.length > 1 ? parts.sublist(1).join("\n").trim() : "";
      _selectedTags = List<String>.from(e?.tags ?? const <String>[]);
      _mood = e?.mood ?? 3;
      _isPinned = e?.isPinned ?? false;
      _remindAt = e?.remindAt;
      _bornAt = e?.bornAt ?? _initialBornAt();
    });
    _lastDraftSnapshot = _snapshot();
    DraftStore.delete(_draftKey);
  }

  void _flushDraft() {
    if (_finished || !mounted) return;
    final snap = _snapshot();
    if (snap == _lastDraftSnapshot) return;
    _lastDraftSnapshot = snap;

    if (!_isDirty) {
      DraftStore.delete(_draftKey);
      return;
    }
    DraftStore.save(
      _draftKey,
      EntryDraft(
        title: _titleCtrl.text,
        body: _textCtrl.text,
        tags: List<String>.from(_selectedTags),
        mood: _mood,
        isPinned: _isPinned,
        remindAt: _remindAt,
        bornAt: _bornAt,
        savedAt: DateTime.now(),
      ),
    );
  }

  /// Чернетка більше не потрібна (збережено або відкинуто).
  Future<void> _finishDraft() async {
    _finished = true;
    _draftTimer?.cancel();
    await DraftStore.delete(_draftKey);
  }

  /// Знімок стану форми — щоб питати «скасувати зміни?» лише коли вони є.
  late final String _initialSnapshot;
  String _snapshot() => [
        _titleCtrl.text.trim(),
        _textCtrl.text.trim(),
        (List<String>.from(_selectedTags)..sort()).join(','),
        _mood,
        _isPinned,
        _remindAt?.toIso8601String(),
        _bornAt.toIso8601String(),
      ].join('\u0001');

  bool get _isDirty => _snapshot() != _initialSnapshot;

  @override
  void dispose() {
    _draftTimer?.cancel();
    _lifecycle?.dispose();
    _titleCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  Future<bool> _confirmExit() async {
    if (!_isDirty) {
      await _finishDraft();
      return true;
    }
    final t = AppLocalizations.of(context)!;

    final exit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.discardTitle),
        content: Text(t.discardBody),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(dialogContext,false), child: Text(t.cancel)),
          ElevatedButton(onPressed: ()=>Navigator.pop(dialogContext,true), child: Text(t.exit)),
        ],
      ),
    ) ?? false;
    if (exit) await _finishDraft();
    return exit;
  }

  /// Вибір дати запису: лише минуле або зараз.
  Future<void> _pickBornAt() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _bornAt.isAfter(now) ? now : _bornAt,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_bornAt),
    );
    if (time == null || !mounted) return;

    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (picked.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.dateInFuture)),
      );
      return;
    }
    setState(() => _bornAt = picked);
  }

  // SAVE
  Future<void> _save() async {
    if (_saving) return; // захист від подвійного тапу
    if (!_form.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final now = DateTime.now();
      final title = _titleCtrl.text.trim();
      final body = _textCtrl.text.trim();
      final combined = "$title\n$body";

      DiaryEntry entry;

      if (widget.existing == null) {
        entry = DiaryEntry(
          luminId: now.millisecondsSinceEpoch.toString(),
          chronicleText: combined,
          bornAt: _bornAt,
          tunedAt: now,
          tags: _selectedTags,
          mood: _mood,
          isPinned: _isPinned,
          remindAt: _remindAt,
        );
      } else {
        entry = widget.existing!.copyWith(
          chronicleText: combined,
          bornAt: _bornAt,
          tunedAt: now,
          tags: _selectedTags,
          mood: _mood,
          isPinned: _isPinned,
          remindAt: _remindAt,
          clearRemind: _remindAt == null,
        );
      }

      // 💾 Спершу зберігаємо запис — помилка нагадування не повинна його губити
      await AsfinMemory.save(entry);
      await _finishDraft();

      // 🔔 Перевстановлюємо нагадування (стара версія скасовується, null = прибрати)
      await scheduleReminder(entry);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${AppLocalizations.of(context)!.entrySaved} ✓")),
      );

      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _insertDate() {
    final ts = AsfinDate.format(DateTime.now());
    final insert = "\n[$ts] ";
    final text = _textCtrl.text;
    final sel = _textCtrl.selection;

    // Якщо курсора в полі немає (selection = -1) — вставляємо в кінець
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;

    _textCtrl.value = TextEditingValue(
      text: text.replaceRange(start, end, insert),
      selection: TextSelection.collapsed(offset: start + insert.length),
    );
  }

  Future<void> _pickReminder() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initial = (_remindAt != null && _remindAt!.isAfter(now)) ? _remindAt! : now;

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(now.year + 10),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    // Скасували вибір часу — скасовуємо весь вибір (а не ставимо 00:00)
    if (time == null || !mounted) return;

    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);

    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);

    if (!picked.isAfter(DateTime.now())) {
      messenger.showSnackBar(SnackBar(content: Text(t.reminderInPast)));
      return;
    }

    setState(() => _remindAt = picked);

    // Дозвіл питаємо саме тут — у момент, коли зрозуміло, навіщо він
    final allowed = await ensureNotificationPermission();
    if (!allowed) {
      messenger.showSnackBar(SnackBar(content: Text(t.notificationsDenied)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isEditing = widget.existing != null;

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return; // програмний pop після збереження
        final navigator = Navigator.of(context);
        if (await _confirmExit()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? t.editEntry : t.newEntry),
          actions: [

            if (isEditing)
              IconButton(
                icon: Icon(
                  _isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: Colors.amber,
                ),
                tooltip: t.pin,
                // лише перемикаємо — зберігається разом із записом, текст не губиться
                onPressed: () => setState(() => _isPinned = !_isPinned),
              ),

            IconButton(
              icon: const Icon(Icons.calendar_month),
              tooltip: t.reminder,
              onPressed: _pickReminder,
            ),

            IconButton(
              icon: const Icon(Icons.event),
              tooltip: t.insertDate,
              onPressed: _insertDate,
            ),

            IconButton(
              icon: const Icon(Icons.save_alt_rounded),
              tooltip: t.saveEntry,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),

        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [

                        // 📅 Дата запису — натисни, щоб змінити (наприклад, написати про вчора)
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _pickBornAt,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.event_note, size: 16, color: Colors.pinkAccent),
                                const SizedBox(width: 6),
                                Text(AsfinDate.format(_bornAt),
                                    style: const TextStyle(fontSize: 13, color: Colors.pinkAccent)),
                                const SizedBox(width: 4),
                                Icon(Icons.edit, size: 14, color: Colors.pinkAccent.withValues(alpha: .7)),
                              ],
                            ),
                          ),
                        ),
                        if (isEditing && widget.existing!.tunedAt != widget.existing!.bornAt)
                          Text("${t.updatedAt}: ${AsfinDate.format(widget.existing!.tunedAt)}",
                              style: const TextStyle(fontSize:12,color:Colors.grey)),
                        const SizedBox(height:10),

                        Form(
                          key:_form,
                          child: Column(
                            children: [

                              TextFormField(
                                controller:_titleCtrl,
                                decoration:InputDecoration(labelText:t.createTitleHint),
                                validator:(v)=>v!.trim().isEmpty?t.titleRequired:null,
                              ),

                              const SizedBox(height:12),

                              TextFormField(
                                controller:_textCtrl,
                                maxLines: null,
                                minLines: 8,
                                decoration:InputDecoration(
                                  labelText:t.createContentHint,
                                  alignLabelWithHint:true,
                                ),
                                validator:(v)=>v!.trim().isEmpty?t.contentRequired:null,
                              ),

                              const SizedBox(height:14),

                              Align(
                                  alignment:Alignment.centerLeft,
                                  child:Text(t.tags,style:const TextStyle(fontWeight:FontWeight.w600))
                              ),
                              const SizedBox(height:8),

                              TagSelector(
                                allTags:_allTags,
                                selected:_selectedTags,
                                onChanged:(v)=>setState(()=>_selectedTags=v),
                                onAdd:_addTag,
                                addTooltip:t.newTag,
                              ),

                              const SizedBox(height:18),

                              Align(
                                  alignment:Alignment.centerLeft,
                                  child:Text(t.mood,style:const TextStyle(fontWeight:FontWeight.w600))
                              ),
                              const SizedBox(height:8),

                              MoodPicker(mood:_mood,onChanged:(m)=>setState(()=>_mood=m)),

                              if (_remindAt != null)
                                Padding(
                                  padding: const EdgeInsets.only(top:10,bottom:4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "🔔 ${t.reminderAt(AsfinDate.format(_remindAt!))}",
                                        style: const TextStyle(color:Colors.pinkAccent,fontSize:13),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close, size: 16, color: Colors.pinkAccent),
                                        tooltip: t.removeReminder,
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => setState(() => _remindAt = null),
                                      ),
                                    ],
                                  ),
                                ),

                              const SizedBox(height:22),

                              SizedBox(
                                width:double.infinity,
                                child:ElevatedButton(
                                  onPressed:_saving?null:_save,
                                  child:Text(_saving?t.saving:t.saveEntry),
                                ),
                              ),

                              const SizedBox(height:30),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
