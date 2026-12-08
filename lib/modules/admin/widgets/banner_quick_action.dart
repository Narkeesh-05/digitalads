import 'package:digitalads/modules/banner/screens/seller_banner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// "Home Page Banner" tile for the Business Admin dashboard.
/// Same look as the other quick-action tiles. Just drop `const BannerQuickAction()`
/// into the quick-actions Column (e.g. below "View My Ads").
class BannerQuickAction extends StatelessWidget {
  const BannerQuickAction({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SellerBannerScreen()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.view_carousel_rounded,
                  color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Text(
              'Home Page Banner',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color:
                isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textHint,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}