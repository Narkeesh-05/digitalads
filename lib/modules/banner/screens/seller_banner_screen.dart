// import 'dart:io';
// import 'dart:math' as math;
// import 'dart:ui' as ui;
//
// import 'package:digitalads/data/repositories/banner_repository.dart';
// import 'package:digitalads/modules/banner/bloc/banner_cubits.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:provider/provider.dart';
// import 'package:razorpay_flutter/razorpay_flutter.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import '../../../app/theme.dart';
// import '../../../main.dart';
//
// /// Seller screen: book a 3-day home page banner.
// /// Flow: choose image -> Pay (Razorpay: GPay, PhonePe, Paytm, cards, net
// /// banking...) -> the server verifies the payment and the banner goes live.
// /// No manual approval.
// class SellerBannerScreen extends StatelessWidget {
//   const SellerBannerScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => SellerBannerCubit(BannerRepository()),
//       child: const _SellerBannerView(),
//     );
//   }
// }
//
// class _SellerBannerView extends StatefulWidget {
//   const _SellerBannerView();
//
//   @override
//   State<_SellerBannerView> createState() => _SellerBannerViewState();
// }
//
// class _SellerBannerViewState extends State<_SellerBannerView> {
//   late final Razorpay _razorpay;
//   File? _image;
//   String? _original;
//   String? _orderId;
//
//   @override
//   void initState() {
//     super.initState();
//     _razorpay = Razorpay()
//       ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaid)
//       ..on(Razorpay.EVENT_PAYMENT_ERROR, _onPayError)
//       ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
//   }
//
//   @override
//   void dispose() {
//     _razorpay.clear();
//     super.dispose();
//   }
//
//   void _onPaid(PaymentSuccessResponse r) {
//     final orderId = r.orderId ?? _orderId;
//     if (orderId == null || r.paymentId == null || r.signature == null) {
//       context.read<SellerBannerCubit>().paymentFailed(
//           'Payment received but could not be confirmed. Your banner will go '
//               'live automatically in a minute.');
//       return;
//     }
//     context.read<SellerBannerCubit>().confirmPayment(
//       orderId: orderId,
//       paymentId: r.paymentId!,
//       signature: r.signature!,
//     );
//   }
//
//   void _onPayError(PaymentFailureResponse r) {
//     // code 2 = user closed the payment screen
//     final cancelled = r.code == Razorpay.PAYMENT_CANCELLED;
//     context.read<SellerBannerCubit>().paymentFailed(
//         cancelled ? 'Payment cancelled.' : 'Payment failed. No money was taken '
//             'or it will be refunded by your bank.');
//   }
//
//   Future<void> _pay() async {
//     final cubit = context.read<SellerBannerCubit>();
//     final order = await cubit.prepareOrder(_image);
//     if (order == null || !mounted) return;
//
//     _orderId = order.orderId;
//     final user = FirebaseAuth.instance.currentUser;
//
//     try {
//       _razorpay.open({
//         'key': order.keyId,
//         'order_id': order.orderId,
//         'amount': order.amountPaise,
//         'currency': 'INR',
//         'name': 'DigitalAds',
//         'description': 'Home page banner '
//             '(${BannerRepository.bannerDays} days)',
//         'timeout': 300,
//         'prefill': {
//           if ((user?.email ?? '').isNotEmpty) 'email': user!.email,
//           if ((user?.phoneNumber ?? '').isNotEmpty) 'contact': user!.phoneNumber,
//         },
//       });
//     } catch (_) {
//       cubit.paymentFailed('Could not open the payment screen.');
//     }
//   }
//
//   String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';
//
//   /// Fits ANY image into a 1280x720 (16:9) banner without cutting it:
//   /// the photo is shown fully in the middle and the empty sides are filled
//   /// with a blurred copy of the same photo (like Swiggy / Zomato banners).
//   Future<File> _fitTo169(String path) async {
//     const w = 1280.0, h = 720.0;
//     final bytes = await File(path).readAsBytes();
//     final codec = await ui.instantiateImageCodec(bytes, targetWidth: 2000);
//     final img = (await codec.getNextFrame()).image;
//     final iw = img.width.toDouble(), ih = img.height.toDouble();
//     final src = Rect.fromLTWH(0, 0, iw, ih);
//     const full = Rect.fromLTWH(0, 0, w, h);
//
//     final rec = ui.PictureRecorder();
//     final c = Canvas(rec, full);
//
//     // blurred background (cover)
//     final cover = math.max(w / iw, h / ih);
//     final bg = Rect.fromCenter(
//       center: const Offset(w / 2, h / 2),
//       width: iw * cover,
//       height: ih * cover,
//     );
//     c.saveLayer(full, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28));
//     c.drawImageRect(img, src, bg, Paint());
//     c.restore();
//     c.drawRect(full, Paint()..color = Colors.black.withOpacity(.12));
//
//     // full photo (contain)
//     final fit = math.min(w / iw, h / ih);
//     final fg = Rect.fromCenter(
//       center: const Offset(w / 2, h / 2),
//       width: iw * fit,
//       height: ih * fit,
//     );
//     c.drawImageRect(img, src, fg, Paint()..filterQuality = FilterQuality.high);
//
//     final out = await rec.endRecording().toImage(w.toInt(), h.toInt());
//     final data = await out.toByteData(format: ui.ImageByteFormat.png);
//     final file = File(
//         '${Directory.systemTemp.path}/banner_${DateTime.now().millisecondsSinceEpoch}.png');
//     await file.writeAsBytes(data!.buffer.asUint8List());
//     return file;
//   }
//
//   Future<void> _pickImage() async {
//     try {
//       final picked = await ImagePicker().pickImage(
//         source: ImageSource.gallery,
//         imageQuality: 90,
//         maxWidth: 2000,
//         maxHeight: 2000,
//       );
//       if (picked == null) return;
//
//       final fitted = await _fitTo169(picked.path);
//       if (!mounted) return;
//       setState(() {
//         _original = picked.path;
//         _image = fitted;
//       });
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Could not select the image'),
//           backgroundColor: AppColors.error,
//         ),
//       );
//     }
//   }
//
//   /// Optional: user wants to cut the photo themselves.
//   Future<void> _cropImage() async {
//     final path = _original;
//     if (path == null) return;
//     try {
//       final cropped = await ImageCropper().cropImage(
//         sourcePath: path,
//         maxWidth: 1920,
//         maxHeight: 1080,
//         compressFormat: ImageCompressFormat.jpg,
//         compressQuality: 90,
//         uiSettings: [
//           AndroidUiSettings(
//             toolbarTitle: 'Crop banner',
//             toolbarColor: AppColors.primary,
//             toolbarWidgetColor: Colors.white,
//             initAspectRatio: CropAspectRatioPreset.ratio16x9,
//             lockAspectRatio: true,
//             aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
//           ),
//           IOSUiSettings(
//             title: 'Crop banner',
//             aspectRatioLockEnabled: true,
//             aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
//           ),
//         ],
//       );
//       if (cropped == null || !mounted) return;
//       setState(() => _image = File(cropped.path));
//     } catch (e) {
//       debugPrint('Crop error: $e');
//     }
//   }
//
//   Color _statusColor(String status) {
//     switch (status) {
//       case 'active':
//         return const Color(0xFF1D9E75);
//       case 'rejected':
//         return const Color(0xFFE24B4A);
//       case 'expired':
//         return Colors.grey;
//       default:
//         return Colors.orange;
//     }
//   }
//
//   String _statusText(AppBanner b) {
//     switch (b.displayStatus) {
//       case 'active':
//         return 'Live • ${b.daysLeft} day${b.daysLeft == 1 ? '' : 's'} left';
//       case 'rejected':
//         return 'Rejected';
//       case 'expired':
//         return 'Expired';
//       default:
//         return 'Processing payment';
//     }
//   }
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
//   Widget _card({required bool isDark, required Widget child}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkSurface : Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : AppColors.border,
//           width: 0.8,
//         ),
//       ),
//       child: child,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeProvider>().isDark;
//     final textPrimary =
//     isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
//     final textSecondary =
//     isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
//
//     return BlocConsumer<SellerBannerCubit, SellerBannerState>(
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
//           setState(() {
//             _image = null;
//             _original = null;
//           });
//           FocusScope.of(context).unfocus();
//         }
//       },
//       builder: (context, state) {
//         final settings = state.settings;
//
//         return Scaffold(
//           backgroundColor:
//           isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
//           appBar: AppBar(
//             backgroundColor: AppColors.primary,
//             elevation: 0,
//             iconTheme: const IconThemeData(color: Colors.white),
//             title: const Text(
//               'Home Page Banner',
//               style:
//               TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//             ),
//           ),
//           body: SafeArea(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: AppColors.primary.withOpacity(isDark ? .18 : .08),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Icon(Icons.campaign_rounded,
//                           color: AppColors.primary, size: 20),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           'Your banner is shown on the home page of nearby '
//                               'users for ${BannerRepository.bannerDays} days. '
//                               'When a user taps it, they see all your ads.',
//                           style: const TextStyle(
//                             fontSize: 12.5,
//                             height: 1.4,
//                             color: AppColors.primary,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//
//                 // 1. Image
//                 _card(
//                   isDark: isDark,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '1. Banner image',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       GestureDetector(
//                         onTap: state.submitting ? null : _pickImage,
//                         child: AspectRatio(
//                           aspectRatio: 16 / 9,
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: _image != null
//                                 ? Image.file(_image!, fit: BoxFit.cover)
//                                 : Container(
//                               color: isDark
//                                   ? AppColors.darkSurfaceVariant
//                                   : AppColors.primarySurface,
//                               child: const Column(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.center,
//                                 children: [
//                                   Icon(
//                                     Icons.add_photo_alternate_rounded,
//                                     size: 34,
//                                     color: AppColors.primary,
//                                   ),
//                                   SizedBox(height: 6),
//                                   Text(
//                                     'Tap to choose any image\n(auto-fits banner size)',
//                                     style: TextStyle(
//                                       color: AppColors.primary,
//                                       fontSize: 12.5,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (_image != null) ...[
//                         const SizedBox(height: 6),
//                         Row(
//                           children: [
//                             TextButton.icon(
//                               onPressed: state.submitting ? null : _pickImage,
//                               icon: const Icon(Icons.image_outlined, size: 18),
//                               label: const Text('Change'),
//                             ),
//                             TextButton.icon(
//                               onPressed: state.submitting ? null : _cropImage,
//                               icon: const Icon(Icons.crop_rounded, size: 18),
//                               label: const Text('Crop instead'),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 14),
//
//                 // 2. Pay
//                 _card(
//                   isDark: isDark,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '2. Pay & publish',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       if (!settings.isReady)
//                         const Text(
//                           'Banner booking is not open yet. Please try again '
//                               'later.',
//                           style:
//                           TextStyle(fontSize: 12.5, color: Colors.orange),
//                         )
//                       else ...[
//                         Row(
//                           children: [
//                             Text(
//                               'Amount',
//                               style: TextStyle(
//                                   fontSize: 13, color: textSecondary),
//                             ),
//                             const Spacer(),
//                             Text(
//                               '${_money(settings.price!)} for '
//                                   '${BannerRepository.bannerDays} days',
//                               style: const TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w800,
//                                 color: Color(0xFF1D9E75),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),
//                         SizedBox(
//                           width: double.infinity,
//                           height: 50,
//                           child: ElevatedButton.icon(
//                             onPressed: (state.submitting || _image == null)
//                                 ? null
//                                 : _pay,
//                             icon: state.submitting
//                                 ? const SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 color: Colors.white,
//                                 strokeWidth: 2.5,
//                               ),
//                             )
//                                 : const Icon(Icons.lock_rounded, size: 18),
//                             label: Text(
//                               'Pay ${_money(settings.price!)} & publish',
//                               style: const TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF1D9E75),
//                               foregroundColor: Colors.white,
//                               disabledBackgroundColor:
//                               const Color(0xFF1D9E75).withOpacity(.4),
//                               disabledForegroundColor: Colors.white70,
//                               elevation: 0,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           _image == null
//                               ? 'Choose your banner image first.'
//                               : 'Pay with GPay, PhonePe, Paytm, any UPI app, '
//                               'card or net banking. Your banner goes live '
//                               'right after the payment.',
//                           style: TextStyle(
//                             fontSize: 11.5,
//                             height: 1.4,
//                             color: textSecondary,
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//
//                 // My banners
//                 Text(
//                   'My banners',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: textSecondary,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 if (state.banners.isEmpty)
//                   Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     child: Center(
//                       child: Text(
//                         'No banners yet',
//                         style: TextStyle(
//                           color: isDark
//                               ? AppColors.darkTextSecondary
//                               : AppColors.textHint,
//                         ),
//                       ),
//                     ),
//                   )
//                 else
//                   ...state.banners.map(
//                         (b) => Container(
//                       margin: const EdgeInsets.only(bottom: 10),
//                       padding: const EdgeInsets.all(10),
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
//                           ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.network(
//                               b.imageUrl,
//                               width: 96,
//                               height: 54,
//                               fit: BoxFit.cover,
//                               errorBuilder: (_, __, ___) => Container(
//                                 width: 96,
//                                 height: 54,
//                                 color: Colors.grey.withOpacity(.2),
//                                 child: const Icon(
//                                     Icons.image_not_supported_outlined),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   _statusText(b),
//                                   style: TextStyle(
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w700,
//                                     color: _statusColor(b.displayStatus),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 2),
//                                 Text(
//                                   b.displayStatus == 'rejected'
//                                       ? b.rejectReason
//                                       : (b.isLive
//                                       ? 'Until ${_date(b.endAt)}'
//                                       : '${_money(b.amount)} • '
//                                       '${_date(b.createdAt)}'),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: TextStyle(
//                                     fontSize: 11.5,
//                                     color: textSecondary,
//                                   ),
//                                 ),
//                               ],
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

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:digitalads/data/repositories/banner_repository.dart';
import 'package:digitalads/modules/banner/bloc/banner_cubits.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../app/theme.dart';
import '../../../main.dart';

