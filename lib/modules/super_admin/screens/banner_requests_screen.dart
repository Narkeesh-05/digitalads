// import 'package:digitalads/data/repositories/banner_repository.dart';
// import 'package:digitalads/modules/banner/bloc/banner_cubits.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:provider/provider.dart';
//
// import '../../../app/theme.dart';
// import '../../../main.dart';
//
// /// Super Admin: payments are verified automatically by Razorpay. Here you can
// /// remove a banner and set the banner price.
// class BannerRequestsScreen extends StatelessWidget {
//   const BannerRequestsScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => AdminBannerCubit(BannerRepository()),
//       child: const _BannerRequestsView(),
//     );
//   }
// }
//
// class _BannerRequestsView extends StatefulWidget {
//   const _BannerRequestsView();
//
//   @override
//   State<_BannerRequestsView> createState() => _BannerRequestsViewState();
// }
//
// class _BannerRequestsViewState extends State<_BannerRequestsView> {
//   // 0 = pending, 1 = live, 2 = history
//   int _tab = 1;
//
//   String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';
//
//   String _date(DateTime? d) {
//     if (d == null) return '-';
//     const months = [
//       'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
//     ];
//     return '${d.day} ${months[d.month - 1]} ${d.year}';
//   }
//
//   List<AppBanner> _filter(List<AppBanner> all) {
//     switch (_tab) {
//       case 0:
//         return all.where((b) => b.isPending).toList();
//       case 1:
//         return all.where((b) => b.isLive).toList();
//       default:
//         return all.where((b) => !b.isPending && !b.isLive).toList();
//     }
//   }
//
//   Future<void> _confirmApprove(BuildContext context, AppBanner b) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Approve banner?'),
//         content: Text(
//           'Only approve after you have received ${_money(b.amount)} '
//               '(transaction ID ${b.utr}).\n\nThe banner goes live now for '
//               '${b.days} days.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Approve'),
//           ),
//         ],
//       ),
//     );
//     if (ok == true && context.mounted) {
//       context.read<AdminBannerCubit>().approve(b);
//     }
//   }
//
//   Future<void> _askTakeDown(BuildContext context, AppBanner b) async {
//     final controller = TextEditingController();
//     final reason = await showDialog<String>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Remove this banner?'),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(
//             hintText: 'Reason (for example: not allowed content)',
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, controller.text),
//             child: const Text('Remove'),
//           ),
//         ],
//       ),
//     );
//     controller.dispose();
//     if (reason != null && context.mounted) {
//       context.read<AdminBannerCubit>().takeDown(b, reason);
//     }
//   }
//
//   Future<void> _askReject(BuildContext context, AppBanner b) async {
//     final controller = TextEditingController();
//     final reason = await showDialog<String>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Reject banner'),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(
//             hintText: 'Reason (for example: payment not received)',
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, controller.text),
//             child: const Text('Reject'),
//           ),
//         ],
//       ),
//     );
//     controller.dispose();
//     if (reason != null && context.mounted) {
//       context.read<AdminBannerCubit>().reject(b, reason);
//     }
//   }
//
//   Future<void> _openSettings(
//       BuildContext context,
//       BannerSettings current,
//       ) async {
//     final price = TextEditingController(
//       text: current.price == null ? '' : current.price.toString(),
//     );
//
//     final save = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Banner settings'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: price,
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(
//                 labelText:
//                 'Price for ${BannerRepository.bannerDays} days (₹)',
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//
//     final priceText = price.text;
//     price.dispose();
//
//     if (save == true && context.mounted) {
//       context
//           .read<AdminBannerCubit>()
//           .saveSettings(priceText: priceText);
//     }
//   }
//
//   Widget _chip(String label, int index, int count, bool isDark) {
//     final selected = _tab == index;
//     return Padding(
//       padding: const EdgeInsets.only(right: 8),
//       child: ChoiceChip(
//         label: Text('$label ($count)'),
//         selected: selected,
//         showCheckmark: false,
//         selectedColor: AppColors.primary,
//         labelStyle: TextStyle(
//           fontWeight: FontWeight.w600,
//           fontSize: 12.5,
//           color: selected
//               ? Colors.white
//               : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
//         ),
//         onSelected: (_) => setState(() => _tab = index),
//       ),
//     );
//   }
//
//   Widget _bannerCard(
//       BuildContext context,
//       AppBanner b,
//       bool busy,
//       bool isDark,
//       ) {
//     final textPrimary =
//     isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
//     final textSecondary =
//     isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkSurface : Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : AppColors.border,
//           width: 0.8,
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           ClipRRect(
//             borderRadius: BorderRadius.circular(10),
//             child: AspectRatio(
//               aspectRatio: 16 / 9,
//               child: Image.network(
//                 b.imageUrl,
//                 fit: BoxFit.cover,
//                 errorBuilder: (_, __, ___) => Container(
//                   color: Colors.grey.withOpacity(.2),
//                   child: const Icon(Icons.image_not_supported_outlined),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   b.shopName.isEmpty ? 'Shop' : b.shopName,
//                   style: TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w700,
//                     color: textPrimary,
//                   ),
//                 ),
//               ),
//               Text(
//                 _money(b.amount),
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w800,
//                   color: Color(0xFF1D9E75),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Payment ID: ${b.utr}',
//                   style: TextStyle(fontSize: 12.5, color: textSecondary),
//                 ),
//               ),
//               IconButton(
//                 tooltip: 'Copy transaction ID',
//                 visualDensity: VisualDensity.compact,
//                 icon: const Icon(Icons.copy_rounded,
//                     size: 17, color: AppColors.primary),
//                 onPressed: () async {
//                   await Clipboard.setData(ClipboardData(text: b.utr));
//                   if (!context.mounted) return;
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(content: Text('Payment ID copied')),
//                   );
//                 },
//               ),
//             ],
//           ),
//           Text(
//             b.isPending
//                 ? 'Requested ${_date(b.createdAt)}'
//                 : (b.isLive
//                 ? 'Live until ${_date(b.endAt)}'
//                 : (b.displayStatus == 'rejected'
//                 ? 'Rejected: ${b.rejectReason}'
//                 : 'Ended ${_date(b.endAt)}')),
//             style: TextStyle(fontSize: 12, color: textSecondary),
//           ),
//           if (b.isLive) ...[
//             const SizedBox(height: 10),
//             SizedBox(
//               width: double.infinity,
//               child: OutlinedButton.icon(
//                 onPressed: busy ? null : () => _askTakeDown(context, b),
//                 icon: const Icon(Icons.block_rounded, size: 18),
//                 label: const Text('Remove banner'),
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: AppColors.error,
//                   side: BorderSide(color: AppColors.error.withOpacity(.5)),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//           if (b.isPending) ...[
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: busy ? null : () => _askReject(context, b),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: AppColors.error,
//                       side: BorderSide(
//                         color: AppColors.error.withOpacity(.5),
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: const Text('Reject'),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: busy ? null : () => _confirmApprove(context, b),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primary,
//                       foregroundColor: Colors.white,
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     child: busy
//                         ? const SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2,
//                       ),
//                     )
//                         : const Text('Approve'),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeProvider>().isDark;
//
//     return BlocConsumer<AdminBannerCubit, AdminBannerState>(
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
//       },
//       builder: (context, state) {
//         final all = state.banners;
//         final pending = all.where((b) => b.isPending).length;
//         final live = all.where((b) => b.isLive).length;
//         final history = all.length - pending - live;
//         final list = _filter(all);
//
//         return Scaffold(
//           backgroundColor:
//           isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
//           appBar: AppBar(
//             backgroundColor: AppColors.primary,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.white),
//             title: const Text(
//               'Banner Requests',
//               style:
//               TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//             ),
//             actions: [
//               IconButton(
//                 tooltip: 'Banner price',
//                 icon: const Icon(Icons.settings_outlined, color: Colors.white),
//                 onPressed: () => _openSettings(context, state.settings),
//               ),
//             ],
//           ),
//           body: SafeArea(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 if (!state.settings.isReady)
//                   Container(
//                     margin: const EdgeInsets.only(bottom: 14),
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Colors.orange.withOpacity(.12),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Text(
//                       'Set the banner price (settings icon, top right). '
//                           'Sellers cannot book a banner until it is set.',
//                       style: TextStyle(
//                         fontSize: 12.5,
//                         color: Colors.orange,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: [
//                       _chip('Pending', 0, pending, isDark),
//                       _chip('Live', 1, live, isDark),
//                       _chip('History', 2, history, isDark),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//                 if (list.isEmpty)
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 40),
//                     child: Center(
//                       child: Text(
//                         'Nothing here',
//                         style: TextStyle(
//                           color: isDark
//                               ? AppColors.darkTextSecondary
//                               : AppColors.textHint,
//                         ),
//                       ),
//                     ),
//                   )
//                 else
//                   ...list.map(
//                         (b) => _bannerCard(
//                       context,
//                       b,
//                       state.busy.contains(b.id),
//                       isDark,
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


import 'package:digitalads/data/repositories/banner_repository.dart';
import 'package:digitalads/modules/banner/bloc/banner_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Super Admin: payments are verified automatically by Razorpay. Here you can
/// remove a banner and set the banner price.
class BannerRequestsScreen extends StatelessWidget {
  const BannerRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminBannerCubit(BannerRepository()),
      child: const _BannerRequestsView(),
    );
  }
}

