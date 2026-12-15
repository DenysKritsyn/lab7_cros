import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/favorites/favorites_screen.dart';
import 'package:nova_poshta_mail_tracker/core/providers/shipments_provider.dart';
import 'package:nova_poshta_mail_tracker/core/providers/user_profile_provider.dart';
import 'package:nova_poshta_mail_tracker/core/text_styles.dart';
import 'package:nova_poshta_mail_tracker/core/utils/validators.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/account_bottom_navigation.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_input.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_main_button.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/shipment_status_badge.dart';
import 'package:nova_poshta_mail_tracker/data/api/nova_poshta_api_repository.dart';
import 'package:nova_poshta_mail_tracker/data/models/shipment.dart';
import 'package:provider/provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color applicationMainColor = Color(0xFFE22629);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _ttnController = TextEditingController();
  final TextEditingController _manualPhoneController = TextEditingController();

  String? _selectedPhone;
  bool _showManualPhoneInput = false;
  bool _isSearching = false;
  bool _isAdding = false;
  Shipment? _foundShipment;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final phones = context.read<UserProfileProvider>().savedPhones;
      if (phones.isNotEmpty) {
        setState(() {
          _selectedPhone = phones.first.number;
        });
      }
    });
  }

  @override
  void dispose() {
    _ttnController.dispose();
    _manualPhoneController.dispose();
    super.dispose();
  }

  String? get _effectivePhone {
    if (_showManualPhoneInput) {
      final manual = _manualPhoneController.text.trim();
      return manual.isNotEmpty ? manual : null;
    }
    return _selectedPhone;
  }

  Future<void> _handleSearch() async {
    if (_isSearching) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final shipmentsProvider = context.read<ShipmentsProvider>();
      final result = await shipmentsProvider.searchByTtn(
        ttn: _ttnController.text,
        phoneNumber: _effectivePhone,
      );

      if (!mounted) return;
      setState(() {
        _foundShipment = result;
      });

      if (result == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Відправлення за вказаним номером ТТН не знайдено. '
                'Введіть активну ТТН Нової пошти або тестові: '
                '20451001234567, 59001122334455, 20451009876543.',
              ),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
      }
    } on NovaPoshtaApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _handleAddToFavorites() async {
    final shipment = _foundShipment;
    if (shipment == null || _isAdding) return;

    setState(() {
      _isAdding = true;
    });

    try {
      final shipmentsProvider = context.read<ShipmentsProvider>();
      final added = await shipmentsProvider.addToFavorites(shipment);

      if (!mounted) return;

      if (!added) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Це відправлення з таким самим номером телефону вже є у Вибраному.',
              ),
              backgroundColor: Color(0xFFDC2626),
            ),
          );
        return;
      }

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Відправлення ${shipment.ttn} додано до Вибраного!'),
            backgroundColor: const Color(0xFF009B50),
          ),
        );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'favorites'),
          builder: (_) => const FavoritesScreen(),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAdding = false;
        });
      }
    }
  }

  void _handleBack() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: 'favorites'),
          builder: (_) => const FavoritesScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedPhones = context.watch<UserProfileProvider>().savedPhones;
    final found = _foundShipment;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: _handleBack,
          icon: const Icon(Icons.arrow_back_rounded, size: 20),
        ),
        title: const Text(
          'Пошук',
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Відстежити посилку',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Введіть номер експрес-накладної. Номер телефону надасть доступ до додаткової інформації.',
                  style: FadeTextStyle(),
                ),
                const SizedBox(height: 20),

                const Text('Номер ТТН', style: SemiBoldTextStyle()),
                const SizedBox(height: 8),
                NovaInput(
                  controller: _ttnController,
                  placeholder: '20451009876543',
                  mainColor: applicationMainColor,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.search,
                  enabled: !_isSearching,
                  onFieldSubmitted: (_) => _handleSearch(),
                  validator: Validators.ttn,
                ),
                const SizedBox(height: 6),
                const Text(
                  '14 цифр без пробілів',
                  style: SmallFadeTextStyle(),
                ),

                const SizedBox(height: 18),
                const Text(
                  'ТЕЛЕФОН ОДЕРЖУВАЧА (НЕОБОВ\'ЯЗКОВО)',
                  style: BoldFadeTextStyle(),
                ),
                const SizedBox(height: 8),

                for (int i = 0; i < savedPhones.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _SelectablePhoneTile(
                    number: savedPhones[i].number,
                    isSelected:
                        !_showManualPhoneInput &&
                        _selectedPhone == savedPhones[i].number,
                    onTap: () {
                      if (_isSearching) return;
                      setState(() {
                        _showManualPhoneInput = false;
                        if (_selectedPhone == savedPhones[i].number) {
                          _selectedPhone = null;
                        } else {
                          _selectedPhone = savedPhones[i].number;
                        }
                      });
                    },
                  ),
                ],

                const SizedBox(height: 10),

                InkWell(
                  onTap: _isSearching
                      ? null
                      : () {
                          setState(() {
                            _showManualPhoneInput = !_showManualPhoneInput;
                            if (_showManualPhoneInput) {
                              _selectedPhone = null;
                            }
                          });
                        },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showManualPhoneInput
                              ? Icons.remove_circle_outline_rounded
                              : Icons.add_circle_outline_rounded,
                          size: 18,
                          color: applicationMainColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          found == null
                              ? 'Ввести номер вручну'
                              : 'Ввести інший номер вручну',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: applicationMainColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (_showManualPhoneInput) ...[
                  const SizedBox(height: 8),
                  NovaInput(
                    controller: _manualPhoneController,
                    placeholder: '+380 67 000 00 00',
                    mainColor: applicationMainColor,
                    keyboardType: TextInputType.phone,
                    enabled: !_isSearching,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return null;
                      }
                      return Validators.phoneNumber(value);
                    },
                  ),
                ],

                const SizedBox(height: 16),

                NovaMainButton(
                  onPressed: _handleSearch,
                  isLoading: _isSearching,
                  text: found == null
                      ? 'Знайти посилку'
                      : 'Знайти відправлення',
                  fontSize: 15,
                  icon: Icons.search_rounded,
                  iconSize: 20,
                  height: 50,
                  color: applicationMainColor,
                ),

                if (found != null) ...[
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(color: Color(0xFFDDE1E7)),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          'РЕЗУЛЬТАТ',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF8993A5),
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(color: Color(0xFFDDE1E7)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SearchResultCard(shipment: found),
                  const SizedBox(height: 14),
                  NovaMainButton(
                    onPressed: _handleAddToFavorites,
                    isLoading: _isAdding,
                    text: 'Додати до Вибраного',
                    fontSize: 15,
                    height: 50,
                    color: applicationMainColor,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AccountBottomNavigation(currentIndex: 1),
    );
  }
}

