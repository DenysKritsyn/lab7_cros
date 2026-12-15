import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nova_poshta_mail_tracker/core/edit_note/edit_note_screen.dart';
import 'package:nova_poshta_mail_tracker/core/providers/shipments_provider.dart';
import 'package:nova_poshta_mail_tracker/core/shipment_details/widgets/delete_shipment_dialog.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/shipment_status_badge.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:provider/provider.dart';

class ShipmentDetailsScreen extends StatelessWidget {
  final String shipmentId;

  const ShipmentDetailsScreen({super.key, required this.shipmentId});

  static const Color applicationMainColor = Color(0xFFE22629);

  Future<void> _openEditNote(BuildContext context, Shipment shipment) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'edit_note'),
        builder: (_) => EditNoteScreen(shipment: shipment),
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    Shipment shipment,
  ) async {
    final confirmed = await DeleteShipmentDialog.show(
      context,
      ttn: shipment.ttn,
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<ShipmentsProvider>().removeFromFavorites(shipment.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Відправлення ${shipment.ttn} видалено з Вибраного'),
          backgroundColor: const Color(0xFF111827),
        ),
      );
    Navigator.of(context).pop();
  }

  void _copyTtn(BuildContext context, String ttn) {
    Clipboard.setData(ClipboardData(text: ttn));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Номер ТТН скопійовано в буфер обміну'),
          backgroundColor: Color(0xFF009B50),
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ShipmentsProvider>(
      builder: (context, provider, _) {
        final shipment = provider.getById(shipmentId);
        if (shipment == null) {
          return Scaffold(
            backgroundColor: const Color(0xFFF6F7F9),
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: const Text('Відправлення'),
            ),
            body: const Center(
              child: Text('Відправлення не знайдено'),
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF6F7F9),
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
            title: const Text(
              'Відправлення',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: applicationMainColor,
                ),
                color: Colors.white,
                surfaceTintColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  if (value == 'refresh') {
                    context.read<ShipmentsProvider>().refreshStatuses();
                  } else if (value == 'note') {
                    _openEditNote(context, shipment);
                  } else if (value == 'delete') {
                    _confirmAndDelete(context, shipment);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem<String>(
                    value: 'refresh',
                    child: Text('Оновити статус'),
                  ),
                  PopupMenuItem<String>(
                    value: 'note',
                    child: Text('Редагувати нотатку'),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Text(
                      'Видалити з Вибраного',
                      style: TextStyle(color: applicationMainColor),
                    ),
                  ),
                ],
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, thickness: 1, color: Color(0xFFDDE1E7)),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top TTN + Status + Arrival card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDDE1E7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'НОМЕР ТТН',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF8993A5),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    shipment.ttn,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _copyTtn(context, shipment.ttn),
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 18,
                                color: Color(0xFF6B7280),
                              ),
                              tooltip: 'Скопіювати ТТН',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ShipmentStatusBadge(statusCode: shipment.statusCode),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 2),
                                child: Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      shipment.expectedArrivalFull,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      shipment.destinationFull,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF4B5563),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Detailed shipment info (FR12: hide unavailable fields)
                  if (shipment.hasExtendedDetails) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDDE1E7)),
                      ),
                      child: Column(
                        children: [
                          if (shipment.deliveryCost.isNotEmpty)
                            _DetailInfoRow(
                              icon: Icons.receipt_long_outlined,
                              label: 'Вартість доставки',
                              value: shipment.deliveryCost,
                            ),
                          if (shipment.deliveryCost.isNotEmpty &&
                              (shipment.declaredValue.isNotEmpty ||
                                  shipment.recipientName.isNotEmpty ||
                                  shipment.weight.isNotEmpty))
                            const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          if (shipment.declaredValue.isNotEmpty)
                            _DetailInfoRow(
                              icon: Icons.verified_user_outlined,
                              label: 'Оголошена\nвартість',
                              value: shipment.declaredValue,
                            ),
                          if (shipment.declaredValue.isNotEmpty &&
                              (shipment.recipientName.isNotEmpty ||
                                  shipment.weight.isNotEmpty))
                            const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          if (shipment.recipientName.isNotEmpty)
                            _DetailInfoRow(
                              icon: Icons.person_outline_rounded,
                              label: 'Одержувач',
                              value: shipment.recipientName,
                            ),
                          if (shipment.recipientName.isNotEmpty &&
                              shipment.weight.isNotEmpty)
                            const Divider(height: 1, color: Color(0xFFF3F4F6)),
                          if (shipment.weight.isNotEmpty)
                            _DetailInfoRow(
                              icon: Icons.shopping_bag_outlined,
                              label: 'Вага',
                              value: shipment.weight,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Personal Note card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFDDE1E7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'НОТАТКА',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF6B7280),
                                letterSpacing: 0.4,
                              ),
                            ),
                            InkWell(
                              onTap: () => _openEditNote(context, shipment),
                              borderRadius: BorderRadius.circular(6),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 14,
                                      color: applicationMainColor,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Редагувати',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: applicationMainColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          shipment.note.isNotEmpty
                              ? shipment.note
                              : 'Нотатка відсутня. Натисніть «Редагувати», щоб додати власний коментар.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: shipment.note.isNotEmpty
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: shipment.note.isNotEmpty
                                ? const Color(0xFF111827)
                                : const Color(0xFF8993A5),
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Remove from Favorites button
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _confirmAndDelete(context, shipment),
                      style: TextButton.styleFrom(
                        foregroundColor: applicationMainColor,
                      ),
                      icon: const Icon(Icons.heart_broken_outlined, size: 18),
                      label: const Text(
                        'Видалити з Вибраного',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFF6F7F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 18,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7280),
                height: 1.25,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }
}

