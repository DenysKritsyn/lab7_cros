import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment_status.dart';

class ShipmentStatusBadge extends StatelessWidget {
  final int statusCode;

  const ShipmentStatusBadge({super.key, required this.statusCode});

  @override
  Widget build(BuildContext context) {
    final visuals = ShipmentStatusVisuals.fromCode(statusCode);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: visuals.backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            visuals.icon,
            size: 15,
            color: visuals.textColor,
          ),
          const SizedBox(width: 6),
          Text(
            visuals.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: visuals.textColor,
            ),
          ),
        ],
      ),
    );
  }
}

