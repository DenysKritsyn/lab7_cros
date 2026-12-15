import 'package:flutter_test/flutter_test.dart';
import 'package:nova_poshta_mail_tracker/data/models/nova_poshta_tracking_document.dart';

void main() {
  group('NovaPoshtaTrackingDocument', () {
    test('parses valid API response and maps to Shipment', () {
      final doc = NovaPoshtaTrackingDocument.fromApiJson({
        'Number': '20451001234567',
        'StatusCode': '5',
        'Status': 'Прямує до міста одержувача',
        'CitySender': 'Київ',
        'CityRecipient': 'Львів',
        'WarehouseRecipient': 'Відділення №15',
        'WarehouseRecipientAddress': 'вул. Городоцька, 120',
        'ScheduledDeliveryDate': '30-09-2026 13:45:00',
        'ActualDeliveryDate': '',
        'RecipientFullName': 'Олена Мельник',
        'DocumentCost': '120',
        'AnnouncedPrice': '2400',
        'FactualWeight': '2.4',
      });

      expect(doc.isFound, isTrue);

      final shipment = doc.toShipment(
        linkedPhone: '+380 67 312 48 90',
        existingNote: 'Подарунок',
      );
      expect(shipment.ttn, '20451001234567');
      expect(shipment.statusCode, 5);
      expect(shipment.deliveryCost, '120 ₴');
      expect(shipment.declaredValue, '2400 ₴');
      expect(shipment.weight, '2,4 кг');
      expect(shipment.recipientName, 'Олена Мельник');
      expect(shipment.note, 'Подарунок');
      expect(shipment.hasExtendedDetails, isTrue);
    });

    test('treats StatusCode 3 as not found', () {
      final doc = NovaPoshtaTrackingDocument.fromApiJson({
        'Number': '20450000000000',
        'StatusCode': '3',
        'Status': 'Номер не знайдено',
      });

      expect(doc.isFound, isFalse);
    });
  });
}

