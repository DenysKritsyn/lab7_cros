import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nova_poshta_mail_tracker/core/providers/user_profile_provider.dart';
import 'package:nova_poshta_mail_tracker/core/text_styles.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/nova_main_button.dart';
import 'package:nova_poshta_mail_tracker/data/storage/cloud_storage_repository.dart';
import 'package:provider/provider.dart';

// Bottom sheet for picking a profile photo from gallery/camera (Supabase Storage)
// or choosing a predefined preset avatar.
class AvatarPickerSheet extends StatefulWidget {
  final String? currentUrl;
  final Color mainColor;

  const AvatarPickerSheet({
    super.key,
    required this.currentUrl,
    required this.mainColor,
  });

  static const List<String> presetAvatarUrls = [
    'https://api.dicebear.com/9.x/adventurer/png?seed=Olena&backgroundColor=ffdfbf',
    'https://api.dicebear.com/9.x/adventurer/png?seed=Taras&backgroundColor=b6e3f4',
    'https://api.dicebear.com/9.x/adventurer/png?seed=Solomiia&backgroundColor=c0aede',
    'https://api.dicebear.com/9.x/adventurer/png?seed=Maksym&backgroundColor=d1d4f9',
    'https://api.dicebear.com/9.x/adventurer/png?seed=Iryna&backgroundColor=ffd5dc',
    'https://api.dicebear.com/9.x/adventurer/png?seed=Bohdan&backgroundColor=c9f2c7',
    'https://robohash.org/nova_user_1.png?set=set4&size=200x200',
    'https://robohash.org/nova_user_2.png?set=set4&size=200x200',
  ];

  @override
  State<AvatarPickerSheet> createState() => _AvatarPickerSheetState();
}

class _AvatarPickerSheetState extends State<AvatarPickerSheet> {
  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedUrl;
  bool _isUploading = false;
  String? _uploadError;

  @override
  void initState() {
    super.initState();
    _selectedUrl = widget.currentUrl;
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    if (_isUploading) return;

    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;

      setState(() {
        _isUploading = true;
        _uploadError = null;
      });

      final uploadedUrl = await context
          .read<UserProfileProvider>()
          .uploadAvatar(File(picked.path));

      if (!mounted) return;
      setState(() {
        _selectedUrl = uploadedUrl;
      });
    } on CloudStorageException catch (e) {
      if (!mounted) return;
      setState(() {
        _uploadError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _uploadError = 'Не вдалося обрати або завантажити зображення.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSelectedUrl = _selectedUrl != null && _selectedUrl!.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Фото профілю',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                ),
              ),
              if (hasSelectedUrl && !_isUploading)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop('');
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: widget.mainColor,
                  ),
                  child: const Text('Скинути фото'),
                ),
            ],
          ),
          const SizedBox(height: 12),

          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: widget.mainColor,
                  child: CircleAvatar(
                    radius: 39,
                    backgroundColor: const Color(0xFFFFF0F1),
                    foregroundImage: hasSelectedUrl
                        ? CachedNetworkImageProvider(_selectedUrl!)
                        : null,
                    onForegroundImageError: hasSelectedUrl ? (_, _) {} : null,
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 36,
                      color: widget.mainColor,
                    ),
                  ),
                ),
                if (_isUploading)
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const Text('Завантажити з пристрою', style: SemiBoldTextStyle()),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploading
                      ? null
                      : () => _pickAndUploadImage(ImageSource.gallery),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF111827),
                    side: const BorderSide(color: Color(0xFFDDE1E7)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    Icons.photo_library_outlined,
                    size: 18,
                    color: widget.mainColor,
                  ),
                  label: const Text(
                    'Галерея',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isUploading
                      ? null
                      : () => _pickAndUploadImage(ImageSource.camera),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF111827),
                    side: const BorderSide(color: Color(0xFFDDE1E7)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: widget.mainColor,
                  ),
                  label: const Text(
                    'Камера',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),

          if (_uploadError != null) ...[
            const SizedBox(height: 10),
            Text(
              _uploadError!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFFDC2626),
              ),
            ),
          ],

          const SizedBox(height: 18),
          const Text('Або оберіть готовий аватар', style: SemiBoldTextStyle()),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: AvatarPickerSheet.presetAvatarUrls.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final url = AvatarPickerSheet.presetAvatarUrls[index];
              final isSelected = _selectedUrl == url;

              return GestureDetector(
                onTap: _isUploading
                    ? null
                    : () {
                        setState(() {
                          _selectedUrl = url;
                          _uploadError = null;
                        });
                      },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? widget.mainColor
                          : const Color(0xFFE5E7EB),
                      width: isSelected ? 3 : 1.5,
                    ),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: CircleAvatar(
                    backgroundColor: const Color(0xFFF3F4F6),
                    foregroundImage: CachedNetworkImageProvider(url),
                    onForegroundImageError: (_, _) {},
                    child: const Icon(Icons.person, color: Color(0xFF9CA3AF)),
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),
          NovaMainButton(
            onPressed: _isUploading
                ? null
                : () {
                    Navigator.of(context).pop(_selectedUrl ?? '');
                  },
            isLoading: _isUploading,
            text: _isUploading ? 'Завантаження...' : 'Застосувати фото',
            fontSize: 16,
            icon: Icons.check_rounded,
            iconSize: 20,
            color: widget.mainColor,
          ),
        ],
      ),
    );
  }
}
