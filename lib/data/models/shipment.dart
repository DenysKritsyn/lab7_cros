import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment_status.dart';

class Shipment {
  final String id;
  final String ttn;
  final int statusCode;
  final String shortRouteStatus;
  final String destinationShort;
  final String destinationFull;
  final String expectedDateShort;
  final String expectedArrivalFull;
  final String recipientName;
  final String deliveryCost;
  final String declaredValue;
  final String weight;
  final String? linkedPhone;
  final String note;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Shipment({
    required this.id,
    required this.ttn,
    required this.statusCode,
    required this.shortRouteStatus,
    required this.destinationShort,
    required this.destinationFull,
    required this.expectedDateShort,
    required this.expectedArrivalFull,
    required this.recipientName,
    required this.deliveryCost,
    required this.declaredValue,
    required this.weight,
    this.linkedPhone,
    this.note = '',
    this.createdAt,
    this.updatedAt,
  });

  ShipmentStatusVisuals get statusVisuals =>
      ShipmentStatusVisuals.fromCode(statusCode);

  bool get hasPhoneAccess =>
      linkedPhone != null && linkedPhone!.trim().isNotEmpty;

  bool get hasExtendedDetails =>
      hasPhoneAccess &&
      (recipientName.trim().isNotEmpty ||
          deliveryCost.trim().isNotEmpty ||
          declaredValue.trim().isNotEmpty ||
          weight.trim().isNotEmpty);

