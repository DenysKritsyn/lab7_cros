import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment_status.dart';

// DTO model for a single tracking item returned by Nova Poshta REST API.
class NovaPoshtaTrackingDocument {
  final String number;
  final int statusCode;
  final String status;
  final String citySender;
  final String cityRecipient;
  final String warehouseRecipient;
  final String warehouseRecipientAddress;
  final String scheduledDeliveryDate;
  final String actualDeliveryDate;
  final String recipientFullName;
  final String documentCost;
  final String announcedPrice;
  final String weight;

  const NovaPoshtaTrackingDocument({
    required this.number,
    required this.statusCode,
    required this.status,
    required this.citySender,
    required this.cityRecipient,
    required this.warehouseRecipient,
    required this.warehouseRecipientAddress,
    required this.scheduledDeliveryDate,
    required this.actualDeliveryDate,
    required this.recipientFullName,
    required this.documentCost,
    required this.announcedPrice,
    required this.weight,
  });

  // Nova Poshta returns StatusCode = 3 when the tracking number does not exist.
  bool get isFound => number.isNotEmpty && statusCode != 3;

  factory NovaPoshtaTrackingDocument.fromApiJson(Map<String, dynamic> json) {
    final parsedStatusCode =
        int.tryParse(json['StatusCode']?.toString() ?? '') ?? 3;

    final rawWeight = _pickFirstNonEmpty([
      json['FactualWeight'],
      json['DocumentWeight'],
      json['CalculatedWeight'],
    ]);

    return NovaPoshtaTrackingDocument(
      number: _asTrimmedString(json['Number']),
      statusCode: parsedStatusCode,
      status: _asTrimmedString(json['Status']),
      citySender: _asTrimmedString(json['CitySender']),
      cityRecipient: _asTrimmedString(json['CityRecipient']),
      warehouseRecipient: _asTrimmedString(json['WarehouseRecipient']),
      warehouseRecipientAddress: _asTrimmedString(
        json['WarehouseRecipientAddress'],
      ),
      scheduledDeliveryDate: _asTrimmedString(json['ScheduledDeliveryDate']),
      actualDeliveryDate: _asTrimmedString(json['ActualDeliveryDate']),
      recipientFullName: _pickFirstNonEmpty([
        json['RecipientFullName'],
        json['RecipientFullNameEW'],
      ]),
      documentCost: _asTrimmedString(json['DocumentCost']),
      announcedPrice: _asTrimmedString(json['AnnouncedPrice']),
      weight: rawWeight,
    );
  }

  Shipment toShipment({
    String? linkedPhone,
    String existingNote = '',
    String? existingId,
  }) {
    final cleanPhone = linkedPhone?.trim();
    final effectivePhone = (cleanPhone != null && cleanPhone.isNotEmpty)
        ? cleanPhone
        : null;
    final phoneKey =
        effectivePhone?.replaceAll(RegExp(r'[\s\-\(\)]'), '') ?? 'nophone';
    final statusLabel = status.isNotEmpty
        ? status
        : ShipmentStatusVisuals.fromCode(statusCode).label;

    final destinationParts = <String>[
      if (cityRecipient.isNotEmpty) cityRecipient,
      if (warehouseRecipient.isNotEmpty) warehouseRecipient,
    ];
    final destinationFull = warehouseRecipientAddress.isNotEmpty
        ? (cityRecipient.isNotEmpty
              ? '$cityRecipient, $warehouseRecipientAddress'
              : warehouseRecipientAddress)
        : (destinationParts.isNotEmpty
              ? destinationParts.join(', ')
              : 'Уточнюється');

    final deliveryDateText = actualDeliveryDate.isNotEmpty
        ? 'Отримано $actualDeliveryDate'
        : scheduledDeliveryDate.isNotEmpty
        ? 'Очікується $scheduledDeliveryDate'
        : statusLabel;

    final destinationShort = destinationParts.isNotEmpty
        ? destinationParts.join(', ')
        : destinationFull;

    final expectedDateShort = scheduledDeliveryDate.isNotEmpty
        ? '$destinationShort · $scheduledDeliveryDate'
        : actualDeliveryDate.isNotEmpty
        ? '$destinationShort · $actualDeliveryDate'
        : destinationShort;

    final shortRouteStatus = cityRecipient.isNotEmpty
        ? '$statusLabel ($cityRecipient)'
        : statusLabel;

    return Shipment(
      id: existingId ?? 'fav_${number}_$phoneKey',
      ttn: number,
      statusCode: statusCode,
      shortRouteStatus: shortRouteStatus,
      destinationShort: destinationShort,
      destinationFull: destinationFull,
      expectedDateShort: expectedDateShort,
      expectedArrivalFull: deliveryDateText,
      recipientName: recipientFullName,
      deliveryCost: _formatMoney(documentCost),
      declaredValue: _formatMoney(announcedPrice),
      weight: _formatWeight(weight),
      linkedPhone: effectivePhone,
      note: existingNote,
    );
  }

  static String _asTrimmedString(dynamic value) {
    if (value == null) return '';
    final str = value.toString().trim();
    if (str == '0' || str == '0.0' || str == '0.00') return '';
    return str;
  }

  static String _pickFirstNonEmpty(List<dynamic> candidates) {
    for (final candidate in candidates) {
      final str = _asTrimmedString(candidate);
      if (str.isNotEmpty) return str;
    }
    return '';
  }

  static String _formatMoney(String raw) {
    if (raw.isEmpty) return '';
    return raw.contains('₴') ? raw : '$raw ₴';
  }

  static String _formatWeight(String raw) {
    if (raw.isEmpty) return '';
    final formatted = raw.replaceAll('.', ',');
    return formatted.contains('кг') ? formatted : '$formatted кг';
  }
}