/// Seller screen: book a 3-day home page banner.
/// Flow: choose image -> Pay (Razorpay: GPay, PhonePe, Paytm, cards, net
/// banking...) -> the server verifies the payment and the banner goes live.
/// No manual approval.
class SellerBannerScreen extends StatelessWidget {
  const SellerBannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SellerBannerCubit(BannerRepository()),
      child: const _SellerBannerView(),
    );
  }
}

class _SellerBannerView extends StatefulWidget {
  const _SellerBannerView();

  @override
  State<_SellerBannerView> createState() => _SellerBannerViewState();
}

class _SellerBannerViewState extends State<_SellerBannerView> {
  late final Razorpay _razorpay;
  File? _image;
  String? _original;
  String? _orderId;
  final _utr = TextEditingController();

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay()
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaid)
      ..on(Razorpay.EVENT_PAYMENT_ERROR, _onPayError)
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {});
  }

  @override
  void dispose() {
    _razorpay.clear();
    _utr.dispose();
    super.dispose();
  }

  void _onPaid(PaymentSuccessResponse r) {
    final orderId = r.orderId ?? _orderId;
    if (orderId == null || r.paymentId == null || r.signature == null) {
      context.read<SellerBannerCubit>().paymentFailed(
          'Payment received but could not be confirmed. Your banner will go '
              'live automatically in a minute.');
      return;
    }
    context.read<SellerBannerCubit>().confirmPayment(
      orderId: orderId,
      paymentId: r.paymentId!,
      signature: r.signature!,
    );
  }

  void _onPayError(PaymentFailureResponse r) {
    // code 2 = user closed the payment screen
    final cancelled = r.code == Razorpay.PAYMENT_CANCELLED;
    context.read<SellerBannerCubit>().paymentFailed(
        cancelled ? 'Payment cancelled.' : 'Payment failed. No money was taken '
            'or it will be refunded by your bank.');
  }

  Future<void> _pay() async {
    final cubit = context.read<SellerBannerCubit>();
    final order = await cubit.prepareOrder(_image);
    if (order == null || !mounted) return;

    _orderId = order.orderId;
    final user = FirebaseAuth.instance.currentUser;

    try {
      _razorpay.open({
        'key': order.keyId,
        'order_id': order.orderId,
        'amount': order.amountPaise,
        'currency': 'INR',
        'name': 'DigitalAds',
        'description': 'Home page banner '
            '(${BannerRepository.bannerDays} days)',
        'timeout': 300,
        'prefill': {
          if ((user?.email ?? '').isNotEmpty) 'email': user!.email,
          if ((user?.phoneNumber ?? '').isNotEmpty) 'contact': user!.phoneNumber,
        },
      });
    } catch (_) {
      cubit.paymentFailed('Could not open the payment screen.');
    }
  }

  String _money(num v) => '₹${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

  /// Fits ANY image into a 1280x720 (16:9) banner without cutting it:
  /// the photo is shown fully in the middle and the empty sides are filled
  /// with a blurred copy of the same photo (like Swiggy / Zomato banners).
  Future<File> _fitTo169(String path) async {
    const w = 1280.0, h = 720.0;
    final bytes = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 2000);
    final img = (await codec.getNextFrame()).image;
    final iw = img.width.toDouble(), ih = img.height.toDouble();
    final src = Rect.fromLTWH(0, 0, iw, ih);
    const full = Rect.fromLTWH(0, 0, w, h);

    final rec = ui.PictureRecorder();
    final c = Canvas(rec, full);

    // blurred background (cover)
    final cover = math.max(w / iw, h / ih);
    final bg = Rect.fromCenter(
      center: const Offset(w / 2, h / 2),
      width: iw * cover,
      height: ih * cover,
    );
    c.saveLayer(full, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28));
    c.drawImageRect(img, src, bg, Paint());
    c.restore();
    c.drawRect(full, Paint()..color = Colors.black.withOpacity(.12));

    // full photo (contain)
    final fit = math.min(w / iw, h / ih);
    final fg = Rect.fromCenter(
      center: const Offset(w / 2, h / 2),
      width: iw * fit,
      height: ih * fit,
    );
    c.drawImageRect(img, src, fg, Paint()..filterQuality = FilterQuality.high);

    final out = await rec.endRecording().toImage(w.toInt(), h.toInt());
    final data = await out.toByteData(format: ui.ImageByteFormat.png);
    final file = File(
        '${Directory.systemTemp.path}/banner_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(data!.buffer.asUint8List());
    return file;
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      if (picked == null) return;

      final fitted = await _fitTo169(picked.path);
      if (!mounted) return;
      setState(() {
        _original = picked.path;
        _image = fitted;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not select the image'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  /// Optional: user wants to cut the photo themselves.
  Future<void> _cropImage() async {
    final path = _original;
    if (path == null) return;
    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: path,
        maxWidth: 1920,
        maxHeight: 1080,
        compressFormat: ImageCompressFormat.jpg,
        compressQuality: 90,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop banner',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.ratio16x9,
            lockAspectRatio: true,
            aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
          ),
          IOSUiSettings(
            title: 'Crop banner',
            aspectRatioLockEnabled: true,
            aspectRatioPresets: [CropAspectRatioPreset.ratio16x9],
          ),
        ],
      );
      if (cropped == null || !mounted) return;
      setState(() => _image = File(cropped.path));
    } catch (e) {
      debugPrint('Crop error: $e');
    }
  }

  Future<void> _payWithUpiApp(String upiId, num amount) async {
    final uri = Uri.parse(
      'upi://pay?pa=${Uri.encodeComponent(upiId)}'
          '&pn=${Uri.encodeComponent('DigitalAds')}'
          '&am=${amount.toStringAsFixed(2)}&cu=INR'
          '&tn=${Uri.encodeComponent('Home page banner')}',
    );
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No UPI app found. Copy the UPI ID and pay manually.'),
      ),
    );
  }

  /// Manual mode: pay by UPI, then type the transaction ID (UTR).
  Widget _manualCard({
    required BuildContext context,
    required SellerBannerState state,
    required bool isDark,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final settings = state.settings;
    return _card(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '2. Pay by UPI',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (!settings.isReady)
            const Text(
              'Banner booking is not open yet. Please try again later.',
              style: TextStyle(fontSize: 12.5, color: Colors.orange),
            )
          else ...[
            Row(
              children: [
                Text('Amount',
                    style: TextStyle(fontSize: 13, color: textSecondary)),
                const Spacer(),
                Text(
                  '${_money(settings.price!)} for '
                      '${BannerRepository.bannerDays} days',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D9E75),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_outlined,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      settings.upiId,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copy UPI ID',
                    icon: const Icon(Icons.copy_rounded,
                        size: 18, color: AppColors.primary),
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: settings.upiId));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('UPI ID copied')),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _image == null
                    ? () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text(
                          'First choose your banner image (step 1)')),
                )
                    : () => _payWithUpiApp(settings.upiId, settings.price!),
                icon: const Icon(Icons.payments_rounded, size: 20),
                label: Text('Pay ${_money(settings.price!)} with UPI app'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D9E75),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _utr,
              enabled: !state.submitting,
              textCapitalization: TextCapitalization.characters,
              style: TextStyle(color: textPrimary, fontSize: 14),
              decoration: InputDecoration(
                labelText: '3. UPI transaction ID (UTR)',
                helperText: 'Pay first, then enter the ID from GPay / PhonePe',
                prefixIcon: const Icon(Icons.receipt_long_outlined,
                    color: AppColors.primary, size: 20),
                filled: true,
                fillColor: isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: state.submitting
                    ? null
                    : () => context.read<SellerBannerCubit>().submitManual(
                  image: _image,
                  utr: _utr.text,
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppColors.primary.withOpacity(.45),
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
                      color: Colors.white, strokeWidth: 2.5),
                )
                    : const Text('Submit for approval',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return const Color(0xFF1D9E75);
      case 'rejected':
        return const Color(0xFFE24B4A);
      case 'expired':
        return Colors.grey;
      default:
        return Colors.orange;
    }
  }

  String _statusText(AppBanner b) {
    switch (b.displayStatus) {
      case 'active':
        return 'Live • ${b.daysLeft} day${b.daysLeft == 1 ? '' : 's'} left';
      case 'rejected':
        return 'Rejected';
      case 'expired':
        return 'Expired';
      default:
        return 'Waiting for approval';
    }
  }

  String _date(DateTime? d) {
    if (d == null) return '-';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Widget _card({required bool isDark, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 0.8,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final textPrimary =
    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
    isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return BlocConsumer<SellerBannerCubit, SellerBannerState>(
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
        if (!state.isError) {
          setState(() {
            _image = null;
            _original = null;
            _utr.clear();
          });
          FocusScope.of(context).unfocus();
        }
      },
      builder: (context, state) {
        final settings = state.settings;

        return Scaffold(
          backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF5F6FA),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Home Page Banner',
              style:
              TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(isDark ? .18 : .08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.campaign_rounded,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your banner is shown on the home page of nearby '
                              'users for ${BannerRepository.bannerDays} days. '
                              'When a user taps it, they see all your ads.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 1. Image
                _card(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '1. Banner image',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: state.submitting ? null : _pickImage,
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _image != null
                                ? Image.file(_image!, fit: BoxFit.cover)
                                : Container(
                              color: isDark
                                  ? AppColors.darkSurfaceVariant
                                  : AppColors.primarySurface,
                              child: const Column(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_rounded,
                                    size: 34,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Tap to choose any image\n(auto-fits banner size)',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_image != null) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: state.submitting ? null : _pickImage,
                              icon: const Icon(Icons.image_outlined, size: 18),
                              label: const Text('Change'),
                            ),
                            TextButton.icon(
                              onPressed: state.submitting ? null : _cropImage,
                              icon: const Icon(Icons.crop_rounded, size: 18),
                              label: const Text('Crop instead'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Pay
                if (settings.isManual)
                  _manualCard(
                    context: context,
                    state: state,
                    isDark: isDark,
                    textPrimary: textPrimary,
                    textSecondary: textSecondary,
                  )
                else
                  _card(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '2. Pay & publish',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!settings.isReady)
                          const Text(
                            'Banner booking is not open yet. Please try again '
                                'later.',
                            style:
                            TextStyle(fontSize: 12.5, color: Colors.orange),
                          )
                        else ...[
                          Row(
                            children: [
                              Text(
                                'Amount',
                                style: TextStyle(
                                    fontSize: 13, color: textSecondary),
                              ),
                              const Spacer(),
                              Text(
                                '${_money(settings.price!)} for '
                                    '${BannerRepository.bannerDays} days',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1D9E75),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: (state.submitting || _image == null)
                                  ? null
                                  : _pay,
                              icon: state.submitting
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                                  : const Icon(Icons.lock_rounded, size: 18),
                              label: Text(
                                'Pay ${_money(settings.price!)} & publish',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1D9E75),
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                const Color(0xFF1D9E75).withOpacity(.4),
                                disabledForegroundColor: Colors.white70,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _image == null
                                ? 'Choose your banner image first.'
                                : 'Pay with GPay, PhonePe, Paytm, any UPI app, '
                                'card or net banking. Your banner goes live '
                                'right after the payment.',
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.4,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),

                // My banners
                Text(
                  'My banners',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.banners.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'No banners yet',
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textHint,
                        ),
                      ),
                    ),
                  )
                else
                  ...state.banners.map(
                        (b) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              b.imageUrl,
                              width: 96,
                              height: 54,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 96,
                                height: 54,
                                color: Colors.grey.withOpacity(.2),
                                child: const Icon(
                                    Icons.image_not_supported_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _statusText(b),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _statusColor(b.displayStatus),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  b.displayStatus == 'rejected'
                                      ? b.rejectReason
                                      : (b.isLive
                                      ? 'Until ${_date(b.endAt)}'
                                      : '${_money(b.amount)} • '
                                      '${_date(b.createdAt)}'),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: textSecondary,
                                  ),
                                ),
                              ],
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