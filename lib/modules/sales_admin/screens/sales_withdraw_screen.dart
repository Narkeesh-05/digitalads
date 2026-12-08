//
// import 'package:digitalads/data/repositories/sales_admin_repository.dart';
// import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
// import 'package:digitalads/modules/sales_admin/bloc/sales_admin_cubit.dart';
// import 'package:digitalads/modules/sales_admin/bloc/sales_withdraw_cubit.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import '../../../app/theme.dart';
// import '../../../main.dart';
//
// /// Open with BlocProvider.value(SalesAdminCubit) so the balance is live.
// class SalesWithdrawScreen extends StatelessWidget {
//   const SalesWithdrawScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => SalesWithdrawCubit(SalesWithdrawalRepository()),
//       child: const _WithdrawView(),
//     );
//   }
// }
//
// class _WithdrawView extends StatefulWidget {
//   const _WithdrawView();
//
//   @override
//   State<_WithdrawView> createState() => _WithdrawViewState();
// }
//
// class _WithdrawViewState extends State<_WithdrawView> {
//   /// Withdrawals are only open on this weekday (India time).
//   static const int _payoutWeekday = DateTime.friday;
//   static const String _payoutDayName = 'Friday';
//
//   final _amount = TextEditingController();
//   final _upi = TextEditingController();
//
//   bool _dayChecked = false;
//   bool _isPayoutDay = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _checkPayoutDay();
//   }
//
//   @override
//   void dispose() {
//     _amount.dispose();
//     _upi.dispose();
//     super.dispose();
//   }
//
//   /// Uses Firebase server time (not the phone clock) so the day cannot be
//   /// bypassed by changing the device date. Converted to IST (UTC+5:30).
//   Future<void> _checkPayoutDay() async {
//     var offsetMs = 0;
//     try {
//       final event =
//       await FirebaseDatabase.instance.ref('.info/serverTimeOffset').once();
//       offsetMs = (event.snapshot.value as num?)?.toInt() ?? 0;
//     } catch (_) {
//       // Offline / failed: fall back to the phone clock.
//     }
//
//     final nowIst = DateTime.now()
//         .toUtc()
//         .add(Duration(milliseconds: offsetMs))
//         .add(const Duration(hours: 5, minutes: 30));
//
//     if (!mounted) return;
//     setState(() {
//       _isPayoutDay = nowIst.weekday == _payoutWeekday;
//       _dayChecked = true;
//     });
//   }
//
//   String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';
//
//   InputDecoration _decoration(
//       bool isDark, {
//         required String label,
//         required IconData icon,
//       }) {
//     return InputDecoration(
//       labelText: label,
//       labelStyle: TextStyle(
//         color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
//         fontSize: 13,
//       ),
//       floatingLabelStyle: const TextStyle(
//         color: AppColors.primary,
//         fontWeight: FontWeight.w600,
//       ),
//       prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
//       filled: true,
//       fillColor: isDark ? AppColors.darkSurface : AppColors.surfaceVariant,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(13),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(13),
//         borderSide: BorderSide(
//           color: isDark ? AppColors.darkBorder : Colors.transparent,
//         ),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(13),
//         borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
//       ),
//     );
//   }
//
//   Color _statusColor(String status) {
//     switch (status) {
//       case 'paid':
//         return const Color(0xFF1D9E75);
//       case 'rejected':
//         return const Color(0xFFE24B4A);
//       default:
//         return Colors.orange;
//     }
//   }
//
//   Widget _payoutBanner(bool isDark) {
//     final open = _isPayoutDay;
//     final color = open ? const Color(0xFF1D9E75) : Colors.orange;
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//       decoration: BoxDecoration(
//         color: color.withOpacity(isDark ? .18 : .1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(
//             open ? Icons.check_circle_outline_rounded : Icons.schedule_rounded,
//             color: color,
//             size: 20,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               open
//                   ? 'Withdrawals are open today. You can request a payout now.'
//                   : 'Withdrawals are open every $_payoutDayName. '
//                   'Your bonus keeps adding up until then.',
//               style: TextStyle(
//                 fontSize: 12.5,
//                 height: 1.4,
//                 color: color,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeProvider>().isDark;
//     final balance =
//         context.watch<SalesAdminCubit>().state.profile?.walletBalance ?? 0;
//
//     return BlocConsumer<SalesWithdrawCubit, SalesWithdrawState>(
//       listenWhen: (previous, current) => current.message != null,
//       listener: (context, state) {
//         ScaffoldMessenger.of(context)
//           ..hideCurrentSnackBar()
//           ..showSnackBar(
//             SnackBar(
//               content: Text(state.message!),
//               backgroundColor:
//               state.isError ? AppColors.error : const Color(0xFF1D9E75),
//               behavior: SnackBarBehavior.floating,
//               margin: const EdgeInsets.all(16),
//             ),
//           );
//         if (!state.isError) {
//           _amount.clear();
//           _upi.clear();
//           FocusScope.of(context).unfocus();
//         }
//       },
//       builder: (context, state) {
//         final available = balance - state.pendingTotal;
//         final canSubmit = _dayChecked && _isPayoutDay && !state.submitting;
//
//         return Scaffold(
//           backgroundColor:
//           isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
//           appBar: AppBar(
//             backgroundColor: AppColors.primary,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.white),
//             title: const Text(
//               'Withdraw Bonus',
//               style:
//               TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//             ),
//           ),
//           body: SafeArea(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(18),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF1D9E75),
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Available to withdraw',
//                         style: TextStyle(color: Colors.white70, fontSize: 12),
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         _money(available < 0 ? 0 : available),
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 28,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                       if (state.pendingTotal > 0) ...[
//                         const SizedBox(height: 4),
//                         Text(
//                           '${_money(state.pendingTotal)} is waiting to be paid',
//                           style: const TextStyle(
//                             color: Colors.white70,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 if (_dayChecked) ...[
//                   _payoutBanner(isDark),
//                   const SizedBox(height: 14),
//                 ],
//                 TextField(
//                   controller: _amount,
//                   enabled: canSubmit || state.submitting,
//                   keyboardType: TextInputType.number,
//                   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                   decoration: _decoration(
//                     isDark,
//                     label:
//                     'Amount (minimum ₹${SalesWithdrawalRepository.minWithdrawal})',
//                     icon: Icons.currency_rupee_rounded,
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 TextField(
//                   controller: _upi,
//                   enabled: canSubmit || state.submitting,
//                   keyboardType: TextInputType.emailAddress,
//                   autocorrect: false,
//                   decoration: _decoration(
//                     isDark,
//                     label: 'UPI ID (example: name@bank)',
//                     icon: Icons.account_balance_outlined,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Requests are paid manually to your UPI ID by the admin team.',
//                   style: TextStyle(
//                     fontSize: 11,
//                     color: isDark
//                         ? AppColors.darkTextSecondary
//                         : AppColors.textHint,
//                   ),
//                 ),
//                 const SizedBox(height: 18),
//                 SizedBox(
//                   height: 54,
//                   child: ElevatedButton(
//                     onPressed: canSubmit
//                         ? () => context.read<SalesWithdrawCubit>().submit(
//                       amountText: _amount.text,
//                       upiId: _upi.text,
//                     )
//                         : null,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primary,
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor:
//                       AppColors.primary.withOpacity(.55),
//                       disabledForegroundColor: Colors.white70,
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(14),
//                       ),
//                     ),
//                     child: state.submitting
//                         ? const SizedBox(
//                       width: 23,
//                       height: 23,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2.5,
//                       ),
//                     )
//                         : Text(
//                       !_dayChecked
//                           ? 'Checking...'
//                           : (_isPayoutDay
//                           ? 'Request Withdrawal'
//                           : 'Opens every $_payoutDayName'),
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 26),
//                 Text(
//                   'Your requests',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: isDark
//                         ? AppColors.darkTextSecondary
//                         : AppColors.textSecondary,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 if (state.requests.isEmpty)
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     child: Center(
//                       child: Text(
//                         'No withdrawal requests yet',
//                         style: TextStyle(
//                           color: isDark
//                               ? AppColors.darkTextSecondary
//                               : AppColors.textHint,
//                         ),
//                       ),
//                     ),
//                   )
//                 else
//                   ...state.requests.map(
//                         (r) => Container(
//                       margin: const EdgeInsets.only(bottom: 10),
//                       padding: const EdgeInsets.all(14),
//                       decoration: BoxDecoration(
//                         color: isDark ? AppColors.darkSurface : Colors.white,
//                         borderRadius: BorderRadius.circular(14),
//                         border: Border.all(
//                           color:
//                           isDark ? AppColors.darkBorder : AppColors.border,
//                           width: 0.8,
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   _money(r.amount),
//                                   style: TextStyle(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w700,
//                                     color: isDark
//                                         ? AppColors.darkTextPrimary
//                                         : AppColors.textPrimary,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 2),
//                                 Text(
//                                   '${r.upiId}  •  ${r.requestedOn}',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: isDark
//                                         ? AppColors.darkTextSecondary
//                                         : AppColors.textSecondary,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: _statusColor(r.status).withOpacity(.12),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Text(
//                               r.status[0].toUpperCase() + r.status.substring(1),
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w600,
//                                 color: _statusColor(r.status),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
import 'package:digitalads/modules/sales_admin/bloc/sales_admin_cubit.dart';
import 'package:digitalads/modules/sales_admin/bloc/sales_withdraw_cubit.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Weekly payout screen. The bonus is paid to the saved UPI ID every
/// Wednesday, so there is no withdraw request form any more.
///
/// Open with BlocProvider.value(SalesAdminCubit) so the balance is live.
class SalesWithdrawScreen extends StatelessWidget {
  const SalesWithdrawScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesWithdrawCubit(SalesWithdrawalRepository()),
      child: const _PayoutView(),
    );
  }
}

