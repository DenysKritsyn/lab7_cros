import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nova_poshta_mail_tracker/core/config/app_config.dart';
import 'package:provider/provider.dart';

// Application name and logo
class AppBranding extends StatelessWidget {
  final Color mainColor;

  const AppBranding({
    super.key,
    required this.mainColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDev = context.watch<AppConfig?>()?.isDev ?? false;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/icons/app_icon.svg',
          width: 44,
          height: 44,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Трекер',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                    height: 1.1,
                  ),
                ),
                if (isDev) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: const Color(0xFF93C5FD)),
                    ),
                    child: const Text(
                      'DEV',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'НОВА ПОШТА',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: mainColor,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
