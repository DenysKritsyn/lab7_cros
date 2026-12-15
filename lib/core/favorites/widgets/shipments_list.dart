import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/favorites/widgets/shipment_card.dart';
import 'package:nova_poshta_mail_tracker/core/shipment_details/shipment_details_screen.dart';
import 'package:nova_poshta_mail_tracker/core/text_styles.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_main_button.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';

class ShipmentsList extends StatelessWidget {
  final List<Shipment> shipments;
  final bool isLoading;
  final Color mainColor;
  final VoidCallback onFindPressed;
  final Future<void> Function()? onRefresh;

  const ShipmentsList({
    super.key,
    required this.shipments,
    this.isLoading = false,
    required this.mainColor,
    required this.onFindPressed,
    this.onRefresh,
  });

  String _subtitleText(int count) {
    if (count == 0) {
      return 'Немає активних відправлень';
    }
    final mod10 = count % 10;
    final mod100 = count % 100;
    if (mod10 == 1 && mod100 != 11) {
      return '$count активне відправлення';
    }
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return '$count активні відправлення';
    }
    return '$count активних відправлень';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Мої відправлення',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitleText(shipments.length),
                      style: const FadeTextStyle(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              NovaMainButton(
                onPressed: onFindPressed,
                text: 'Знайти',
                fontSize: 13,
                icon: Icons.add,
                iconSize: 20,
                color: mainColor,
                width: null,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isLoading && shipments.isEmpty
                ? Center(child: CircularProgressIndicator(color: mainColor))
                : shipments.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Список «Вибране» порожній',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Натисніть «+ Знайти», щоб додати ТТН до відстеження.',
                          textAlign: TextAlign.center,
                          style: FadeTextStyle(),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: mainColor,
                    onRefresh: onRefresh ?? () async {},
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: shipments.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final shipment = shipments[index];
                        return ShipmentCard(
                          shipment: shipment,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                settings: const RouteSettings(
                                  name: 'shipment_details',
                                ),
                                builder: (_) => ShipmentDetailsScreen(
                                  shipmentId: shipment.id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