class _PayoutView extends StatefulWidget {
  const _PayoutView();

  @override
  State<_PayoutView> createState() => _PayoutViewState();
}

class _PayoutViewState extends State<_PayoutView> {
  static const int _payoutWeekday = DateTime.saturday;
  static const String _payoutDayName = 'Saturday';

  late final TextEditingController _upi;

  /// Current time in IST, based on Firebase server time (not the phone clock).
  DateTime? _nowIst;

  @override
  void initState() {
    super.initState();
    _upi = TextEditingController(
      text: context.read<SalesAdminCubit>().state.profile?.upiId ?? '',
    );
    _loadServerTime();
  }

  @override
  void dispose() {
    _upi.dispose();
    super.dispose();
  }

  Future<void> _loadServerTime() async {
    var offsetMs = 0;
    try {
      final event =
      await FirebaseDatabase.instance.ref('.info/serverTimeOffset').once();
      offsetMs = (event.snapshot.value as num?)?.toInt() ?? 0;
    } catch (_) {
      // Offline: fall back to the phone clock.
    }

    final now = DateTime.now()
        .toUtc()
        .add(Duration(milliseconds: offsetMs))
        .add(const Duration(hours: 5, minutes: 30));

    if (!mounted) return;
    setState(() => _nowIst = now);
  }

