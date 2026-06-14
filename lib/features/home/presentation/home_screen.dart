import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';

/// Placeholder home — the trader-accounting domain was stripped from the hasap
/// fork. This is the seed for the Toý "Toý" tab (event sequence + dashboard);
/// the real domain (events, guests, gift ledger) and the 5-tab navigation are
/// built on top of this shell.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.surfaceSoft,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Toý depderi',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Şu ýere toý meýilnamasy geler.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.text3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
