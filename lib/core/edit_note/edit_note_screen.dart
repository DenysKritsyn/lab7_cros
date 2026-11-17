import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/providers/shipments_provider.dart';
import 'package:nova_poshta_mail_tracker/core/text_styles.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_main_button.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:provider/provider.dart';

class EditNoteScreen extends StatefulWidget {
  final Shipment shipment;

  const EditNoteScreen({super.key, required this.shipment});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  static const Color applicationMainColor = Color(0xFFE22629);
  static const int _maxNoteLength = 120;

  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.shipment.note);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveNote() async {
    FocusScope.of(context).unfocus();
    await context.read<ShipmentsProvider>().updateNote(
      shipmentId: widget.shipment.id,
      note: _noteController.text,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Особисту нотатку збережено!'),
          backgroundColor: Color(0xFF009B50),
        ),
      );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final currentLength = _noteController.text.length;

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
          'Особиста нотатка',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF111827),
          ),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1, color: Color(0xFFDDE1E7)),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Shipment summary header card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDE1E7)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.inventory_2_outlined,
                        color: Color(0xFF2563EB),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.shipment.ttn,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.shipment.shortRouteStatus,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text('Нотатка', style: SemiBoldTextStyle()),
              const SizedBox(height: 8),

              TextField(
                controller: _noteController,
                maxLines: 4,
                maxLength: _maxNoteLength,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF111827),
                  height: 1.4,
                ),
                decoration: InputDecoration(
                  hintText: 'Додайте власну нотатку до відправлення...',
                  hintStyle: const FadeTextStyle(),
                  counterText: '',
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: Color(0xFFDDE1E7),
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: applicationMainColor,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$currentLength із $_maxNoteLength символів',
                style: const SmallFadeTextStyle(),
              ),

              const Spacer(),

              NovaMainButton(
                onPressed: _handleSaveNote,
                text: 'Зберегти нотатку',
                fontSize: 16,
                icon: Icons.check_rounded,
                iconSize: 20,
                height: 52,
                color: applicationMainColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

