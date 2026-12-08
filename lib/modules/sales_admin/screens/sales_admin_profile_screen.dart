import 'package:digitalads/modules/sales_admin/bloc/sales_admin_cubit.dart';
import 'package:digitalads/modules/sales_admin/screens/sales_admin_edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Opened with BlocProvider.value so it shares the dashboard's cubit and
/// updates live after an edit.
class SalesAdminProfileScreen extends StatelessWidget {
  const SalesAdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return BlocBuilder<SalesAdminCubit, SalesAdminState>(
      builder: (context, state) {
        final profile = state.profile;

        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF4F5F9),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'My Profile',
              style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            actions: [
              if (profile != null)
                IconButton(
                  tooltip: 'Edit profile',
                  icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SalesAdminEditProfileScreen(profile: profile),
                    ),
                  ),
                ),
            ],
          ),
          body: profile == null
              ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primary, Color(0xFF7A72D6)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.white.withOpacity(.2),
                        child: const Icon(
                          Icons.support_agent_rounded,
                          size: 42,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        profile.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _Section(
                  isDark: isDark,
                  title: 'Personal Details',
                  icon: Icons.person_outline_rounded,
                  rows: [
                    _Row(isDark, Icons.person, 'Full Name', profile.name),
                    _Row(isDark, Icons.email, 'Email', profile.email),
                    _Row(isDark, Icons.phone, 'Phone', profile.phone),
                  ],
                ),
                const SizedBox(height: 16),
                _Section(
                  isDark: isDark,
                  title: 'Address Details',
                  icon: Icons.location_on_outlined,
                  rows: [
                    _Row(isDark, Icons.home_outlined, 'Address',
                        profile.address),
                    _Row(isDark, Icons.location_city_outlined,
                        'District', profile.city),
                    _Row(isDark, Icons.pin_drop_outlined, 'Zipcode',
                        profile.zipcode),
                  ],
                ),
                const SizedBox(height: 16),
                _Section(
                  isDark: isDark,
                  title: 'Referral',
                  icon: Icons.card_giftcard_outlined,
                  rows: [
                    _Row(isDark, Icons.confirmation_number_outlined,
                        'Referral Code', profile.referralCode),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SalesAdminEditProfileScreen(profile: profile),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  final bool isDark;
  final String title;
  final IconData icon;
  final List<Widget> rows;

  const _Section({
    required this.isDark,
    required this.title,
    required this.icon,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : Colors.transparent,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Divider(
            height: 22,
            color: isDark ? AppColors.darkBorder : AppColors.divider,
          ),
          ...rows,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final String value;

  const _Row(this.isDark, this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? AppColors.darkTextSecondary : Colors.grey.shade500,
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? '-' : value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}