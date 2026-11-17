class SavedPhone {
  final String id;
  final String number;
  final String label;

  const SavedPhone({
    required this.id,
    required this.number,
    required this.label,
  });

  SavedPhone copyWith({
    String? id,
    String? number,
    String? label,
  }) {
    return SavedPhone(
      id: id ?? this.id,
      number: number ?? this.number,
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'label': label,
  };

  factory SavedPhone.fromJson(Map<String, dynamic> json) {
    return SavedPhone(
      id: json['id'] as String? ?? '',
      number: json['number'] as String? ?? '',
      label: json['label'] as String? ?? '',
    );
  }

  static const List<SavedPhone> defaultPhones = [
    SavedPhone(
      id: 'phone_primary',
      number: '+380 67 312 48 90',
      label: 'Основний',
    ),
    SavedPhone(
      id: 'phone_work',
      number: '+380 93 805 16 42',
      label: 'Робочий',
    ),
  ];
}

