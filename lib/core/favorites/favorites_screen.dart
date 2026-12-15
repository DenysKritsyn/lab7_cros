import 'package:flutter/material.dart';
import 'package:nova_poshta_mail_tracker/core/favorites/widgets/shipments_list.dart';
import 'package:nova_poshta_mail_tracker/core/profile/profile_screen.dart';
import 'package:nova_poshta_mail_tracker/core/providers/shipments_provider.dart';
import 'package:nova_poshta_mail_tracker/core/search/search_screen.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/account_bottom_navigation.dart';
import 'package:nova_poshta_mail_tracker/core/widgets/account_header.dart';
import 'package:provider/provider.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  // Main application color
  static const Color applicationMainColor = Color(0xFFE22629);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: SafeArea(
        child: Column(
          children: [
            // Logo, screen title and account
            AccountHeader(
              title: 'Вибране',
              mainColor: applicationMainColor,
              onAccountPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: 'profile'),
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
            ),

            Expanded(
              child: Consumer<ShipmentsProvider>(
                builder: (context, shipmentsProvider, _) {
                  return ShipmentsList(
                    shipments: shipmentsProvider.favoriteShipments,
                    isLoading: shipmentsProvider.isLoading,
                    mainColor: applicationMainColor,
                    onRefresh: shipmentsProvider.refreshStatuses,
                    onFindPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          settings: const RouteSettings(name: 'search'),
                          builder: (_) => const SearchScreen(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AccountBottomNavigation(currentIndex: 0),
    );
  }
}