class _SelectablePhoneTile extends StatelessWidget {
  final String number;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectablePhoneTile({
    required this.number,
    required this.isSelected,
    required this.onTap,
  });

  static const Color _mainColor = Color(0xFFE22629);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFF5F5) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _mainColor : const Color(0xFFDDE1E7),
            width: isSelected ? 1.4 : 1.0,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: isSelected
                  ? Colors.white
                  : const Color(0xFFF6F7F9),
              child: const Icon(
                Icons.phone_outlined,
                size: 17,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    number,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111827),
                    ),
                  ),
                  if (isSelected)
                    const Text(
                      'Номер із профілю',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_outline_rounded,
                size: 20,
                color: _mainColor,
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  final Shipment shipment;

  const _SearchResultCard({required this.shipment});

  @override
  Widget build(BuildContext context) {
    final weightAndValue = [
      if (shipment.weight.isNotEmpty) shipment.weight,
      if (shipment.declaredValue.isNotEmpty) shipment.declaredValue,
    ].join(' · ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE1E7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'НОМЕР ТТН',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF8993A5),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shipment.ttn,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              ShipmentStatusBadge(statusCode: shipment.statusCode),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    shipment.expectedDateShort,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (shipment.hasExtendedDetails) ...[
            if (shipment.recipientName.isNotEmpty) ...[
              const SizedBox(height: 12),
              _ResultDataRow(label: 'Одержувач', value: shipment.recipientName),
            ],
            if (shipment.deliveryCost.isNotEmpty) ...[
              const Divider(height: 16, color: Color(0xFFF3F4F6)),
              _ResultDataRow(label: 'Доставка', value: shipment.deliveryCost),
            ],
            if (weightAndValue.isNotEmpty) ...[
              const Divider(height: 16, color: Color(0xFFF3F4F6)),
              _ResultDataRow(label: 'Вага · вартість', value: weightAndValue),
            ],
          ],
        ],
      ),
    );
  }
}

class _ResultDataRow extends StatelessWidget {
  final String label;
  final String value;

  const _ResultDataRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
        ),
      ],
    );
  }
}
