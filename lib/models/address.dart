class Address {
  const Address({
    required this.id,
    required this.label,
    required this.lines,
    this.isDefault = false,
  });

  final String id; // "home", "work", or generated
  final String label; // Home / Work / custom
  final String lines; // "Plot 14 Bukoto St, Ntinda, near Total Station"
  final bool isDefault;

  /// Short first line for recap rows, e.g. "Home, Plot 14 Bukoto St".
  String get shortLine {
    final first = lines.split(',').first.trim();
    return '$label, $first';
  }

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json['id'] as String,
    label: json['label'] as String,
    lines: json['lines'] as String,
    isDefault: json['isDefault'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'lines': lines,
    'isDefault': isDefault,
  };
}
