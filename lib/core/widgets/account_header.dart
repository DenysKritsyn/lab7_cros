import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/providers/user_profile_provider.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/app_branding.dart';
import 'package:provider/provider.dart';

class AccountHeader extends StatelessWidget {
  final String title;
  final VoidCallback onAccountPressed;
  final Color mainColor;

  const AccountHeader({
    super.key,
    required this.title,
    required this.onAccountPressed,
    required this.mainColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFDDE1E7))),
      ),
      child: Row(
        children: [
          // Application name and logo
          AppBranding(mainColor: mainColor),
          const SizedBox(width: 16),

          // Title
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Avatar synchronized with UserProfileProvider
          Consumer<UserProfileProvider>(
            builder: (context, profileProvider, _) {
              final photoUrl = profileProvider.photoUrl;
              final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
              final initials = profileProvider.initials;

              return IconButton(
                onPressed: onAccountPressed,
                tooltip: 'Акаунт',
                padding: EdgeInsets.zero,
                icon: CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFFFF0F1),
                  foregroundImage: hasPhoto
                      ? CachedNetworkImageProvider(photoUrl)
                      : null,
                  onForegroundImageError: hasPhoto ? (_, _) {} : null,
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: mainColor,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
