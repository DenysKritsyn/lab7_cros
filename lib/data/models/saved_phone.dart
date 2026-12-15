import 'package:cloud_firestore/cloud_firestore.dart';

class SavedPhone {
  final String id;
  final String number;
  final String label;
  final DateTime? createdAt;

  const SavedPhone({
    required this.id,
    required this.number,
    required this.label,
    this.createdAt,
  });

  SavedPhone copyWith({
    String? id,
    String? number,
    String? label,
    DateTime? createdAt,
  }) {
    return SavedPhone(
      id: id ?? this.id,
      number: number ?? this.number,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'label': label,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
  };

  factory SavedPhone.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'] as String?;
    return SavedPhone(
      id: json['id'] as String? ?? '',
      number: json['number'] as String? ?? '',
      label: json['label'] as String? ?? '',
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'number': number,
    'label': label,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };

  factory SavedPhone.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final timestamp = data['createdAt'];
    return SavedPhone(
      id: doc.id,
      number: data['number'] as String? ?? '',
      label: data['label'] as String? ?? '',
      createdAt: timestamp is Timestamp ? timestamp.toDate() : null,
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
