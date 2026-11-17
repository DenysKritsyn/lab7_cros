import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/text_styles.dart';
import 'package:nova_poshta_mail_tracker/core/utils/validators.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_input.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_main_button.dart';

class PhoneEditorResult {
  final String number;
  final String label;

  const PhoneEditorResult({required this.number, required this.label});
}

class PhoneEditorDialog extends StatefulWidget {
  final String? initialNumber;
  final String? initialLabel;
  final Color mainColor;

  const PhoneEditorDialog({
    super.key,
    this.initialNumber,
    this.initialLabel,
    required this.mainColor,
  });

  static Future<PhoneEditorResult?> show(
    BuildContext context, {
    String? initialNumber,
    String? initialLabel,
    required Color mainColor,
  }) {
    return showDialog<PhoneEditorResult>(
      context: context,
      builder: (_) => PhoneEditorDialog(
        initialNumber: initialNumber,
        initialLabel: initialLabel,
        mainColor: mainColor,
      ),
    );
  }

  @override
  State<PhoneEditorDialog> createState() => _PhoneEditorDialogState();
}

class _PhoneEditorDialogState extends State<PhoneEditorDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _numberController;
  late final TextEditingController _labelController;

  @override
  void initState() {
    super.initState();
    _numberController = TextEditingController(text: widget.initialNumber ?? '');
    _labelController = TextEditingController(
      text: widget.initialLabel ?? 'Особистий',
    );
  }

  @override
  void dispose() {
    _numberController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      PhoneEditorResult(
        number: _numberController.text.trim(),
        label: _labelController.text.trim().isEmpty
            ? 'Особистий'
            : _labelController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialNumber != null;

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing
                    ? 'Редагувати номер телефону'
                    : 'Додати номер телефону',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Номер телефону', style: SemiBoldTextStyle()),
              const SizedBox(height: 6),
              NovaInput(
                controller: _numberController,
                placeholder: '+380 67 123 45 67',
                mainColor: widget.mainColor,
                keyboardType: TextInputType.phone,
                validator: Validators.phoneNumber,
              ),
              const SizedBox(height: 14),
              const Text('Підпис (напр. Основний, Робочий)', style: SemiBoldTextStyle()),
              const SizedBox(height: 6),
              NovaInput(
                controller: _labelController,
                placeholder: 'Основний',
                mainColor: widget.mainColor,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF111827),
                          side: const BorderSide(color: Color(0xFFDDE1E7)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Скасувати',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NovaMainButton(
                      onPressed: _handleSave,
                      text: 'Зберегти',
                      fontSize: 14,
                      height: 46,
                      color: widget.mainColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

