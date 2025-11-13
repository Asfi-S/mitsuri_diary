// lib/models/chronicle_rune.dart
class RuneOfMemory {
  final String idAstrum;     // унікальний ID
  final String temaAura;     // заголовок
  final String tekstSercya;  // текст
  final DateTime chasVytisku; // дата/час

  RuneOfMemory({
    required this.idAstrum,
    required this.temaAura,
    required this.tekstSercya,
    required this.chasVytisku,
  });

  Map<String, dynamic> toJson() => {
    'id': idAstrum,
    't': temaAura,
    'b': tekstSercya,
    'd': chasVytisku.toIso8601String(),
  };

  factory RuneOfMemory.fromJson(Map<String, dynamic> j) => RuneOfMemory(
    idAstrum: j['id'] as String,
    temaAura: (j['t'] as String?) ?? '',
    tekstSercya: (j['b'] as String?) ?? '',
    chasVytisku: DateTime.parse(j['d'] as String),
  );
}
