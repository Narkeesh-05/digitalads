import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Super Admin screen for the weekly sales admin payout.
///
/// Flow: pay each sales admin from GPay / PhonePe using the UPI ID shown
/// here, then tap "Mark paid". That reduces their wallet and adds a
/// "Weekly payout" record to their payout history.
class AdminWeeklyPayoutsScreen extends StatefulWidget {
  const AdminWeeklyPayoutsScreen({super.key});

  @override
  State<AdminWeeklyPayoutsScreen> createState() =>
      _AdminWeeklyPayoutsScreenState();
}

class _AdminWeeklyPayoutsScreenState extends State<AdminWeeklyPayoutsScreen> {
  final _repo = SalesWithdrawalRepository();
  final Set<String> _busy = {};

  String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

  void _snack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppColors.error : const Color(0xFF1D9E75),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  Future<void> _markPaid(SalesAdminDue due) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Mark as paid?'),
        content: Text(
          'Only confirm after you have sent ${_money(due.due)} to '
              '${due.upiId}.\n\nThis reduces ${due.name}\'s wallet and cannot '
              'be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, paid'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy.add(due.uid));
    try {
      final paid = await _repo.payOut(due);
      _snack('${_money(paid)} marked as paid to ${due.name}.');
    } on WithdrawalException catch (e) {
      _snack(e.message, error: true);
    } catch (_) {
      _snack('Could not mark as paid. Please try again.', error: true);
    } finally {
      if (mounted) setState(() => _busy.remove(due.uid));
    }
  }

  Widget _card(SalesAdminDue d, bool isDark) {
    final busy = _busy.contains(d.uid);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.name.isEmpty ? 'Sales admin' : d.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      d.phone.isEmpty ? '-' : d.phone,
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
              Text(
                _money(d.due),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D9E75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (d.hasUpi)
            Row(
              children: [
                const Icon(Icons.account_balance_outlined,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    d.upiId,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Copy UPI ID',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.copy_rounded,
                      size: 18, color: AppColors.primary),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: d.upiId));
                    _snack('UPI ID copied');
                  },
                ),
              ],
            )
          else
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'UPI ID not added yet',
                    style: TextStyle(fontSize: 12.5, color: Colors.orange),
                  ),
                ),
              ],
            ),
          if (d.pending > 0) ...[
            const SizedBox(height: 6),
            Text(
              '${_money(d.pending)} of this wallet is covered by an older '
                  'pending request and is not included above.',
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textHint,
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: (!d.hasUpi || busy) ? null : () => _markPaid(d),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.primary.withOpacity(.4),
                disabledForegroundColor: Colors.white70,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: busy
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
                  : const Text(
                'Mark paid',
                style: TextStyle(fontWeight: FontWeight.w600),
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

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Weekly Payouts',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<List<SalesAdminDue>>(
          stream: _repo.watchDue(),
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Could not load payouts. Please try again.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            if (!snap.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            final list = snap.data!;
            if (list.isEmpty) {
              return Center(
                child: Text(
                  'No payouts are due right now',
                  style: TextStyle(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textHint,
                  ),
                ),
              );
            }

            final total = list.fold<num>(0, (sum, d) => sum + d.due);

            return ListView(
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
                        'Total due this week',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _money(total),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${list.length} sales admin'
                            '${list.length == 1 ? '' : 's'} to pay',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ...list.map((d) => _card(d, isDark)),
              ],
            );
          },
        ),
      ),
    );
  }
}