  String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

  String _payoutText() {
    final now = _nowIst;
    if (now == null) return '';

    final daysAhead = (_payoutWeekday - now.weekday + 7) % 7;
    if (daysAhead == 0) return 'Payout day is today';

    final date = now.add(Duration(days: daysAhead));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return 'Next payout: $_payoutDayName, ${date.day} ${months[date.month - 1]}';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'paid':
        return const Color(0xFF1D9E75);
      case 'rejected':
        return const Color(0xFFE24B4A);
      default:
        return Colors.orange;
    }
  }

  InputDecoration _decoration(bool isDark) {
    return InputDecoration(
      labelText: 'UPI ID (example: name@bank)',
      labelStyle: TextStyle(
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        fontSize: 13,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: const Icon(
        Icons.account_balance_outlined,
        color: AppColors.primary,
        size: 20,
      ),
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

  Widget _banner({
    required bool isDark,
    required Color color,
    required IconData icon,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? .18 : .1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final profile = context.watch<SalesAdminCubit>().state.profile;
    final balance = profile?.walletBalance ?? 0;
    final savedUpi = profile?.upiId ?? '';

    return BlocConsumer<SalesWithdrawCubit, SalesWithdrawState>(
      listenWhen: (previous, current) => current.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(state.message!),
              backgroundColor:
              state.isError ? AppColors.error : const Color(0xFF1D9E75),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
            ),
          );
        if (!state.isError) FocusScope.of(context).unfocus();
      },
      builder: (context, state) {
        final nextPayout = balance - state.pendingTotal;

        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Payouts',
              style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1D9E75),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Next payout amount',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _money(nextPayout < 0 ? 0 : nextPayout),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_nowIst != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _payoutText(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _banner(
                  isDark: isDark,
                  color: AppColors.primary,
                  icon: Icons.info_outline_rounded,
                  text: 'Your referral bonus is paid to your UPI ID every '
                      '$_payoutDayName. You do not need to request it.',
                ),
                const SizedBox(height: 18),
                Text(
                  'Payout UPI ID',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                if (savedUpi.isEmpty) ...[
                  _banner(
                    isDark: isDark,
                    color: Colors.orange,
                    icon: Icons.warning_amber_rounded,
                    text: 'Add your UPI ID. Without it we cannot send your '
                        'payout.',
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: _upi,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: _decoration(isDark),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: state.submitting
                        ? null
                        : () => context.read<SalesWithdrawCubit>().saveUpi(
                      _upi.text,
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
                    child: state.submitting
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : Text(
                      savedUpi.isEmpty ? 'Save UPI ID' : 'Update UPI ID',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'Payout history',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.requests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No payouts yet',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                  )
                else
                  ...state.requests.map(
                        (r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                          isDark ? AppColors.darkBorder : AppColors.border,
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _money(r.amount),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${r.isWeekly ? 'Weekly payout' : 'Request'}'
                                      '  •  ${r.upiId}  •  ${r.requestedOn}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _statusColor(r.status).withOpacity(.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              r.status[0].toUpperCase() + r.status.substring(1),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _statusColor(r.status),
                              ),
                            ),
                          ),
                        ],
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