import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../main.dart';
import '../bloc/withdrawal_requests_cubit.dart';

class SalesWithdrawalRequestsScreen extends StatelessWidget {
  const SalesWithdrawalRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WithdrawalRequestsCubit(SalesWithdrawalRepository()),
      child: const _RequestsView(),
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView();

  String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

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

  Future<void> _confirmPaid(BuildContext context, SalesWithdrawal r) async {
    final cubit = context.read<WithdrawalRequestsCubit>();
    final ok = await showConfirmDialog(
      context,
      title: 'Mark as Paid',
      message:
      'Have you paid ${_money(r.amount)} to ${r.upiId}? The amount will be deducted from ${r.name}\'s wallet.',
    );
    if (ok) cubit.markPaid(r);
  }

  Future<void> _confirmReject(BuildContext context, SalesWithdrawal r) async {
    final cubit = context.read<WithdrawalRequestsCubit>();
    final ok = await showConfirmDialog(
      context,
      title: 'Reject Request',
      message: 'Reject the ${_money(r.amount)} request from ${r.name}?',
    );
    if (ok) cubit.reject(r);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return BlocConsumer<WithdrawalRequestsCubit, WithdrawalRequestsState>(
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
      },
      builder: (context, state) {
        final pending = state.requests.where((r) => r.isPending).toList();
        final done = state.requests.where((r) => !r.isPending).toList();
        // Pending first, then the history (both newest first).
        final ordered = [...pending, ...done];

        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              pending.isEmpty
                  ? 'Sales Withdrawals'
                  : 'Sales Withdrawals (${pending.length} pending)',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          body: state.loading
              ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
              : ordered.isEmpty
              ? Center(
            child: Text(
              'No withdrawal requests yet',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ordered.length,
            itemBuilder: (context, index) {
              final r = ordered[index];
              final busy = state.processingId == r.id;
              final primary = isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary;
              final secondary = isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color:
                  isDark ? AppColors.darkSurface : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.border,
                    width: 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.name.isEmpty ? 'Sales Admin' : r.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _statusColor(r.status)
                                .withOpacity(.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            r.status[0].toUpperCase() +
                                r.status.substring(1),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: _statusColor(r.status),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _money(r.amount),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 16,
                          color: secondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            r.upiId,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copy UPI ID',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(
                            Icons.copy_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: r.upiId),
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text('UPI ID copied'),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    Text(
                      '${r.phone}  •  ${r.requestedOn}',
                      style: TextStyle(fontSize: 12, color: secondary),
                    ),
                    if (r.isPending) ...[
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () => _confirmReject(context, r),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.error,
                                side: const BorderSide(
                                  color: AppColors.error,
                                ),
                              ),
                              child: const Text('Reject'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: busy
                                  ? null
                                  : () => _confirmPaid(context, r),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                const Color(0xFF1D9E75),
                                foregroundColor: Colors.white,
                                elevation: 0,
                              ),
                              child: busy
                                  ? const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : const Text('Mark as Paid'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}