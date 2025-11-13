class ChronicleRune {
  final String id;
  final String label;

  ChronicleRune({
    required this.id,
    required this.label,
  });

  Map<String, dynamic> toJson() => {
    "id": id,
    "label": label,
  };

  factory ChronicleRune.fromJson(Map<String, dynamic> json) {
    return ChronicleRune(
      id: json["id"],
      label: json["label"],
    );
  }
}
