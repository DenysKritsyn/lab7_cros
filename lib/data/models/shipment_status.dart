import 'package:flutter/material.dart';

/// Shipment statuses defined in Appendix A (Додаток "А") of Lab 2 specification.
enum ShipmentStatusType {
  pendingDispatch, // 1 — Очікує відправлення
  deleted, // 2 — Видалено
  notFound, // 3 — Не знайдено
  inSenderCity, // 4, 41 — У місті відправника
  inTransit, // 5, 101 — В дорозі
  inRecipientCity, // 6 — У місті одержувача
  readyForPickup, // 7, 8 — Готово до видачі
  received, // 9, 10, 11 — Отримано
  refused, // 102, 103, 108 — Відмова
  forwarded, // 104 — Переадресація
  storageStopped, // 105 — Припинено зберігання
  newTtnCreated, // 106 — Створено нову ТТН
  customs, // 14 — Митниця
}

class ShipmentStatusVisuals {
  final String label;
  final Color textColor;
  final Color backgroundColor;
  final IconData icon;

  const ShipmentStatusVisuals({
    required this.label,
    required this.textColor,
    required this.backgroundColor,
    required this.icon,
  });

  static ShipmentStatusVisuals fromCode(int statusCode) {
    switch (statusCode) {
      case 1:
        return const ShipmentStatusVisuals(
          label: 'Очікує відправлення',
          textColor: Color(0xFFD97706),
          backgroundColor: Color(0xFFFEF3C7),
          icon: Icons.schedule_rounded,
        );
      case 2:
        return const ShipmentStatusVisuals(
          label: 'Видалено',
          textColor: Color(0xFF6B7280),
          backgroundColor: Color(0xFFF3F4F6),
          icon: Icons.delete_outline_rounded,
        );
      case 3:
        return const ShipmentStatusVisuals(
          label: 'Не знайдено',
          textColor: Color(0xFFDC2626),
          backgroundColor: Color(0xFFFEE2E2),
          icon: Icons.help_outline_rounded,
        );
      case 4:
      case 41:
        return const ShipmentStatusVisuals(
          label: 'У місті відправника',
          textColor: Color(0xFF2563EB),
          backgroundColor: Color(0xFFEFF6FF),
          icon: Icons.location_city_rounded,
        );
      case 5:
      case 101:
        return const ShipmentStatusVisuals(
          label: 'В дорозі',
          textColor: Color(0xFF2563EB),
          backgroundColor: Color(0xFFEFF6FF),
          icon: Icons.local_shipping_outlined,
        );
      case 6:
        return const ShipmentStatusVisuals(
          label: 'У місті одержувача',
          textColor: Color(0xFF2563EB),
          backgroundColor: Color(0xFFEFF6FF),
          icon: Icons.place_outlined,
        );
      case 7:
      case 8:
        return const ShipmentStatusVisuals(
          label: 'Готово до видачі',
          textColor: Color(0xFF059669),
          backgroundColor: Color(0xFFECFDF5),
          icon: Icons.check_circle_outline_rounded,
        );
      case 9:
      case 10:
      case 11:
        return const ShipmentStatusVisuals(
          label: 'Отримано',
          textColor: Color(0xFF059669),
          backgroundColor: Color(0xFFECFDF5),
          icon: Icons.task_alt_rounded,
        );
      case 102:
      case 103:
      case 108:
        return const ShipmentStatusVisuals(
          label: 'Відмова',
          textColor: Color(0xFFDC2626),
          backgroundColor: Color(0xFFFEE2E2),
          icon: Icons.cancel_outlined,
        );
      case 104:
        return const ShipmentStatusVisuals(
          label: 'Переадресація',
          textColor: Color(0xFF7C3AED),
          backgroundColor: Color(0xFFF3E8FF),
          icon: Icons.alt_route_rounded,
        );
      case 105:
        return const ShipmentStatusVisuals(
          label: 'Припинено зберігання',
          textColor: Color(0xFFDC2626),
          backgroundColor: Color(0xFFFEE2E2),
          icon: Icons.warning_amber_rounded,
        );
      case 106:
        return const ShipmentStatusVisuals(
          label: 'Створено нову ТТН',
          textColor: Color(0xFF2563EB),
          backgroundColor: Color(0xFFEFF6FF),
          icon: Icons.library_add_outlined,
        );
      case 14:
        return const ShipmentStatusVisuals(
          label: 'Митниця',
          textColor: Color(0xFFD97706),
          backgroundColor: Color(0xFFFEF3C7),
          icon: Icons.gavel_rounded,
        );
      default:
        return const ShipmentStatusVisuals(
          label: 'В дорозі',
          textColor: Color(0xFF2563EB),
          backgroundColor: Color(0xFFEFF6FF),
          icon: Icons.local_shipping_outlined,
        );
    }
  }
}