  Shipment copyWith({
    String? id,
    String? ttn,
    int? statusCode,
    String? shortRouteStatus,
    String? destinationShort,
    String? destinationFull,
    String? expectedDateShort,
    String? expectedArrivalFull,
    String? recipientName,
    String? deliveryCost,
    String? declaredValue,
    String? weight,
    String? linkedPhone,
    bool clearLinkedPhone = false,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shipment(
      id: id ?? this.id,
      ttn: ttn ?? this.ttn,
      statusCode: statusCode ?? this.statusCode,
      shortRouteStatus: shortRouteStatus ?? this.shortRouteStatus,
      destinationShort: destinationShort ?? this.destinationShort,
      destinationFull: destinationFull ?? this.destinationFull,
      expectedDateShort: expectedDateShort ?? this.expectedDateShort,
      expectedArrivalFull: expectedArrivalFull ?? this.expectedArrivalFull,
      recipientName: recipientName ?? this.recipientName,
      deliveryCost: deliveryCost ?? this.deliveryCost,
      declaredValue: declaredValue ?? this.declaredValue,
      weight: weight ?? this.weight,
      linkedPhone: clearLinkedPhone ? null : (linkedPhone ?? this.linkedPhone),
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'ttn': ttn,
    'statusCode': statusCode,
    'shortRouteStatus': shortRouteStatus,
    'destinationShort': destinationShort,
    'destinationFull': destinationFull,
    'expectedDateShort': expectedDateShort,
    'expectedArrivalFull': expectedArrivalFull,
    'recipientName': recipientName,
    'deliveryCost': deliveryCost,
    'declaredValue': declaredValue,
    'weight': weight,
    'linkedPhone': linkedPhone,
    'note': note,
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
  };

  factory Shipment.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = json['createdAt'] as String?;
    final rawUpdatedAt = json['updatedAt'] as String?;
    return Shipment(
      id: json['id'] as String? ?? '',
      ttn: json['ttn'] as String? ?? '',
      statusCode: json['statusCode'] as int? ?? 5,
      shortRouteStatus: json['shortRouteStatus'] as String? ?? '',
      destinationShort: json['destinationShort'] as String? ?? '',
      destinationFull: json['destinationFull'] as String? ?? '',
      expectedDateShort: json['expectedDateShort'] as String? ?? '',
      expectedArrivalFull: json['expectedArrivalFull'] as String? ?? '',
      recipientName: json['recipientName'] as String? ?? '',
      deliveryCost: json['deliveryCost'] as String? ?? '',
      declaredValue: json['declaredValue'] as String? ?? '',
      weight: json['weight'] as String? ?? '',
      linkedPhone: json['linkedPhone'] as String?,
      note: json['note'] as String? ?? '',
      createdAt: rawCreatedAt != null ? DateTime.tryParse(rawCreatedAt) : null,
      updatedAt: rawUpdatedAt != null ? DateTime.tryParse(rawUpdatedAt) : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'ttn': ttn,
    'statusCode': statusCode,
    'shortRouteStatus': shortRouteStatus,
    'destinationShort': destinationShort,
    'destinationFull': destinationFull,
    'expectedDateShort': expectedDateShort,
    'expectedArrivalFull': expectedArrivalFull,
    'recipientName': recipientName,
    'deliveryCost': deliveryCost,
    'declaredValue': declaredValue,
    'weight': weight,
    'linkedPhone': linkedPhone,
    'note': note,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory Shipment.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdTs = data['createdAt'];
    final updatedTs = data['updatedAt'];
    final rawStatusCode = data['statusCode'];
    final parsedStatusCode = rawStatusCode is int
        ? rawStatusCode
        : int.tryParse(rawStatusCode?.toString() ?? '') ?? 5;

    return Shipment(
      id: doc.id,
      ttn: data['ttn'] as String? ?? '',
      statusCode: parsedStatusCode,
      shortRouteStatus: data['shortRouteStatus'] as String? ?? '',
      destinationShort: data['destinationShort'] as String? ?? '',
      destinationFull: data['destinationFull'] as String? ?? '',
      expectedDateShort: data['expectedDateShort'] as String? ?? '',
      expectedArrivalFull: data['expectedArrivalFull'] as String? ?? '',
      recipientName: data['recipientName'] as String? ?? '',
      deliveryCost: data['deliveryCost'] as String? ?? '',
      declaredValue: data['declaredValue'] as String? ?? '',
      weight: data['weight'] as String? ?? '',
      linkedPhone: data['linkedPhone'] as String?,
      note: data['note'] as String? ?? '',
      createdAt: createdTs is Timestamp ? createdTs.toDate() : null,
      updatedAt: updatedTs is Timestamp ? updatedTs.toDate() : null,
    );
  }

  // Initial favorite shipments used for first-time seeding or demo fallback.
  static const List<Shipment> defaultFavoriteShipments = [
    Shipment(
      id: 'fav_20451001234567_+380673124890',
      ttn: '20451001234567',
      statusCode: 5, // В дорозі
      shortRouteStatus: 'В дорозі до Львова',
      destinationShort: 'Львів, відділення №15 · очікується 30 вер.',
      destinationFull: 'Львів, відділення №15, вул. Городоцька, 120',
      expectedDateShort: 'Львів, відділення №15 · очікується 30.09.26',
      expectedArrivalFull: 'Очікується 30.09.26 о 13:45',
      recipientName: 'Олена Мельник',
      deliveryCost: '120 ₴',
      declaredValue: '2 400 ₴',
      weight: '2,4 кг',
      linkedPhone: '+380 67 312 48 90',
      note: 'Подарунок для мами — забрати до п’ятниці.',
    ),
    Shipment(
      id: 'fav_59001122334455_+380673124890',
      ttn: '59001122334455',
      statusCode: 7, // Готово до видачі
      shortRouteStatus: 'Прибуло до Києва',
      destinationShort: 'Київ, поштомат №7045 · до 2 жовт.',
      destinationFull: 'Київ, поштомат №7045, вул. Хрещатик, 22',
      expectedDateShort: 'Київ, поштомат №7045 · зберігання до 02.10.26',
      expectedArrivalFull: 'Зберігається до 02.10.26 о 23:59',
      recipientName: 'Олена Мельник',
      deliveryCost: '80 ₴',
      declaredValue: '850 ₴',
      weight: '0,5 кг',
      linkedPhone: '+380 67 312 48 90',
      note: 'Документи з офісу',
    ),
  ];

  // Demo fallback catalog when a test TTN is not active in live Nova Poshta API.
  static const List<Shipment> hardcodedCatalog = [
    Shipment(
      id: 'cat_20451001234567',
      ttn: '20451001234567',
      statusCode: 5, // В дорозі
      shortRouteStatus: 'В дорозі до Львова',
      destinationShort: 'Львів, відділення №15 · очікується 30 вер.',
      destinationFull: 'Львів, відділення №15, вул. Городоцька, 120',
      expectedDateShort: 'Львів, відділення №15 · очікується 30.09.26',
      expectedArrivalFull: 'Очікується 30.09.26 о 13:45',
      recipientName: 'Олена Мельник',
      deliveryCost: '120 ₴',
      declaredValue: '2 400 ₴',
      weight: '2,4 кг',
    ),
    Shipment(
      id: 'cat_59001122334455',
      ttn: '59001122334455',
      statusCode: 7, // Готово до видачі
      shortRouteStatus: 'Прибуло до Києва',
      destinationShort: 'Київ, поштомат №7045 · до 2 жовт.',
      destinationFull: 'Київ, поштомат №7045, вул. Хрещатик, 22',
      expectedDateShort: 'Київ, поштомат №7045 · зберігання до 02.10.26',
      expectedArrivalFull: 'Зберігається до 02.10.26 о 23:59',
      recipientName: 'Олена Мельник',
      deliveryCost: '80 ₴',
      declaredValue: '850 ₴',
      weight: '0,5 кг',
    ),
    Shipment(
      id: 'cat_20451009876543',
      ttn: '20451009876543',
      statusCode: 6, // У місті одержувача
      shortRouteStatus: 'У місті одержувача (Львів)',
      destinationShort: 'Львів, відділення №4 · сьогодні о 18:00',
      destinationFull: 'Львів, відділення №4, просп. Свободи, 35',
      expectedDateShort: 'Львів, відділення №4 · очікується сьогодні',
      expectedArrivalFull: 'Очікується 29.09.26 о 18:00',
      recipientName: 'Олена Мельник',
      deliveryCost: '95 ₴',
      declaredValue: '3 100 ₴',
      weight: '1,8 кг',
    ),
    Shipment(
      id: 'cat_20450011223344',
      ttn: '20450011223344',
      statusCode: 1, // Очікує відправлення
      shortRouteStatus: 'Очікує відправлення з Одеси',
      destinationShort: 'Львів, відділення №12 · очікується 3 жовт.',
      destinationFull: 'Львів, відділення №12, вул. Стрийська, 45',
      expectedDateShort: 'Львів, відділення №12 · очікується 03.10.26',
      expectedArrivalFull: 'Очікується 03.10.26 о 15:00',
      recipientName: 'Олена Мельник',
      deliveryCost: '140 ₴',
      declaredValue: '5 600 ₴',
      weight: '4,2 кг',
    ),
    Shipment(
      id: 'cat_20459988776655',
      ttn: '20459988776655',
      statusCode: 9, // Отримано
      shortRouteStatus: 'Відправлення отримано',
      destinationShort: 'Львів, відділення №15 · 25 вер.',
      destinationFull: 'Львів, відділення №15, вул. Городоцька, 120',
      expectedDateShort: 'Львів, відділення №15 · отримано 25.09.26',
      expectedArrivalFull: 'Отримано 25.09.26 о 16:20',
      recipientName: 'Олена Мельник',
      deliveryCost: '70 ₴',
      declaredValue: '1 200 ₴',
      weight: '1,0 кг',
    ),
  ];
}