class _BannerRequestsView extends StatefulWidget {
  const _BannerRequestsView();

  @override
  State<_BannerRequestsView> createState() => _BannerRequestsViewState();
}

class _BannerRequestsViewState extends State<_BannerRequestsView> {
  // 0 = pending, 1 = live, 2 = history
  int _tab = 1;

  String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

  String _date(DateTime? d) {
    if (d == null) return '-';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  List<AppBanner> _filter(List<AppBanner> all) {
    switch (_tab) {
      case 0:
        return all.where((b) => b.isPending).toList();
      case 1:
        return all.where((b) => b.isLive).toList();
      default:
        return all.where((b) => !b.isPending && !b.isLive).toList();
    }
  }

  Future<void> _confirmApprove(BuildContext context, AppBanner b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve banner?'),
        content: Text(
          'Only approve after you have received ${_money(b.amount)} '
              '(transaction ID ${b.utr}).\n\nThe banner goes live now for '
              '${b.days} days.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<AdminBannerCubit>().approve(b);
    }
  }

  Future<void> _askTakeDown(BuildContext context, AppBanner b) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this banner?'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Reason (for example: not allowed content)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason != null && context.mounted) {
      context.read<AdminBannerCubit>().takeDown(b, reason);
    }
  }

  Future<void> _askReject(BuildContext context, AppBanner b) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject banner'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Reason (for example: payment not received)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (reason != null && context.mounted) {
      context.read<AdminBannerCubit>().reject(b, reason);
    }
  }

  Future<void> _openSettings(
      BuildContext context,
      BannerSettings current,
      ) async {
    final result = await showDialog<_SettingsResult>(
      context: context,
      builder: (_) => _BannerSettingsDialog(current: current),
    );

    if (result != null && context.mounted) {
      context.read<AdminBannerCubit>().saveSettings(
        priceText: result.price,
        upiId: result.upi,
        mode: result.mode,
      );
    }
  }

  Widget _chip(String label, int index, int count, bool isDark) {
    final selected = _tab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text('$label ($count)'),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
          color: selected
              ? Colors.white
              : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
        ),
        onSelected: (_) => setState(() => _tab = index),
      ),
    );
  }

  Widget _bannerCard(
      BuildContext context,
      AppBanner b,
      bool busy,
      bool isDark,
      ) {
    final textPrimary =
    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
    isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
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
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                b.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.withOpacity(.2),
                  child: const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  b.shopName.isEmpty ? 'Shop' : b.shopName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: textPrimary,
                  ),
                ),
              ),
              Text(
                _money(b.amount),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D9E75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Payment ID: ${b.utr}',
                  style: TextStyle(fontSize: 12.5, color: textSecondary),
                ),
              ),
              IconButton(
                tooltip: 'Copy transaction ID',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_rounded,
                    size: 17, color: AppColors.primary),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: b.utr));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Payment ID copied')),
                  );
                },
              ),
            ],
          ),
          Text(
            b.isPending
                ? 'Requested ${_date(b.createdAt)}'
                : (b.isLive
                ? 'Live until ${_date(b.endAt)}'
                : (b.displayStatus == 'rejected'
                ? 'Rejected: ${b.rejectReason}'
                : 'Ended ${_date(b.endAt)}')),
            style: TextStyle(fontSize: 12, color: textSecondary),
          ),
          if (b.isLive) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: busy ? null : () => _askTakeDown(context, b),
                icon: const Icon(Icons.block_rounded, size: 18),
                label: const Text('Remove banner'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(color: AppColors.error.withOpacity(.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (b.isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: busy ? null : () => _askReject(context, b),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: BorderSide(
                        color: AppColors.error.withOpacity(.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: busy ? null : () => _confirmApprove(context, b),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: busy
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return BlocConsumer<AdminBannerCubit, AdminBannerState>(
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
        final all = state.banners;
        final pending = all.where((b) => b.isPending).length;
        final live = all.where((b) => b.isLive).length;
        final history = all.length - pending - live;
        final list = _filter(all);

        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Banner Requests',
              style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            actions: [
              IconButton(
                tooltip: 'Banner price',
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                onPressed: () => _openSettings(context, state.settings),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!state.settings.isReady)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Set the banner price (settings icon, top right). '
                          'Sellers cannot book a banner until it is set.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chip('Pending', 0, pending, isDark),
                      _chip('Live', 1, live, isDark),
                      _chip('History', 2, history, isDark),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        'Nothing here',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                  )
                else
                  ...list.map(
                        (b) => _bannerCard(
                      context,
                      b,
                      state.busy.contains(b.id),
                      isDark,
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


// ════════════════════════════════════════════════════════════════════════
// SETTINGS DIALOG (owns its controllers, so they are disposed safely)
// ════════════════════════════════════════════════════════════════════════
class _SettingsResult {
  final String price;
  final String upi;
  final String mode;

  const _SettingsResult(this.price, this.upi, this.mode);
}

class _BannerSettingsDialog extends StatefulWidget {
  final BannerSettings current;

  const _BannerSettingsDialog({required this.current});

  @override
  State<_BannerSettingsDialog> createState() => _BannerSettingsDialogState();
}

class _BannerSettingsDialogState extends State<_BannerSettingsDialog> {
  late final TextEditingController _price;
  late final TextEditingController _upi;
  late String _mode;

  @override
  void initState() {
    super.initState();
    final c = widget.current;
    _price = TextEditingController(text: c.price == null ? '' : '${c.price}');
    _upi = TextEditingController(text: c.upiId);
    _mode = c.mode;
  }

  @override
  void dispose() {
    _price.dispose();
    _upi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Banner settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Price for ${BannerRepository.bannerDays} days (₹)',
              ),
            ),
            const SizedBox(height: 14),
            const Text('Payment method',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Manual UPI'),
                  selected: _mode == 'manual',
                  onSelected: (_) => setState(() => _mode = 'manual'),
                ),
                ChoiceChip(
                  label: const Text('Razorpay'),
                  selected: _mode == 'razorpay',
                  onSelected: (_) => setState(() => _mode = 'razorpay'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _mode == 'manual'
                  ? 'Seller pays by UPI and you approve each banner.'
                  : 'Automatic. Needs Blaze plan + deployed functions.',
              style: const TextStyle(fontSize: 11.5),
            ),
            if (_mode == 'manual') ...[
              const SizedBox(height: 10),
              TextField(
                controller: _upi,
                decoration: const InputDecoration(
                  labelText: 'UPI ID that receives payments',
                  hintText: 'name@bank',
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            _SettingsResult(_price.text, _upi.text, _mode),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}