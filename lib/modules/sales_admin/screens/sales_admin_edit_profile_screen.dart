import 'package:digitalads/core/constants/districts.dart';
import 'package:digitalads/data/repositories/sales_admin_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme.dart';
import '../../../main.dart';
import '../bloc/sales_admint_edit_cubit.dart';

class SalesAdminEditProfileScreen extends StatelessWidget {
  final SalesAdminProfile profile;

  const SalesAdminEditProfileScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesAdminEditCubit(SalesAdminRepository()),
      child: _EditView(profile: profile),
    );
  }
}

class _EditView extends StatefulWidget {
  final SalesAdminProfile profile;

  const _EditView({required this.profile});

  @override
  State<_EditView> createState() => _EditViewState();
}

class _EditViewState extends State<_EditView> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  late final TextEditingController _zipcode;
  String? _district;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: p.name);
    _phone = TextEditingController(text: p.phoneDigits);
    _address = TextEditingController(text: p.address);
    _zipcode = TextEditingController(text: p.zipcode);
    _district = kTamilNaduDistricts.contains(p.city) ? p.city : null;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _zipcode.dispose();
    super.dispose();
  }

  InputDecoration _decoration(
      bool isDark, {
        required String label,
        required IconData icon,
      }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        fontSize: 13,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : AppColors.surfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkBorder : Colors.transparent,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  void _showMessage(String message, Color color) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return BlocListener<SalesAdminEditCubit, SalesAdminEditState>(
      listener: (context, state) {
        if (state.status == SalesAdminEditStatus.success) {
          _showMessage(
            state.message ?? 'Profile updated.',
            const Color(0xFF1D9E75),
          );
          Navigator.pop(context);
        } else if (state.status == SalesAdminEditStatus.failure) {
          _showMessage(state.message ?? 'Something went wrong.', AppColors.error);
        }
      },
      child: Scaffold(
        backgroundColor:
        isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            'Edit Profile',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: _decoration(
                        isDark,
                        label: 'Full Name',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: _decoration(
                        isDark,
                        label: 'Phone Number',
                        icon: Icons.phone_outlined,
                      ).copyWith(prefixText: '+91 ', counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _address,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _decoration(
                        isDark,
                        label: 'Address',
                        icon: Icons.home_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _district,
                      isExpanded: true,
                      menuMaxHeight: 300,
                      decoration: _decoration(
                        isDark,
                        label: 'District',
                        icon: Icons.location_city_outlined,
                      ),
                      dropdownColor:
                      isDark ? AppColors.darkSurface : Colors.white,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                      ),
                      items: kTamilNaduDistricts
                          .map(
                            (d) => DropdownMenuItem<String>(
                          value: d,
                          child: Text(d),
                        ),
                      )
                          .toList(),
                      onChanged: (value) => setState(() => _district = value),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _zipcode,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: _decoration(
                        isDark,
                        label: 'Zipcode',
                        icon: Icons.pin_drop_outlined,
                      ).copyWith(counterText: ''),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      enabled: false,
                      controller:
                      TextEditingController(text: widget.profile.email),
                      decoration: _decoration(
                        isDark,
                        label: 'Email (cannot be changed)',
                        icon: Icons.mail_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      enabled: false,
                      controller: TextEditingController(
                        text: widget.profile.referralCode,
                      ),
                      decoration: _decoration(
                        isDark,
                        label: 'Referral Code (cannot be changed)',
                        icon: Icons.confirmation_number_outlined,
                      ),
                    ),
                    const SizedBox(height: 24),
                    BlocBuilder<SalesAdminEditCubit, SalesAdminEditState>(
                      builder: (context, state) {
                        return SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: state.isSaving
                                ? null
                                : () => context.read<SalesAdminEditCubit>().save(
                              name: _name.text,
                              phone: _phone.text,
                              address: _address.text,
                              district: _district,
                              zipcode: _zipcode.text,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor:
                              AppColors.primary.withOpacity(.55),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: state.isSaving
                                ? const SizedBox(
                              width: 23,
                              height: 23,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                                : const Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}