// import 'dart:async';
// import 'package:app_links/app_links.dart';
// import 'package:carousel_slider/carousel_slider.dart';
// import 'package:digitalads/data/repositories/ad_share_repository.dart';
// import 'package:digitalads/data/repositories/feed_repository.dart';
// import 'package:digitalads/data/services/location_service.dart';
// import 'package:digitalads/modules/user/screens/user_drawer.dart';
// import 'package:digitalads/modules/user/screens/wallet_screen.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:provider/provider.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../../../app/theme.dart';
// import '../../../core/ad_links.dart';
// import '../../../main.dart';
// import '../../admin/screens/product_status.dart';
// import 'ad_engagement_screen.dart';
// import 'ad_search_delegate.dart';
// import 'banner_carousel.dart';
// import 'bloc/feed/feed_bloc.dart';
// import 'bloc/feed/feed_event.dart';
// import 'bloc/feed/feed_state.dart';
// import 'bloc/share/ad_share_cubit.dart';
// import 'network_video_player.dart';
// // ════════════════════════════════════════════════════════════════════════
// // USER HOME SCREEN  (Round A: feed + location now handled by FeedBloc)
// // ════════════════════════════════════════════════════════════════════════
// class UserHomeScreen extends StatelessWidget {
//   const UserHomeScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (ctx) => FeedBloc(
//         repo: ctx.read<FeedRepository>(),
//         location: ctx.read<LocationService>(),
//       )..add(FeedStarted()),
//       child: const _UserHomeView(),
//     );
//   }
// }
//
// class _UserHomeView extends StatefulWidget {
//   const _UserHomeView();
//
//   @override
//   State<_UserHomeView> createState() => _UserHomeViewState();
// }
//
// class _UserHomeViewState extends State<_UserHomeView> {
//   // Handles links like https://<host>/ad/<adId>
//   static bool _initialLinkHandled = false;
//   StreamSubscription<Uri>? _linkSub;
//   String? _lastOpenedAdId;
//   DateTime? _lastOpenedAt;
//
//   @override
//   void initState() {
//     super.initState();
//     _initDeepLinks();
//   }
//
//   @override
//   void dispose() {
//     _linkSub?.cancel();
//     super.dispose();
//   }
//
//   Future<void> _initDeepLinks() async {
//     final appLinks = AppLinks();
//
//     try {
//       // App was launched by tapping a shared link.
//       if (!_initialLinkHandled) {
//         _initialLinkHandled = true;
//         final initial = await appLinks.getInitialLink();
//         if (initial != null) _openAdFromUri(initial);
//       }
//     } catch (e) {
//       debugPrint('Initial link error: $e');
//     }
//
//     // App was already running when a link was tapped.
//     _linkSub = appLinks.uriLinkStream.listen(
//       _openAdFromUri,
//       onError: (e) => debugPrint('Link stream error: $e'),
//     );
//   }
//
//   void _openAdFromUri(Uri uri) {
//     final adId = AdLinks.adIdFromUri(uri);
//     if (adId == null || !mounted) return;
//
//     // The same link can arrive twice (initial + stream) — open it once.
//     final now = DateTime.now();
//     if (_lastOpenedAdId == adId &&
//         _lastOpenedAt != null &&
//         now.difference(_lastOpenedAt!) < const Duration(seconds: 2)) {
//       return;
//     }
//     _lastOpenedAdId = adId;
//     _lastOpenedAt = now;
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => AdDetailScreen(adId: adId)),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeProvider>().isDark;
//
//     return Scaffold(
//       backgroundColor:
//       isDark ? AppColors.darkBackground : AppColors.background,
//       drawer: UserDrawer(),
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         elevation: 0,
//         title: const Text(
//           'DigitalAds',
//           style: TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.search_rounded, color: Colors.white),
//             onPressed: () {
//               showSearch(context: context, delegate: AdSearchDelegate());
//             },
//           ),
//           IconButton(
//             icon: const Icon(
//               Icons.account_balance_wallet_outlined,
//               color: Colors.white,
//             ),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const WalletScreen()),
//               );
//             },
//           ),
//         ],
//       ),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (context, state) {
//           if (state is FeedLoaded) {
//             return ListView.builder(
//               padding: const EdgeInsets.all(16),
//               // itemCount: state.ads.length,
//                 itemCount: state.ads.length + 1,
//                 itemBuilder: (context, index) {
//                   if (index == 0) {
//                     return BannerCarousel(
//                       onOpenAd: (adId) => Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => AdDetailScreen(adId: adId)),
//                       ),
//                     );
//                   }
//               // itemBuilder: (context, index) {
//                 final ad = state.ads[index];
//                 final imageUrls = List<String>.from(ad['imageUrls'] as List);
//                 final videoUrl = (ad['videoUrl'] ?? '').toString();
//                 final hasVideo = videoUrl.isNotEmpty;
//
//                 return _AdCard(
//                   key: ValueKey(ad['id']),
//                   ad: ad,
//                   imageUrls: imageUrls,
//                   videoUrl: hasVideo ? videoUrl : null,
//                   totalSlides: imageUrls.length + (hasVideo ? 1 : 0),
//                   isDark: isDark,
//                   onEnquire: () => _showEnquiryDialog(context, ad),
//                   onQuiz: () => _showQuizDialog(context, ad),
//                 );
//               },
//             );
//           }
//
//           if (state is FeedEmpty) {
//             return _EmptyState(
//               isDark: isDark,
//               icon: Icons.campaign_outlined,
//               message: 'No ads available right now',
//               subtitle: 'Check back later for local deals near you',
//             );
//           }
//
//           if (state is FeedError) {
//             return _EmptyState(
//               isDark: isDark,
//               icon: Icons.error_outline_rounded,
//               message: state.message,
//               subtitle: 'Please check your connection and try again',
//             );
//           }
//
//           return _AdListSkeleton(isDark: isDark);
//         },
//       ),
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // ENQUIRY + QUIZ DIALOGS (top-level so the home feed and AdDetailScreen
// // can both use them)
// // ════════════════════════════════════════════════════════════════════════
// void _showEnquiryDialog(BuildContext context, Map<String, dynamic> ad) {
//   final nameController = TextEditingController();
//   final phoneController = TextEditingController();
//   final messageController = TextEditingController();
//   final isDark = context.read<ThemeProvider>().isDark;
//
//   InputDecoration deco(String label, IconData icon) {
//     return InputDecoration(
//       labelText: label,
//       prefixIcon: Icon(icon, color: AppColors.primary),
//       filled: true,
//       fillColor:
//       isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(12),
//         borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
//       ),
//     );
//   }
//
//   final fieldStyle = TextStyle(
//     color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
//   );
//
//   showDialog(
//     context: context,
//     builder: (context) => AlertDialog(
//       backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//       ),
//       title: const Text(
//         'Send Enquiry',
//         style: TextStyle(
//           color: AppColors.primary,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//       content: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: nameController,
//               style: fieldStyle,
//               decoration: deco('Your Name', Icons.person_outline_rounded),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: phoneController,
//               keyboardType: TextInputType.phone,
//               style: fieldStyle,
//               decoration: deco('Phone Number', Icons.phone_outlined),
//             ),
//             const SizedBox(height: 12),
//             TextField(
//               controller: messageController,
//               maxLines: 3,
//               style: fieldStyle,
//               decoration: deco('Message', Icons.message_outlined),
//             ),
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: Text(
//             'Cancel',
//             style: TextStyle(
//               color: isDark
//                   ? AppColors.darkTextSecondary
//                   : AppColors.textSecondary,
//             ),
//           ),
//         ),
//         ElevatedButton(
//           onPressed: () async {
//             if (nameController.text.isEmpty ||
//                 phoneController.text.isEmpty) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Please fill name and phone!'),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//               return;
//             }
//
//             await FirebaseDatabase.instance.ref('enquiries').push().set({
//               'adId': ad['id'],
//               'adTitle': ad['title'],
//               'adminId': ad['adminId'],
//               'userName': nameController.text.trim(),
//               'userPhone': phoneController.text.trim(),
//               'message': messageController.text.trim(),
//               'userId': FirebaseAuth.instance.currentUser!.uid,
//               'createdAt': DateTime.now().toIso8601String(),
//             });
//
//             if (context.mounted) {
//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text('Enquiry Sent Successfully!'),
//                   backgroundColor: Color(0xFF1D9E75),
//                 ),
//               );
//             }
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.primary,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//           child: const Text('Send', style: TextStyle(color: Colors.white)),
//         ),
//       ],
//     ),
//   );
// }
//
// Future<void> _showQuizDialog(
//     BuildContext context,
//     Map<String, dynamic> ad,
//     ) async {
//   final adId = ad['id'];
//   final userId = FirebaseAuth.instance.currentUser!.uid;
//
//   if (adId != null) {
//     final attemptSnap = await FirebaseDatabase.instance
//         .ref('ads/$adId/quizAttempts/$userId')
//         .get();
//     if (attemptSnap.exists) {
//       if (context.mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("You've already attempted this quiz!"),
//             backgroundColor: Colors.orange,
//           ),
//         );
//       }
//       return;
//     }
//   }
//
//   if (!context.mounted) return;
//
//   final quiz = Map<String, dynamic>.from(ad['quiz'] as Map);
//   final List<dynamic> options = quiz['options'];
//   int selectedIndex = -1;
//   final isDark = context.read<ThemeProvider>().isDark;
//
//   showDialog(
//     context: context,
//     builder: (context) => StatefulBuilder(
//       builder: (context, setDialogState) => AlertDialog(
//         backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
//         title: const Text(
//           '📝 Quiz Time!',
//           style: TextStyle(
//             color: AppColors.primary,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               quiz['question'] ?? '',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: isDark
//                     ? AppColors.darkTextPrimary
//                     : AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 16),
//             ...List.generate(
//               options.length,
//                   (index) => GestureDetector(
//                 onTap: () {
//                   setDialogState(() => selectedIndex = index);
//                 },
//                 child: Container(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: selectedIndex == index
//                         ? AppColors.primarySurface
//                         : (isDark
//                         ? AppColors.darkSurfaceVariant
//                         : AppColors.surfaceVariant),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: selectedIndex == index
//                           ? AppColors.primary
//                           : (isDark ? AppColors.darkBorder : AppColors.border),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         selectedIndex == index
//                             ? Icons.check_circle
//                             : Icons.circle_outlined,
//                         color: selectedIndex == index
//                             ? AppColors.primary
//                             : (isDark
//                             ? AppColors.darkTextSecondary
//                             : AppColors.textHint),
//                         size: 20,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         options[index].toString(),
//                         style: TextStyle(
//                           color: isDark
//                               ? AppColors.darkTextPrimary
//                               : AppColors.textPrimary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'Cancel',
//               style: TextStyle(
//                 color: isDark
//                     ? AppColors.darkTextSecondary
//                     : AppColors.textSecondary,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: selectedIndex == -1
//                 ? null
//                 : () async {
//               int correctIndex = quiz['correctIndex'] ?? 0;
//               bool isCorrect = selectedIndex == correctIndex;
//
//               if (adId != null) {
//                 await FirebaseDatabase.instance
//                     .ref('ads/$adId/quizAttempts/$userId')
//                     .set({
//                   'selectedIndex': selectedIndex,
//                   'correct': isCorrect,
//                   'attemptedAt': DateTime.now().toIso8601String(),
//                 });
//               }
//
//               if (isCorrect) {
//                 DatabaseReference pointsRef = FirebaseDatabase.instance
//                     .ref('users/$userId/points');
//
//                 final snapshot = await pointsRef.get();
//                 int currentPoints =
//                 snapshot.exists ? (snapshot.value as int) : 0;
//
//                 await pointsRef.set(currentPoints + 10);
//
//                 if (context.mounted) {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content: Text('🎉 Correct! You earned 10 points!'),
//                       backgroundColor: Color(0xFF1D9E75),
//                     ),
//                   );
//                 }
//               } else {
//                 if (context.mounted) {
//                   Navigator.pop(context);
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     const SnackBar(
//                       content:
//                       Text('❌ Wrong Answer! Better luck next time!'),
//                       backgroundColor: Colors.red,
//                     ),
//                   );
//                 }
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primary,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'Submit',
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // AD DETAIL — opened from a shared link (https://<host>/ad/<adId>)
// // ════════════════════════════════════════════════════════════════════════
// class AdDetailScreen extends StatefulWidget {
//   final String adId;
//
//   const AdDetailScreen({super.key, required this.adId});
//
//   @override
//   State<AdDetailScreen> createState() => _AdDetailScreenState();
// }
//
// class _AdDetailScreenState extends State<AdDetailScreen> {
//   late final Future<Map<String, dynamic>?> _future = _load();
//
//   Future<Map<String, dynamic>?> _load() async {
//     final snap =
//     await FirebaseDatabase.instance.ref('ads/${widget.adId}').get();
//
//     if (!snap.exists || snap.value is! Map) return null;
//
//     final ad = Map<String, dynamic>.from(snap.value as Map);
//     ad['id'] = widget.adId;
//
//     // Distance from the current user (same as the home feed).
//     double distance = 999999;
//     try {
//       final uid = FirebaseAuth.instance.currentUser?.uid;
//       if (uid != null && ad['latitude'] != null && ad['longitude'] != null) {
//         final userSnap =
//         await FirebaseDatabase.instance.ref('users/$uid').get();
//         if (userSnap.exists && userSnap.value is Map) {
//           final user = Map<String, dynamic>.from(userSnap.value as Map);
//           final lat = (user['latitude'] as num?)?.toDouble();
//           final lng = (user['longitude'] as num?)?.toDouble();
//           if (lat != null && lng != null) {
//             distance = Geolocator.distanceBetween(
//               lat,
//               lng,
//               (ad['latitude'] as num).toDouble(),
//               (ad['longitude'] as num).toDouble(),
//             ) /
//                 1000;
//           }
//         }
//       }
//     } catch (_) {}
//     ad['distance'] = distance;
//
//     return ad;
//   }
//
//   List<String> _imageUrls(Map<String, dynamic> ad) {
//     List<String> imageUrls = [];
//     if (ad['imageUrls'] != null) {
//       if (ad['imageUrls'] is List) {
//         imageUrls = List<String>.from(ad['imageUrls']);
//       } else if (ad['imageUrls'] is Map) {
//         imageUrls = Map<dynamic, dynamic>.from(ad['imageUrls'])
//             .values
//             .map((e) => e.toString())
//             .toList();
//       }
//     }
//     if (ad['imageUrl'] != null && ad['imageUrl'].toString().isNotEmpty) {
//       imageUrls.add(ad['imageUrl'].toString());
//     }
//     return imageUrls;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = context.watch<ThemeProvider>().isDark;
//
//     return Scaffold(
//       backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         elevation: 0,
//         title: const Text(
//           'Ad',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//       ),
//       body: FutureBuilder<Map<String, dynamic>?>(
//         future: _future,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(color: AppColors.primary),
//             );
//           }
//
//           final ad = snapshot.data;
//
//           if (snapshot.hasError || ad == null) {
//             return _EmptyState(
//               isDark: isDark,
//               icon: Icons.link_off_rounded,
//               message: 'This ad is no longer available',
//               subtitle: 'The seller may have removed it',
//             );
//           }
//
//           final imageUrls = _imageUrls(ad);
//           final String? videoUrl = ad['videoUrl']?.toString();
//           final hasVideo = videoUrl != null && videoUrl.isNotEmpty;
//
//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: _AdCard(
//               key: ValueKey(ad['id']),
//               ad: ad,
//               imageUrls: imageUrls,
//               videoUrl: hasVideo ? videoUrl : null,
//               totalSlides: imageUrls.length + (hasVideo ? 1 : 0),
//               isDark: isDark,
//               onEnquire: () => _showEnquiryDialog(context, ad),
//               onQuiz: () => _showQuizDialog(context, ad),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // AD CARD — with carousel + dots indicator + like/comment/views/share/whatsapp
// // ════════════════════════════════════════════════════════════════════════
// class _AdCard extends StatefulWidget {
//   final Map<String, dynamic> ad;
//   final List<String> imageUrls;
//   final String? videoUrl;
//   final int totalSlides;
//   final bool isDark;
//   final VoidCallback onEnquire;
//   final VoidCallback onQuiz;
//
//   const _AdCard({
//     super.key,
//     required this.ad,
//     required this.imageUrls,
//     required this.videoUrl,
//     required this.totalSlides,
//     required this.isDark,
//     required this.onEnquire,
//     required this.onQuiz,
//   });
//
//   @override
//   State<_AdCard> createState() => _AdCardState();
// }
//
// class _AdCardState extends State<_AdCard> {
//   int _currentSlide = 0;
//   String? _adminPhone;
//
//   /// WhatsApp number the seller added to this ad (optional).
//   /// The WhatsApp button only shows when this is set.
//   String get _whatsappNumber =>
//       (widget.ad['whatsapp'] ?? '').toString().trim();
//
//   @override
//   void initState() {
//     super.initState();
//     _loadAdminPhone();
//     _recordView();
//   }
//
//   /// Looks for a phone number under several common key names.
//   String? _pickPhone(Map? data) {
//     if (data == null) return null;
//     const keys = [
//       'phone',
//       'mobile',
//       'phoneNumber',
//       'mobileNumber',
//       'contact',
//     ];
//     for (final k in keys) {
//       final v = data[k]?.toString().trim() ?? '';
//       if (v.isNotEmpty) return v;
//     }
//     return null;
//   }
//
//   Future<void> _loadAdminPhone() async {
//     // 1. Phone stored directly on the ad.
//     final fromAd = _pickPhone(widget.ad);
//     if (fromAd != null) {
//       if (mounted) setState(() => _adminPhone = fromAd);
//       return;
//     }
//
//     final adminId = widget.ad['adminId'];
//     if (adminId == null) return;
//
//     // 2. Each path has its own try/catch, so one failing path
//     //    (e.g. permission-denied) doesn't stop the others.
//     for (final path in ['admins', 'sellers', 'users']) {
//       try {
//         final snap =
//         await FirebaseDatabase.instance.ref('$path/$adminId').get();
//         if (snap.exists && snap.value is Map) {
//           final phone = _pickPhone(snap.value as Map);
//           if (phone != null) {
//             if (mounted) setState(() => _adminPhone = phone);
//             return;
//           }
//         }
//       } catch (e) {
//         debugPrint('Phone load failed for $path/$adminId: $e');
//       }
//     }
//     debugPrint('No phone found for adminId=$adminId');
//   }
//
//   /// Records this user as having seen the ad, once. Doesn't overwrite an
//   /// existing view (so the first-seen timestamp is preserved and repeat
//   /// scroll-throughs don't count as new views).
//   Future<void> _recordView() async {
//     final adId = widget.ad['id'];
//     if (adId == null) return;
//
//     final userId = FirebaseAuth.instance.currentUser?.uid;
//     if (userId == null) return;
//
//     try {
//       final viewRef = FirebaseDatabase.instance.ref('ads/$adId/views/$userId');
//       final existing = await viewRef.get();
//       if (!existing.exists) {
//         await viewRef.set(DateTime.now().toIso8601String());
//       }
//     } catch (_) {
//       // Non-critical — a missed view record shouldn't disrupt the feed.
//     }
//   }
//
//   Future<void> _openWhatsApp() async {
//     if (_whatsappNumber.isEmpty) return;
//
//     final title = widget.ad['title'] ?? 'your ad';
//     final message =
//         "Hi, I'm interested in \"$title\" that I saw on DigitalAds.";
//
//     // Digits only. 10-digit Indian numbers get the 91 country code.
//     var phone = _whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
//     if (phone.length == 10) {
//       phone = '91$phone';
//     } else if (phone.length == 11 && phone.startsWith('0')) {
//       phone = '91${phone.substring(1)}';
//     }
//
//     final encoded = Uri.encodeComponent(message);
//
//     // whatsapp:// opens the chat directly. wa.me is only the fallback
//     // (it can show the "isn't on WhatsApp" invite screen).
//     final appUri = Uri.parse('whatsapp://send?phone=$phone&text=$encoded');
//     final webUri = Uri.parse('https://wa.me/$phone?text=$encoded');
//
//     try {
//       bool opened = false;
//       try {
//         opened = await launchUrl(
//           appUri,
//           mode: LaunchMode.externalApplication,
//         );
//       } catch (_) {
//         opened = false;
//       }
//       if (!opened) {
//         opened = await launchUrl(
//           webUri,
//           mode: LaunchMode.externalApplication,
//         );
//       }
//       if (!opened && mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Could not open WhatsApp'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       debugPrint('WhatsApp launch error: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Could not open WhatsApp'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }
//
//   void _shareAd() {
//     final title = widget.ad['title'] ?? 'Check this out';
//     final description = widget.ad['description'] ?? '';
//     final offer = widget.ad['offer'];
//
//     final text = StringBuffer()
//       ..writeln(title)
//       ..writeln()
//       ..writeln(description);
//
//     if (offer != null && offer.toString().isNotEmpty) {
//       text.writeln();
//       text.writeln('🎯 Offer: $offer');
//     }
//
//     final shareAdId = widget.ad['id'];
//     if (shareAdId != null) {
//       text.writeln();
//       text.writeln('🔗 View this ad:');
//       text.writeln(AdLinks.adUrl(shareAdId.toString()));
//     }
//
//     text.writeln();
//     text.writeln('Seen on DigitalAds');
//
//     Share.share(text.toString());
//   }
//
//   void _openComments() {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) =>
//           _CommentsSheet(adId: widget.ad['id'], isDark: widget.isDark),
//     );
//   }
//
//   void _showLikers() {
//     final adId = widget.ad['id'];
//     if (adId == null) return;
//     AdEngagementSheets.showLikes(context, adId: adId, isDark: widget.isDark);
//   }
//
//   void _showViewers() {
//     final adId = widget.ad['id'];
//     if (adId == null) return;
//     AdEngagementSheets.showViews(context, adId: adId, isDark: widget.isDark);
//   }
//
//   Future<void> _toggleLike() async {
//     final adId = widget.ad['id'];
//     if (adId == null) return;
//
//     final userId = FirebaseAuth.instance.currentUser!.uid;
//     final likeRef = FirebaseDatabase.instance.ref('ads/$adId/likes/$userId');
//     final snapshot = await likeRef.get();
//
//     if (snapshot.exists) {
//       await likeRef.remove();
//     } else {
//       await likeRef.set(true);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final ad = widget.ad;
//     final isDark = widget.isDark;
//     final double distance = ad['distance'] as double;
//     final bool isSold = ProductStatus.isSold(ad);
//     final adId = ad['id'];
//     final userId = FirebaseAuth.instance.currentUser!.uid;
//
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: isDark ? AppColors.darkSurface : AppColors.surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: isDark ? AppColors.darkBorder : AppColors.border,
//           width: 0.8,
//         ),
//         boxShadow: isDark
//             ? []
//             : [
//           BoxShadow(
//             color: AppColors.primaryDeep.withOpacity(0.04),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Carousel with dots ──────────────────────────────
//           Stack(
//             children: [
//               ClipRRect(
//                 borderRadius: const BorderRadius.vertical(
//                   top: Radius.circular(16),
//                 ),
//                 child: CarouselSlider(
//                   options: CarouselOptions(
//                     height: 220,
//                     viewportFraction: 1.0,
//                     enableInfiniteScroll: false,
//                     enlargeCenterPage: false,
//                     onPageChanged: (index, reason) {
//                       setState(() => _currentSlide = index);
//                     },
//                   ),
//                   items: [
//                     ...widget.imageUrls.map(
//                           (url) =>
//                           _NetworkImageWithShimmer(url: url, isDark: isDark),
//                     ),
//                     if (widget.videoUrl != null)
//                       NetworkVideoPlayer(videoUrl: widget.videoUrl!),
//                   ],
//                 ),
//               ),
//
//               // SOLD overlay
//               if (isSold)
//                 Positioned.fill(
//                   child: IgnorePointer(
//                     child: ClipRRect(
//                       borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(16),
//                       ),
//                       child: Container(
//                         color: Colors.black.withOpacity(0.45),
//                         alignment: Alignment.center,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 22,
//                             vertical: 8,
//                           ),
//                           decoration: BoxDecoration(
//                             border: Border.all(color: Colors.white, width: 2),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Text(
//                             'SOLD',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 22,
//                               fontWeight: FontWeight.w800,
//                               letterSpacing: 3,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//
//               // Distance badge
//               Positioned(
//                 top: 10,
//                 left: 10,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 5,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.55),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(
//                         Icons.location_on,
//                         size: 12,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 3),
//                       Text(
//                         distance < 1
//                             ? "${(distance * 1000).toStringAsFixed(0)} m"
//                             : "${distance.toStringAsFixed(1)} km",
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 11,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//               // ── Dots indicator (Amazon style) ──────────────
//               if (widget.totalSlides > 1)
//                 Positioned(
//                   bottom: 10,
//                   left: 0,
//                   right: 0,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(widget.totalSlides, (index) {
//                       final isActive = index == _currentSlide;
//                       return AnimatedContainer(
//                         duration: const Duration(milliseconds: 220),
//                         margin: const EdgeInsets.symmetric(horizontal: 3),
//                         width: isActive ? 16 : 6,
//                         height: 6,
//                         decoration: BoxDecoration(
//                           color: isActive
//                               ? Colors.white
//                               : Colors.white.withOpacity(0.5),
//                           borderRadius: BorderRadius.circular(3),
//                         ),
//                       );
//                     }),
//                   ),
//                 ),
//
//               // Slide count badge (1/4 style) — top right
//               if (widget.totalSlides > 1)
//                 Positioned(
//                   top: 10,
//                   right: 10,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.black.withOpacity(0.55),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       '${_currentSlide + 1}/${widget.totalSlides}',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//
//           // ── Content ──────────────────────────────────────────
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: Text(
//                         ad['title'] ?? '',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: isDark
//                               ? AppColors.darkTextPrimary
//                               : AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     ProductStatusChip(isSold: isSold),
//                   ],
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   ad['description'] ?? '',
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: isDark
//                         ? AppColors.darkTextSecondary
//                         : AppColors.textSecondary,
//                     height: 1.4,
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 if (ad['offer'] != null && ad['offer'] != '') ...[
//                   const SizedBox(height: 10),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 5,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.primarySurface,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Text(
//                       '🎯 ${ad['offer']}',
//                       style: const TextStyle(
//                         color: AppColors.primaryDark,
//                         fontWeight: FontWeight.w600,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 ],
//                 const SizedBox(height: 10),
//                 Row(
//                   children: [
//                     Icon(
//                       Icons.place_outlined,
//                       size: 15,
//                       color: isDark
//                           ? AppColors.darkTextSecondary
//                           : AppColors.textHint,
//                     ),
//                     const SizedBox(width: 3),
//                     Expanded(
//                       child: Text(
//                         ad['location'] ?? '',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: isDark
//                               ? AppColors.darkTextSecondary
//                               : AppColors.textHint,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ),
//                   ],
//                 ),
//
//                 // ── Phone number shown directly in the post ──
//                 if (_adminPhone != null && _adminPhone!.isNotEmpty) ...[
//                   const SizedBox(height: 6),
//                   Row(
//                     children: [
//                       const Icon(
//                         Icons.phone_outlined,
//                         size: 15,
//                         color: AppColors.primary,
//                       ),
//                       const SizedBox(width: 3),
//                       Expanded(
//                         child: Text(
//                           _adminPhone!,
//                           style: TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: isDark
//                                 ? AppColors.darkTextPrimary
//                                 : AppColors.textPrimary,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//
//                 const SizedBox(height: 12),
//
//                 // ── Like / Comment / Views / Share / WhatsApp row ──────
//                 if (adId != null)
//                   StreamBuilder<DatabaseEvent>(
//                     stream: FirebaseDatabase.instance
//                         .ref('ads/$adId/likes')
//                         .onValue,
//                     builder: (context, likeSnap) {
//                       int likeCount = 0;
//                       bool isLiked = false;
//
//                       if (likeSnap.hasData &&
//                           likeSnap.data!.snapshot.value != null) {
//                         final likesMap = Map<dynamic, dynamic>.from(
//                           likeSnap.data!.snapshot.value as Map,
//                         );
//                         likeCount = likesMap.length;
//                         isLiked = likesMap.containsKey(userId);
//                       }
//
//                       final hintColor = isDark
//                           ? AppColors.darkTextSecondary
//                           : AppColors.textHint;
//                       final labelColor = isDark
//                           ? AppColors.darkTextSecondary
//                           : AppColors.textSecondary;
//
//                       return Row(
//                         children: [
//                           // Heart icon toggles YOUR like. The count next to
//                           // it is a separate tap target that opens "who
//                           // liked this" — same as tapping Instagram's
//                           // like count under a post.
//                           _likeAction(
//                             isLiked: isLiked,
//                             likeCount: likeCount,
//                             hintColor: hintColor,
//                             labelColor: labelColor,
//                             onToggle: _toggleLike,
//                             onShowLikers: _showLikers,
//                           ),
//                           const SizedBox(width: 10),
//                           StreamBuilder<DatabaseEvent>(
//                             stream: FirebaseDatabase.instance
//                                 .ref('ads/$adId/comments')
//                                 .onValue,
//                             builder: (context, commentSnap) {
//                               int commentCount = 0;
//                               if (commentSnap.hasData &&
//                                   commentSnap.data!.snapshot.value != null) {
//                                 commentCount = Map<dynamic, dynamic>.from(
//                                   commentSnap.data!.snapshot.value as Map,
//                                 ).length;
//                               }
//                               return _actionIcon(
//                                 icon: Icons.chat_bubble_outline_rounded,
//                                 color: hintColor,
//                                 labelColor: labelColor,
//                                 label:
//                                 commentCount > 0 ? '$commentCount' : '',
//                                 onTap: _openComments,
//                               );
//                             },
//                           ),
//                           const SizedBox(width: 10),
//                           StreamBuilder<DatabaseEvent>(
//                             stream: FirebaseDatabase.instance
//                                 .ref('ads/$adId/views')
//                                 .onValue,
//                             builder: (context, viewSnap) {
//                               int viewCount = 0;
//                               if (viewSnap.hasData &&
//                                   viewSnap.data!.snapshot.value != null) {
//                                 viewCount = Map<dynamic, dynamic>.from(
//                                   viewSnap.data!.snapshot.value as Map,
//                                 ).length;
//                               }
//                               return _actionIcon(
//                                 icon: Icons.visibility_outlined,
//                                 color: hintColor,
//                                 labelColor: labelColor,
//                                 label: viewCount > 0 ? '$viewCount' : 'Views',
//                                 onTap: _showViewers,
//                               );
//                             },
//                           ),
//                           const SizedBox(width: 6),
//                           // Share icon + live share count (AdShareCubit)
//                           BlocProvider(
//                             create: (ctx) => AdShareCubit(
//                               adId: adId.toString(),
//                               repo: ctx.read<AdShareRepository>(),
//                             ),
//                             child: BlocBuilder<AdShareCubit, int>(
//                               builder: (context, shareCount) {
//                                 return _actionIcon(
//                                   icon: Icons.share_outlined,
//                                   color: hintColor,
//                                   labelColor: labelColor,
//                                   label: shareCount > 0 ? '$shareCount' : '',
//                                   onTap: () {
//                                     context.read<AdShareCubit>().recordShare();
//                                     _shareAd();
//                                   },
//                                 );
//                               },
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.send_rounded),
//                             tooltip: 'Enquire Now',
//                             onPressed: widget.onEnquire,
//                           ),
//                           if (_whatsappNumber.isNotEmpty)
//                             GestureDetector(
//                               onTap: _openWhatsApp,
//                               child: Container(
//                                 padding: const EdgeInsets.all(8),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFF25D366)
//                                       .withOpacity(.12),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: const FaIcon(
//                                   FontAwesomeIcons.whatsapp,
//                                   color: Color(0xFF25D366),
//                                   size: 24.0,
//                                 ),
//                               ),
//                             ),
//                         ],
//                       );
//                     },
//                   ),
//
//                 const SizedBox(height: 12),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     if (ad['quiz'] != null)
//                       Builder(
//                         builder: (context) {
//                           final quiz = Map<String, dynamic>.from(
//                             ad['quiz'] as Map,
//                           );
//                           if (quiz['question'] == null ||
//                               quiz['question'] == '') {
//                             return const SizedBox();
//                           }
//
//                           if (adId == null) {
//                             return Padding(
//                               padding: const EdgeInsets.only(left: 8),
//                               child: OutlinedButton.icon(
//                                 onPressed: widget.onQuiz,
//                                 icon:
//                                 const Icon(Icons.quiz_outlined, size: 15),
//                                 label: const Text('Quiz'),
//                                 style: OutlinedButton.styleFrom(
//                                   foregroundColor: AppColors.primary,
//                                   side: const BorderSide(
//                                     color: AppColors.primary,
//                                     width: 1.2,
//                                   ),
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 14,
//                                     vertical: 10,
//                                   ),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(10),
//                                   ),
//                                   textStyle: const TextStyle(
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }
//
//                           return StreamBuilder<DatabaseEvent>(
//                             stream: FirebaseDatabase.instance
//                                 .ref('ads/$adId/quizAttempts/$userId')
//                                 .onValue,
//                             builder: (context, attemptSnap) {
//                               final attempted = attemptSnap.hasData &&
//                                   attemptSnap.data!.snapshot.value != null;
//
//                               bool? wasCorrect;
//                               if (attempted) {
//                                 final data = Map<String, dynamic>.from(
//                                   attemptSnap.data!.snapshot.value as Map,
//                                 );
//                                 wasCorrect = data['correct'] == true;
//                               }
//
//                               return Padding(
//                                 padding: const EdgeInsets.only(left: 8),
//                                 child: OutlinedButton.icon(
//                                   onPressed: attempted ? null : widget.onQuiz,
//                                   icon: Icon(
//                                     attempted
//                                         ? (wasCorrect == true
//                                         ? Icons.check_circle_rounded
//                                         : Icons.quiz_outlined)
//                                         : Icons.quiz_outlined,
//                                     size: 15,
//                                   ),
//                                   label: Text(
//                                     attempted ? 'Attempted' : 'Quiz',
//                                   ),
//                                   style: OutlinedButton.styleFrom(
//                                     foregroundColor: attempted
//                                         ? (isDark
//                                         ? AppColors.darkTextSecondary
//                                         : AppColors.textHint)
//                                         : AppColors.primary,
//                                     disabledForegroundColor: isDark
//                                         ? AppColors.darkTextSecondary
//                                         : AppColors.textHint,
//                                     side: BorderSide(
//                                       color: attempted
//                                           ? (isDark
//                                           ? AppColors.darkBorder
//                                           : AppColors.border)
//                                           : AppColors.primary,
//                                       width: 1.2,
//                                     ),
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 14,
//                                       vertical: 10,
//                                     ),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                     textStyle: const TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             },
//                           );
//                         },
//                       ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// Heart icon = tap to like/unlike (your own action).
//   /// Count text next to it = tap to see who liked (separate target).
//   Widget _likeAction({
//     required bool isLiked,
//     required int likeCount,
//     required Color hintColor,
//     required Color labelColor,
//     required VoidCallback onToggle,
//     required VoidCallback onShowLikers,
//   }) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         InkWell(
//           onTap: onToggle,
//           borderRadius: BorderRadius.circular(20),
//           child: Padding(
//             padding: const EdgeInsets.all(4),
//             child: Icon(
//               isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
//               size: 18,
//               color: isLiked ? const Color(0xFFE24B4A) : hintColor,
//             ),
//           ),
//         ),
//         const SizedBox(width: 2),
//         InkWell(
//           onTap: likeCount > 0 ? onShowLikers : onToggle,
//           borderRadius: BorderRadius.circular(8),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
//             child: Text(
//               likeCount > 0 ? '$likeCount' : 'Like',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: labelColor,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _actionIcon({
//     required IconData icon,
//     required Color color,
//     required Color labelColor,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(8),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 18, color: color),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: labelColor,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // COMMENTS BOTTOM SHEET — post / edit / delete / view
// // ════════════════════════════════════════════════════════════════════════
// class _CommentsSheet extends StatefulWidget {
//   final String adId;
//   final bool isDark;
//
//   const _CommentsSheet({
//     required this.adId,
//     required this.isDark,
//   });
//
//   @override
//   State<_CommentsSheet> createState() => _CommentsSheetState();
// }
//
// class _CommentsSheetState extends State<_CommentsSheet> {
//   final _commentController = TextEditingController();
//
//   bool _isSending = false;
//   String? _editingCommentId;
//
//   @override
//   void dispose() {
//     _commentController.dispose();
//     super.dispose();
//   }
//
//   // ── POST / UPDATE COMMENT ────────────────────────────────────────────
//
//   Future<void> _postComment() async {
//     final text = _commentController.text.trim();
//
//     if (text.isEmpty) return;
//
//     final currentUser = FirebaseAuth.instance.currentUser;
//
//     if (currentUser == null) {
//       _showMessage('Please login to comment.');
//       return;
//     }
//
//     setState(() {
//       _isSending = true;
//     });
//
//     try {
//       final uid = currentUser.uid;
//
//       // Edit existing comment
//       if (_editingCommentId != null) {
//         await FirebaseDatabase.instance
//             .ref('ads/${widget.adId}/comments/$_editingCommentId')
//             .update({
//           'text': text,
//           'updatedAt': DateTime.now().toIso8601String(),
//         });
//
//         _commentController.clear();
//
//         setState(() {
//           _editingCommentId = null;
//         });
//
//         _showMessage('Comment updated.');
//         return;
//       }
//
//       // Get user name
//       String userName = 'User';
//
//       final userSnap =
//       await FirebaseDatabase.instance.ref('users/$uid/name').get();
//
//       if (userSnap.exists && userSnap.value != null) {
//         userName = userSnap.value.toString();
//       }
//
//       // Create new comment
//       await FirebaseDatabase.instance
//           .ref('ads/${widget.adId}/comments')
//           .push()
//           .set({
//         'userId': uid,
//         'userName': userName,
//         'text': text,
//         'createdAt': DateTime.now().toIso8601String(),
//       });
//
//       _commentController.clear();
//     } catch (e) {
//       debugPrint('Comment error: $e');
//
//       _showMessage(
//         'Unable to post comment.',
//         isError: true,
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSending = false;
//         });
//       }
//     }
//   }
//
//   // ── EDIT ─────────────────────────────────────────────────────────────
//
//   void _startEditComment(String commentId, String text) {
//     setState(() {
//       _editingCommentId = commentId;
//       _commentController.text = text;
//     });
//
//     // Cursor at end
//     _commentController.selection = TextSelection.fromPosition(
//       TextPosition(offset: _commentController.text.length),
//     );
//   }
//
//   void _cancelEdit() {
//     setState(() {
//       _editingCommentId = null;
//       _commentController.clear();
//     });
//   }
//
//   // ── DELETE ───────────────────────────────────────────────────────────
//
//   Future<void> _deleteComment(String commentId) async {
//     try {
//       await FirebaseDatabase.instance
//           .ref('ads/${widget.adId}/comments/$commentId')
//           .remove();
//
//       if (_editingCommentId == commentId) {
//         _editingCommentId = null;
//         _commentController.clear();
//       }
//
//       _showMessage('Comment deleted.');
//     } catch (e) {
//       debugPrint('Delete comment error: $e');
//
//       _showMessage(
//         'Unable to delete comment.',
//         isError: true,
//       );
//     }
//   }
//
//   Future<void> _confirmDeleteComment(String commentId) async {
//     final isDark = widget.isDark;
//
//     final shouldDelete = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) {
//         return AlertDialog(
//           backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
//           title: Text(
//             'Delete comment?',
//             style: TextStyle(
//               color:
//               isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           content: Text(
//             'Are you sure you want to delete this comment?',
//             style: TextStyle(
//               color: isDark
//                   ? AppColors.darkTextSecondary
//                   : AppColors.textSecondary,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext, false),
//               child: Text(
//                 'Cancel',
//                 style: TextStyle(
//                   color: isDark
//                       ? AppColors.darkTextSecondary
//                       : AppColors.textSecondary,
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: () => Navigator.pop(dialogContext, true),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   color: AppColors.error,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//
//     if (shouldDelete == true) {
//       await _deleteComment(commentId);
//     }
//   }
//
//   // ── HELPERS ──────────────────────────────────────────────────────────
//
//   String _timeAgo(String raw) {
//     try {
//       final date = DateTime.parse(raw);
//       final diff = DateTime.now().difference(date);
//
//       if (diff.inSeconds < 10) return 'just now';
//       if (diff.inMinutes < 1) return '${diff.inSeconds}s ago';
//       if (diff.inHours < 1) return '${diff.inMinutes}m ago';
//       if (diff.inDays < 1) return '${diff.inHours}h ago';
//       if (diff.inDays < 7) return '${diff.inDays}d ago';
//
//       return '${date.day}/${date.month}/${date.year}';
//     } catch (_) {
//       return '';
//     }
//   }
//
//   void _showMessage(
//       String message, {
//         bool isError = false,
//       }) {
//     if (!mounted) return;
//
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: isError ? AppColors.error : AppColors.primary,
//           behavior: SnackBarBehavior.floating,
//           margin: const EdgeInsets.all(16),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//         ),
//       );
//   }
//
//   // ── COMMENT ITEM ─────────────────────────────────────────────────────
//
//   Widget _buildCommentItem(
//       BuildContext context,
//       String commentId,
//       Map<String, dynamic> c,
//       ) {
//     final isDark = widget.isDark;
//
//     final currentUid = FirebaseAuth.instance.currentUser?.uid;
//     final commentUserId = (c['userId'] ?? '').toString();
//     final userName = (c['userName'] ?? 'User').toString();
//     final commentText = (c['text'] ?? '').toString();
//     final createdAt = (c['createdAt'] ?? '').toString();
//
//     final isMyComment = currentUid != null && currentUid == commentUserId;
//
//     final primaryText =
//     isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Avatar
//           CircleAvatar(
//             radius: 16,
//             backgroundColor: AppColors.primarySurface,
//             child: Text(
//               userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : 'U',
//               style: const TextStyle(
//                 fontSize: 12,
//                 fontWeight: FontWeight.bold,
//                 color: AppColors.primary,
//               ),
//             ),
//           ),
//
//           const SizedBox(width: 10),
//
//           // Content
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Name + time + menu
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     // Expanded (instead of a fixed-width SizedBox) so the menu
//                     // button always sits at the right edge on any screen size.
//                     Expanded(
//                       child: Row(
//                         children: [
//                           Flexible(
//                             child: Text(
//                               userName,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: TextStyle(
//                                 fontSize: 12.5,
//                                 fontWeight: FontWeight.w700,
//                                 color: primaryText,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 6),
//                           Text(
//                             _timeAgo(createdAt),
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: isDark
//                                   ? AppColors.darkTextSecondary
//                                   : Colors.grey.shade500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     if (isMyComment)
//                       PopupMenuButton<String>(
//                         padding: EdgeInsets.zero,
//                         iconSize: 19,
//                         icon: Icon(
//                           Icons.more_horiz_rounded,
//                           color: isDark
//                               ? AppColors.darkTextSecondary
//                               : AppColors.textHint,
//                         ),
//                         color:
//                         isDark ? AppColors.darkSurfaceVariant : Colors.white,
//                         onSelected: (value) {
//                           if (value == 'edit') {
//                             _startEditComment(commentId, commentText);
//                           }
//                           if (value == 'delete') {
//                             _confirmDeleteComment(commentId);
//                           }
//                         },
//                         itemBuilder: (context) {
//                           return [
//                             PopupMenuItem<String>(
//                               value: 'edit',
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     Icons.edit_outlined,
//                                     size: 19,
//                                     color: primaryText,
//                                   ),
//                                   const SizedBox(width: 10),
//                                   Text(
//                                     'Edit',
//                                     style: TextStyle(color: primaryText),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const PopupMenuItem<String>(
//                               value: 'delete',
//                               child: Row(
//                                 children: [
//                                   Icon(
//                                     Icons.delete_outline_rounded,
//                                     size: 19,
//                                     color: AppColors.error,
//                                   ),
//                                   SizedBox(width: 10),
//                                   Text(
//                                     'Delete',
//                                     style: TextStyle(color: AppColors.error),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ];
//                         },
//                       ),
//                   ],
//                 ),
//
//                 const SizedBox(height: 3),
//
//                 // Comment text
//                 Text(
//                   commentText,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: primaryText,
//                     height: 1.3,
//                   ),
//                 ),
//
//                 // Editing indicator
//                 if (_editingCommentId == commentId)
//                   const Padding(
//                     padding: EdgeInsets.only(top: 4),
//                     child: Text(
//                       'Editing...',
//                       style: TextStyle(
//                         fontSize: 10,
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _emptyComments(bool isDark) {
//     return Center(
//       child: Text(
//         'No comments yet — be the first!',
//         style: TextStyle(
//           color: isDark ? AppColors.darkTextSecondary : Colors.grey.shade500,
//         ),
//       ),
//     );
//   }
//
//   // ── BUILD ────────────────────────────────────────────────────────────
//
//   @override
//   Widget build(BuildContext context) {
//     final isDark = widget.isDark;
//
//     return DraggableScrollableSheet(
//       initialChildSize: 0.7,
//       minChildSize: 0.4,
//       maxChildSize: 0.9,
//       expand: false,
//       builder: (context, scrollController) {
//         return Container(
//           decoration: BoxDecoration(
//             color: isDark ? AppColors.darkSurface : Colors.white,
//             borderRadius: const BorderRadius.vertical(
//               top: Radius.circular(24),
//             ),
//           ),
//           child: Column(
//             children: [
//               // Handle
//               const SizedBox(height: 10),
//
//               Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: isDark ? AppColors.darkBorder : Colors.grey.shade300,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               ),
//
//               const SizedBox(height: 14),
//
//               // Title
//               Text(
//                 'Comments',
//                 style: TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.w700,
//                   color: isDark
//                       ? AppColors.darkTextPrimary
//                       : AppColors.textPrimary,
//                 ),
//               ),
//
//               Divider(
//                 height: 20,
//                 color: isDark ? AppColors.darkBorder : AppColors.divider,
//               ),
//
//               // Comments list
//               Expanded(
//                 child: StreamBuilder<DatabaseEvent>(
//                   stream: FirebaseDatabase.instance
//                       .ref('ads/${widget.adId}/comments')
//                       .onValue,
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const Center(
//                         child: CircularProgressIndicator(
//                           color: AppColors.primary,
//                           strokeWidth: 2,
//                         ),
//                       );
//                     }
//
//                     if (snapshot.hasError) {
//                       return Center(
//                         child: Text(
//                           'Unable to load comments',
//                           style: TextStyle(
//                             color: isDark
//                                 ? AppColors.darkTextSecondary
//                                 : AppColors.textSecondary,
//                           ),
//                         ),
//                       );
//                     }
//
//                     if (!snapshot.hasData ||
//                         snapshot.data!.snapshot.value == null) {
//                       return _emptyComments(isDark);
//                     }
//
//                     final rawValue = snapshot.data!.snapshot.value;
//
//                     if (rawValue is! Map) {
//                       return _emptyComments(isDark);
//                     }
//
//                     // Keep comment id
//                     final comments = <Map<String, dynamic>>[];
//
//                     for (final entry in rawValue.entries) {
//                       final value = entry.value;
//
//                       if (value is Map) {
//                         comments.add({
//                           'commentId': entry.key.toString(),
//                           ...Map<String, dynamic>.from(value),
//                         });
//                       }
//                     }
//
//                     // Newest first
//                     comments.sort((a, b) {
//                       return (b['createdAt'] ?? '')
//                           .toString()
//                           .compareTo((a['createdAt'] ?? '').toString());
//                     });
//
//                     if (comments.isEmpty) {
//                       return _emptyComments(isDark);
//                     }
//
//                     return ListView.builder(
//                       controller: scrollController,
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 16,
//                         vertical: 8,
//                       ),
//                       itemCount: comments.length,
//                       itemBuilder: (context, index) {
//                         final comment = comments[index];
//                         final commentId = comment['commentId'].toString();
//
//                         return _buildCommentItem(
//                           context,
//                           commentId,
//                           comment,
//                         );
//                       },
//                     );
//                   },
//                 ),
//               ),
//
//               // Editing bar
//               if (_editingCommentId != null)
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 6,
//                   ),
//                   color: isDark
//                       ? AppColors.darkSurfaceVariant
//                       : AppColors.surfaceVariant,
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.edit_outlined,
//                         size: 16,
//                         color: AppColors.primary,
//                       ),
//                       const SizedBox(width: 7),
//                       const Expanded(
//                         child: Text(
//                           'Editing comment',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: AppColors.primary,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       TextButton(
//                         onPressed: _cancelEdit,
//                         child: Text(
//                           'Cancel',
//                           style: TextStyle(
//                             color: isDark
//                                 ? AppColors.darkTextSecondary
//                                 : AppColors.textSecondary,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//               // Comment input
//               SafeArea(
//                 top: false,
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: _commentController,
//                           textInputAction: TextInputAction.send,
//                           onSubmitted: (_) {
//                             if (!_isSending) {
//                               _postComment();
//                             }
//                           },
//                           style: TextStyle(
//                             color: isDark
//                                 ? AppColors.darkTextPrimary
//                                 : AppColors.textPrimary,
//                           ),
//                           decoration: InputDecoration(
//                             hintText: _editingCommentId != null
//                                 ? 'Edit your comment...'
//                                 : 'Add a comment...',
//                             hintStyle: TextStyle(
//                               color: isDark
//                                   ? AppColors.darkTextSecondary
//                                   : AppColors.textHint,
//                             ),
//                             filled: true,
//                             fillColor: isDark
//                                 ? AppColors.darkSurfaceVariant
//                                 : AppColors.surfaceVariant,
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 10,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(24),
//                               borderSide: BorderSide.none,
//                             ),
//                             enabledBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(24),
//                               borderSide: BorderSide.none,
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(24),
//                               borderSide: const BorderSide(
//                                 color: AppColors.primary,
//                                 width: 1,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       const SizedBox(width: 8),
//
//                       // Send / update button
//                       _isSending
//                           ? const Padding(
//                         padding: EdgeInsets.all(10),
//                         child: SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2.2,
//                             color: AppColors.primary,
//                           ),
//                         ),
//                       )
//                           : Container(
//                         decoration: const BoxDecoration(
//                           color: AppColors.primary,
//                           shape: BoxShape.circle,
//                         ),
//                         child: IconButton(
//                           onPressed: _postComment,
//                           icon: Icon(
//                             _editingCommentId != null
//                                 ? Icons.check_rounded
//                                 : Icons.send_rounded,
//                             color: Colors.white,
//                             size: 20,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // NETWORK IMAGE — with blur/shimmer loading (YouTube style)
// // ════════════════════════════════════════════════════════════════════════
// class _NetworkImageWithShimmer extends StatelessWidget {
//   final String url;
//   final bool isDark;
//
//   const _NetworkImageWithShimmer({required this.url, required this.isDark});
//
//   @override
//   Widget build(BuildContext context) {
//     return Image.network(
//       url,
//       width: double.infinity,
//       fit: BoxFit.cover,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return _ShimmerBox(isDark: isDark);
//       },
//       errorBuilder: (_, __, ___) => Container(
//         color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
//         child: Icon(
//           Icons.image_not_supported_outlined,
//           size: 48,
//           color: isDark ? AppColors.darkTextSecondary : AppColors.textHint,
//         ),
//       ),
//     );
//   }
// }
//
// /// Grey shimmer/blur placeholder shown while loading.
// class _ShimmerBox extends StatefulWidget {
//   final bool isDark;
//
//   const _ShimmerBox({this.isDark = false});
//
//   @override
//   State<_ShimmerBox> createState() => _ShimmerBoxState();
// }
//
// class _ShimmerBoxState extends State<_ShimmerBox>
//     with SingleTickerProviderStateMixin {
//   late final AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1400),
//     )..repeat();
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final baseColor =
//     widget.isDark ? AppColors.darkSurfaceVariant : const Color(0xFFE2E1F0);
//     final highlightColor =
//     widget.isDark ? AppColors.darkBorder : const Color(0xFFF1F0FA);
//
//     return AnimatedBuilder(
//       animation: _controller,
//       builder: (context, _) {
//         return Container(
//           width: double.infinity,
//           height: double.infinity,
//           decoration: BoxDecoration(color: baseColor),
//           child: ShaderMask(
//             blendMode: BlendMode.srcATop,
//             shaderCallback: (rect) {
//               return LinearGradient(
//                 colors: [baseColor, highlightColor, baseColor],
//                 stops: const [0.0, 0.5, 1.0],
//                 begin: Alignment(-1.0 + _controller.value * 3, 0),
//                 end: Alignment(0.0 + _controller.value * 3, 0),
//               ).createShader(rect);
//             },
//             child: Container(color: baseColor),
//           ),
//         );
//       },
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // SKELETON LOADER — full list shimmer while ads are first loading
// // ════════════════════════════════════════════════════════════════════════
// class _AdListSkeleton extends StatelessWidget {
//   final bool isDark;
//
//   const _AdListSkeleton({required this.isDark});
//
//   @override
//   Widget build(BuildContext context) {
//     final barColor =
//     isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant;
//
//     return ListView.builder(
//       padding: const EdgeInsets.all(16),
//       itemCount: 3,
//       itemBuilder: (context, index) {
//         return Container(
//           margin: const EdgeInsets.only(bottom: 16),
//           decoration: BoxDecoration(
//             color: isDark ? AppColors.darkSurface : AppColors.surface,
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(
//               color: isDark ? AppColors.darkBorder : AppColors.border,
//               width: 0.8,
//             ),
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               ClipRRect(
//                 borderRadius:
//                 const BorderRadius.vertical(top: Radius.circular(16)),
//                 child: SizedBox(height: 220, child: _ShimmerBox(isDark: isDark)),
//               ),
//               Padding(
//                 padding: const EdgeInsets.all(14),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Container(
//                       width: 160,
//                       height: 16,
//                       decoration: BoxDecoration(
//                         color: barColor,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Container(
//                       width: double.infinity,
//                       height: 12,
//                       decoration: BoxDecoration(
//                         color: barColor,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Container(
//                       width: 220,
//                       height: 12,
//                       decoration: BoxDecoration(
//                         color: barColor,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // EMPTY STATE
// // ════════════════════════════════════════════════════════════════════════
// class _EmptyState extends StatelessWidget {
//   final bool isDark;
//   final IconData icon;
//   final String message;
//   final String subtitle;
//
//   const _EmptyState({
//     required this.isDark,
//     required this.icon,
//     required this.message,
//     required this.subtitle,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(32),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               width: 84,
//               height: 84,
//               decoration: const BoxDecoration(
//                 color: AppColors.primarySurface,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(icon, size: 38, color: AppColors.primary),
//             ),
//             const SizedBox(height: 20),
//             Text(
//               message,
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: isDark
//                     ? AppColors.darkTextPrimary
//                     : AppColors.textPrimary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 6),
//             Text(
//               subtitle,
//               style: TextStyle(
//                 fontSize: 13,
//                 color: isDark
//                     ? AppColors.darkTextSecondary
//                     : AppColors.textSecondary,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:digitalads/data/repositories/ad_share_repository.dart';
import 'package:digitalads/data/repositories/feed_repository.dart';
import 'package:digitalads/data/services/location_service.dart';
import 'package:digitalads/modules/user/screens/user_drawer.dart';
import 'package:digitalads/modules/user/screens/wallet_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../app/theme.dart';
import '../../../core/ad_links.dart';
import '../../../main.dart';
import '../../admin/screens/product_status.dart';
import 'ad_engagement_screen.dart';
import 'ad_search_delegate.dart';
import 'banner_carousel.dart';
import 'bloc/feed/feed_bloc.dart';
import 'bloc/feed/feed_event.dart';
import 'bloc/feed/feed_state.dart';
import 'bloc/share/ad_share_cubit.dart';
import 'network_video_player.dart';

// ════════════════════════════════════════════════════════════════════════
// USER HOME SCREEN  (Round A: feed + location now handled by FeedBloc)
// ════════════════════════════════════════════════════════════════════════
class UserHomeScreen extends StatelessWidget {
  const UserHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => FeedBloc(
        repo: ctx.read<FeedRepository>(),
        location: ctx.read<LocationService>(),
      )..add(FeedStarted()),
      child: const _UserHomeView(),
    );
  }
}

class _UserHomeView extends StatefulWidget {
  const _UserHomeView();

  @override
  State<_UserHomeView> createState() => _UserHomeViewState();
}

class _UserHomeViewState extends State<_UserHomeView> {
  // Handles links like https://<host>/ad/<adId>
  static bool _initialLinkHandled = false;
  StreamSubscription<Uri>? _linkSub;
  String? _lastOpenedAdId;
  DateTime? _lastOpenedAt;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  Future<void> _initDeepLinks() async {
    final appLinks = AppLinks();

    try {
      // App was launched by tapping a shared link.
      if (!_initialLinkHandled) {
        _initialLinkHandled = true;
        final initial = await appLinks.getInitialLink();
        if (initial != null) _openAdFromUri(initial);
      }
    } catch (e) {
      debugPrint('Initial link error: $e');
    }

    // App was already running when a link was tapped.
    _linkSub = appLinks.uriLinkStream.listen(
      _openAdFromUri,
      onError: (e) => debugPrint('Link stream error: $e'),
    );
  }

  void _openAdFromUri(Uri uri) {
    final adId = AdLinks.adIdFromUri(uri);
    if (adId == null || !mounted) return;

    // The same link can arrive twice (initial + stream) — open it once.
    final now = DateTime.now();
    if (_lastOpenedAdId == adId &&
        _lastOpenedAt != null &&
        now.difference(_lastOpenedAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastOpenedAdId = adId;
    _lastOpenedAt = now;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AdDetailScreen(adId: adId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      backgroundColor:
      isDark ? AppColors.darkBackground : AppColors.background,
      drawer: UserDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'DigitalAds',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () {
              showSearch(context: context, delegate: AdSearchDelegate());
            },
          ),
          IconButton(
            icon: const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (context, state) {
          if (state is FeedLoaded) {
            // Item 0 is the sponsored banner carousel; ads start at item 1.
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.ads.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return BannerCarousel(
                    onOpenAd: (adId) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AdDetailScreen(adId: adId),
                      ),
                    ),
                  );
                }

                final ad = state.ads[index - 1];
                final imageUrls = List<String>.from(ad['imageUrls'] as List);
                final videoUrl = (ad['videoUrl'] ?? '').toString();
                final hasVideo = videoUrl.isNotEmpty;

                return _AdCard(
                  key: ValueKey(ad['id']),
                  ad: ad,
                  imageUrls: imageUrls,
                  videoUrl: hasVideo ? videoUrl : null,
                  totalSlides: imageUrls.length + (hasVideo ? 1 : 0),
                  isDark: isDark,
                  onEnquire: () => _showEnquiryDialog(context, ad),
                  onQuiz: () => _showQuizDialog(context, ad),
                );
              },
            );
          }

          if (state is FeedEmpty) {
            return _EmptyState(
              isDark: isDark,
              icon: Icons.campaign_outlined,
              message: 'No ads available right now',
              subtitle: 'Check back later for local deals near you',
            );
          }

          if (state is FeedError) {
            return _EmptyState(
              isDark: isDark,
              icon: Icons.error_outline_rounded,
              message: state.message,
              subtitle: 'Please check your connection and try again',
            );
          }

          return _AdListSkeleton(isDark: isDark);
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// ENQUIRY + QUIZ DIALOGS (top-level so the home feed and AdDetailScreen
// can both use them)
// ════════════════════════════════════════════════════════════════════════
void _showEnquiryDialog(BuildContext context, Map<String, dynamic> ad) {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final messageController = TextEditingController();
  final isDark = context.read<ThemeProvider>().isDark;

  InputDecoration deco(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor:
      isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  final fieldStyle = TextStyle(
    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  );

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: const Text(
        'Send Enquiry',
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: fieldStyle,
              decoration: deco('Your Name', Icons.person_outline_rounded),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: fieldStyle,
              decoration: deco('Phone Number', Icons.phone_outlined),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: messageController,
              maxLines: 3,
              style: fieldStyle,
              decoration: deco('Message', Icons.message_outlined),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: () async {
            if (nameController.text.isEmpty ||
                phoneController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please fill name and phone!'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            await FirebaseDatabase.instance.ref('enquiries').push().set({
              'adId': ad['id'],
              'adTitle': ad['title'],
              'adminId': ad['adminId'],
              'userName': nameController.text.trim(),
              'userPhone': phoneController.text.trim(),
              'message': messageController.text.trim(),
              'userId': FirebaseAuth.instance.currentUser!.uid,
              'createdAt': DateTime.now().toIso8601String(),
            });

            if (context.mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enquiry Sent Successfully!'),
                  backgroundColor: Color(0xFF1D9E75),
                ),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text('Send', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );
}

Future<void> _showQuizDialog(
    BuildContext context,
    Map<String, dynamic> ad,
    ) async {
  final adId = ad['id'];
  final userId = FirebaseAuth.instance.currentUser!.uid;

  if (adId != null) {
    final attemptSnap = await FirebaseDatabase.instance
        .ref('ads/$adId/quizAttempts/$userId')
        .get();
    if (attemptSnap.exists) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You've already attempted this quiz!"),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }
  }

  if (!context.mounted) return;

  final quiz = Map<String, dynamic>.from(ad['quiz'] as Map);
  final List<dynamic> options = quiz['options'];
  int selectedIndex = -1;
  final isDark = context.read<ThemeProvider>().isDark;

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          '📝 Quiz Time!',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quiz['question'] ?? '',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(
              options.length,
                  (index) => GestureDetector(
                onTap: () {
                  setDialogState(() => selectedIndex = index);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selectedIndex == index
                        ? AppColors.primarySurface
                        : (isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.surfaceVariant),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selectedIndex == index
                          ? AppColors.primary
                          : (isDark ? AppColors.darkBorder : AppColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selectedIndex == index
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: selectedIndex == index
                            ? AppColors.primary
                            : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textHint),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        options[index].toString(),
                        style: TextStyle(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: selectedIndex == -1
                ? null
                : () async {
              int correctIndex = quiz['correctIndex'] ?? 0;
              bool isCorrect = selectedIndex == correctIndex;

              if (adId != null) {
                await FirebaseDatabase.instance
                    .ref('ads/$adId/quizAttempts/$userId')
                    .set({
                  'selectedIndex': selectedIndex,
                  'correct': isCorrect,
                  'attemptedAt': DateTime.now().toIso8601String(),
                });
              }

              if (isCorrect) {
                DatabaseReference pointsRef = FirebaseDatabase.instance
                    .ref('users/$userId/points');

                final snapshot = await pointsRef.get();
                int currentPoints =
                snapshot.exists ? (snapshot.value as int) : 0;

                await pointsRef.set(currentPoints + 10);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🎉 Correct! You earned 10 points!'),
                      backgroundColor: Color(0xFF1D9E75),
                    ),
                  );
                }
              } else {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                      Text('❌ Wrong Answer! Better luck next time!'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Submit',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}

// ════════════════════════════════════════════════════════════════════════
// AD DETAIL — opened from a shared link (https://<host>/ad/<adId>)
// ════════════════════════════════════════════════════════════════════════
class AdDetailScreen extends StatefulWidget {
  final String adId;

  const AdDetailScreen({super.key, required this.adId});

  @override
  State<AdDetailScreen> createState() => _AdDetailScreenState();
}

class _AdDetailScreenState extends State<AdDetailScreen> {
  late final Future<Map<String, dynamic>?> _future = _load();

  Future<Map<String, dynamic>?> _load() async {
    final snap =
    await FirebaseDatabase.instance.ref('ads/${widget.adId}').get();

    if (!snap.exists || snap.value is! Map) return null;

    final ad = Map<String, dynamic>.from(snap.value as Map);
    ad['id'] = widget.adId;

    // Distance from the current user (same as the home feed).
    double distance = 999999;
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null && ad['latitude'] != null && ad['longitude'] != null) {
        final userSnap =
        await FirebaseDatabase.instance.ref('users/$uid').get();
        if (userSnap.exists && userSnap.value is Map) {
          final user = Map<String, dynamic>.from(userSnap.value as Map);
          final lat = (user['latitude'] as num?)?.toDouble();
          final lng = (user['longitude'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            distance = Geolocator.distanceBetween(
              lat,
              lng,
              (ad['latitude'] as num).toDouble(),
              (ad['longitude'] as num).toDouble(),
            ) /
                1000;
          }
        }
      }
    } catch (_) {}
    ad['distance'] = distance;

    return ad;
  }

  List<String> _imageUrls(Map<String, dynamic> ad) {
    List<String> imageUrls = [];
    if (ad['imageUrls'] != null) {
      if (ad['imageUrls'] is List) {
        imageUrls = List<String>.from(ad['imageUrls']);
      } else if (ad['imageUrls'] is Map) {
        imageUrls = Map<dynamic, dynamic>.from(ad['imageUrls'])
            .values
            .map((e) => e.toString())
            .toList();
      }
    }
    if (ad['imageUrl'] != null && ad['imageUrl'].toString().isNotEmpty) {
      imageUrls.add(ad['imageUrl'].toString());
    }
    return imageUrls;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Ad',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final ad = snapshot.data;

          if (snapshot.hasError || ad == null) {
            return _EmptyState(
              isDark: isDark,
              icon: Icons.link_off_rounded,
              message: 'This ad is no longer available',
              subtitle: 'The seller may have removed it',
            );
          }

          final imageUrls = _imageUrls(ad);
          final String? videoUrl = ad['videoUrl']?.toString();
          final hasVideo = videoUrl != null && videoUrl.isNotEmpty;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _AdCard(
              key: ValueKey(ad['id']),
              ad: ad,
              imageUrls: imageUrls,
              videoUrl: hasVideo ? videoUrl : null,
              totalSlides: imageUrls.length + (hasVideo ? 1 : 0),
              isDark: isDark,
              onEnquire: () => _showEnquiryDialog(context, ad),
              onQuiz: () => _showQuizDialog(context, ad),
            ),
          );
        },
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// AD CARD — with carousel + dots indicator + like/comment/views/share/whatsapp
// ════════════════════════════════════════════════════════════════════════
class _AdCard extends StatefulWidget {
  final Map<String, dynamic> ad;
  final List<String> imageUrls;
  final String? videoUrl;
  final int totalSlides;
  final bool isDark;
  final VoidCallback onEnquire;
  final VoidCallback onQuiz;

  const _AdCard({
    super.key,
    required this.ad,
    required this.imageUrls,
    required this.videoUrl,
    required this.totalSlides,
    required this.isDark,
    required this.onEnquire,
    required this.onQuiz,
  });

  @override
  State<_AdCard> createState() => _AdCardState();
}

class _AdCardState extends State<_AdCard> {
  int _currentSlide = 0;
  String? _adminPhone;

  /// WhatsApp number the seller added to this ad (optional).
  /// The WhatsApp button only shows when this is set.
  String get _whatsappNumber =>
      (widget.ad['whatsapp'] ?? '').toString().trim();

  @override
  void initState() {
    super.initState();
    _loadAdminPhone();
    _recordView();
  }

  /// Looks for a phone number under several common key names.
  String? _pickPhone(Map? data) {
    if (data == null) return null;
    const keys = [
      'phone',
      'mobile',
      'phoneNumber',
      'mobileNumber',
      'contact',
    ];
    for (final k in keys) {
      final v = data[k]?.toString().trim() ?? '';
      if (v.isNotEmpty) return v;
    }
    return null;
  }

  Future<void> _loadAdminPhone() async {
    // 1. Phone stored directly on the ad.
    final fromAd = _pickPhone(widget.ad);
    if (fromAd != null) {
      if (mounted) setState(() => _adminPhone = fromAd);
      return;
    }

    final adminId = widget.ad['adminId'];
    if (adminId == null) return;

    // 2. Each path has its own try/catch, so one failing path
    //    (e.g. permission-denied) doesn't stop the others.
    for (final path in ['admins', 'sellers', 'users']) {
      try {
        final snap =
        await FirebaseDatabase.instance.ref('$path/$adminId').get();
        if (snap.exists && snap.value is Map) {
          final phone = _pickPhone(snap.value as Map);
          if (phone != null) {
            if (mounted) setState(() => _adminPhone = phone);
            return;
          }
        }
      } catch (e) {
        debugPrint('Phone load failed for $path/$adminId: $e');
      }
    }
    debugPrint('No phone found for adminId=$adminId');
  }

  /// Records this user as having seen the ad, once. Doesn't overwrite an
  /// existing view (so the first-seen timestamp is preserved and repeat
  /// scroll-throughs don't count as new views).
  Future<void> _recordView() async {
    final adId = widget.ad['id'];
    if (adId == null) return;

    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    try {
      final viewRef = FirebaseDatabase.instance.ref('ads/$adId/views/$userId');
      final existing = await viewRef.get();
      if (!existing.exists) {
        await viewRef.set(DateTime.now().toIso8601String());
      }
    } catch (_) {
      // Non-critical — a missed view record shouldn't disrupt the feed.
    }
  }

  Future<void> _openWhatsApp() async {
    if (_whatsappNumber.isEmpty) return;

    final title = widget.ad['title'] ?? 'your ad';
    final message =
        "Hi, I'm interested in \"$title\" that I saw on DigitalAds.";

    // Digits only. 10-digit Indian numbers get the 91 country code.
    var phone = _whatsappNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (phone.length == 10) {
      phone = '91$phone';
    } else if (phone.length == 11 && phone.startsWith('0')) {
      phone = '91${phone.substring(1)}';
    }

    final encoded = Uri.encodeComponent(message);

    // whatsapp:// opens the chat directly. wa.me is only the fallback
    // (it can show the "isn't on WhatsApp" invite screen).
    final appUri = Uri.parse('whatsapp://send?phone=$phone&text=$encoded');
    final webUri = Uri.parse('https://wa.me/$phone?text=$encoded');

    try {
      bool opened = false;
      try {
        opened = await launchUrl(
          appUri,
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {
        opened = false;
      }
      if (!opened) {
        opened = await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );
      }
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      debugPrint('WhatsApp launch error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open WhatsApp'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _shareAd() {
    final title = widget.ad['title'] ?? 'Check this out';
    final description = widget.ad['description'] ?? '';
    final offer = widget.ad['offer'];

    final text = StringBuffer()
      ..writeln(title)
      ..writeln()
      ..writeln(description);

    if (offer != null && offer.toString().isNotEmpty) {
      text.writeln();
      text.writeln('🎯 Offer: $offer');
    }

    final shareAdId = widget.ad['id'];
    if (shareAdId != null) {
      text.writeln();
      text.writeln('🔗 View this ad:');
      text.writeln(AdLinks.adUrl(shareAdId.toString()));
    }

    text.writeln();
    text.writeln('Seen on DigitalAds');

    Share.share(text.toString());
  }

  void _openComments() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _CommentsSheet(adId: widget.ad['id'], isDark: widget.isDark),
    );
  }

  void _showLikers() {
    final adId = widget.ad['id'];
    if (adId == null) return;
    AdEngagementSheets.showLikes(context, adId: adId, isDark: widget.isDark);
  }

  void _showViewers() {
    final adId = widget.ad['id'];
    if (adId == null) return;
    AdEngagementSheets.showViews(context, adId: adId, isDark: widget.isDark);
  }

  Future<void> _toggleLike() async {
    final adId = widget.ad['id'];
    if (adId == null) return;

    final userId = FirebaseAuth.instance.currentUser!.uid;
    final likeRef = FirebaseDatabase.instance.ref('ads/$adId/likes/$userId');
    final snapshot = await likeRef.get();

    if (snapshot.exists) {
      await likeRef.remove();
    } else {
      await likeRef.set(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.ad;
    final isDark = widget.isDark;
    final double distance = ad['distance'] as double;
    final bool isSold = ProductStatus.isSold(ad);
    final adId = ad['id'];
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
          width: 0.8,
        ),
        boxShadow: isDark
            ? []
            : [
          BoxShadow(
            color: AppColors.primaryDeep.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Carousel with dots ──────────────────────────────
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: CarouselSlider(
                  options: CarouselOptions(
                    height: 220,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: false,
                    enlargeCenterPage: false,
                    onPageChanged: (index, reason) {
                      setState(() => _currentSlide = index);
                    },
                  ),
                  items: [
                    ...widget.imageUrls.map(
                          (url) =>
                          _NetworkImageWithShimmer(url: url, isDark: isDark),
                    ),
                    if (widget.videoUrl != null)
                      NetworkVideoPlayer(videoUrl: widget.videoUrl!),
                  ],
                ),
              ),

              // SOLD overlay
              if (isSold)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Container(
                        color: Colors.black.withOpacity(0.45),
                        alignment: Alignment.center,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'SOLD',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // Distance badge
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on,
                        size: 12,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        distance < 1
                            ? "${(distance * 1000).toStringAsFixed(0)} m"
                            : "${distance.toStringAsFixed(1)} km",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Dots indicator (Amazon style) ──────────────
              if (widget.totalSlides > 1)
                Positioned(
                  bottom: 10,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(widget.totalSlides, (index) {
                      final isActive = index == _currentSlide;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: isActive ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive
                              ? Colors.white
                              : Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ),

              // Slide count badge (1/4 style) — top right
              if (widget.totalSlides > 1)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentSlide + 1}/${widget.totalSlides}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // ── Content ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        ad['title'] ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ProductStatusChip(isSold: isSold),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  ad['description'] ?? '',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (ad['offer'] != null && ad['offer'] != '') ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '🎯 ${ad['offer']}',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 15,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textHint,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        ad['location'] ?? '',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textHint,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                // ── Phone number shown directly in the post ──
                if (_adminPhone != null && _adminPhone!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.phone_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          _adminPhone!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // ── Like / Comment / Views / Share / WhatsApp row ──────
                if (adId != null)
                  StreamBuilder<DatabaseEvent>(
                    stream: FirebaseDatabase.instance
                        .ref('ads/$adId/likes')
                        .onValue,
                    builder: (context, likeSnap) {
                      int likeCount = 0;
                      bool isLiked = false;

                      if (likeSnap.hasData &&
                          likeSnap.data!.snapshot.value != null) {
                        final likesMap = Map<dynamic, dynamic>.from(
                          likeSnap.data!.snapshot.value as Map,
                        );
                        likeCount = likesMap.length;
                        isLiked = likesMap.containsKey(userId);
                      }

                      final hintColor = isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textHint;
                      final labelColor = isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary;

                      return Row(
                        children: [
                          // Heart icon toggles YOUR like. The count next to
                          // it is a separate tap target that opens "who
                          // liked this" — same as tapping Instagram's
                          // like count under a post.
                          _likeAction(
                            isLiked: isLiked,
                            likeCount: likeCount,
                            hintColor: hintColor,
                            labelColor: labelColor,
                            onToggle: _toggleLike,
                            onShowLikers: _showLikers,
                          ),
                          const SizedBox(width: 10),
                          StreamBuilder<DatabaseEvent>(
                            stream: FirebaseDatabase.instance
                                .ref('ads/$adId/comments')
                                .onValue,
                            builder: (context, commentSnap) {
                              int commentCount = 0;
                              if (commentSnap.hasData &&
                                  commentSnap.data!.snapshot.value != null) {
                                commentCount = Map<dynamic, dynamic>.from(
                                  commentSnap.data!.snapshot.value as Map,
                                ).length;
                              }
                              return _actionIcon(
                                icon: Icons.chat_bubble_outline_rounded,
                                color: hintColor,
                                labelColor: labelColor,
                                label:
                                commentCount > 0 ? '$commentCount' : '',
                                onTap: _openComments,
                              );
                            },
                          ),
                          const SizedBox(width: 10),
                          StreamBuilder<DatabaseEvent>(
                            stream: FirebaseDatabase.instance
                                .ref('ads/$adId/views')
                                .onValue,
                            builder: (context, viewSnap) {
                              int viewCount = 0;
                              if (viewSnap.hasData &&
                                  viewSnap.data!.snapshot.value != null) {
                                viewCount = Map<dynamic, dynamic>.from(
                                  viewSnap.data!.snapshot.value as Map,
                                ).length;
                              }
                              return _actionIcon(
                                icon: Icons.visibility_outlined,
                                color: hintColor,
                                labelColor: labelColor,
                                label: viewCount > 0 ? '$viewCount' : 'Views',
                                onTap: _showViewers,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          // Share icon + live share count (AdShareCubit)
                          BlocProvider(
                            create: (ctx) => AdShareCubit(
                              adId: adId.toString(),
                              repo: ctx.read<AdShareRepository>(),
                            ),
                            child: BlocBuilder<AdShareCubit, int>(
                              builder: (context, shareCount) {
                                return _actionIcon(
                                  icon: Icons.share_outlined,
                                  color: hintColor,
                                  labelColor: labelColor,
                                  label: shareCount > 0 ? '$shareCount' : '',
                                  onTap: () {
                                    context.read<AdShareCubit>().recordShare();
                                    _shareAd();
                                  },
                                );
                              },
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.send_rounded),
                            tooltip: 'Enquire Now',
                            onPressed: widget.onEnquire,
                          ),
                          if (_whatsappNumber.isNotEmpty)
                            GestureDetector(
                              onTap: _openWhatsApp,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF25D366)
                                      .withOpacity(.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const FaIcon(
                                  FontAwesomeIcons.whatsapp,
                                  color: Color(0xFF25D366),
                                  size: 24.0,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),

                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (ad['quiz'] != null)
                      Builder(
                        builder: (context) {
                          final quiz = Map<String, dynamic>.from(
                            ad['quiz'] as Map,
                          );
                          if (quiz['question'] == null ||
                              quiz['question'] == '') {
                            return const SizedBox();
                          }

                          if (adId == null) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: OutlinedButton.icon(
                                onPressed: widget.onQuiz,
                                icon:
                                const Icon(Icons.quiz_outlined, size: 15),
                                label: const Text('Quiz'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.2,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          }

                          return StreamBuilder<DatabaseEvent>(
                            stream: FirebaseDatabase.instance
                                .ref('ads/$adId/quizAttempts/$userId')
                                .onValue,
                            builder: (context, attemptSnap) {
                              final attempted = attemptSnap.hasData &&
                                  attemptSnap.data!.snapshot.value != null;

                              bool? wasCorrect;
                              if (attempted) {
                                final data = Map<String, dynamic>.from(
                                  attemptSnap.data!.snapshot.value as Map,
                                );
                                wasCorrect = data['correct'] == true;
                              }

                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: OutlinedButton.icon(
                                  onPressed: attempted ? null : widget.onQuiz,
                                  icon: Icon(
                                    attempted
                                        ? (wasCorrect == true
                                        ? Icons.check_circle_rounded
                                        : Icons.quiz_outlined)
                                        : Icons.quiz_outlined,
                                    size: 15,
                                  ),
                                  label: Text(
                                    attempted ? 'Attempted' : 'Quiz',
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: attempted
                                        ? (isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textHint)
                                        : AppColors.primary,
                                    disabledForegroundColor: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textHint,
                                    side: BorderSide(
                                      color: attempted
                                          ? (isDark
                                          ? AppColors.darkBorder
                                          : AppColors.border)
                                          : AppColors.primary,
                                      width: 1.2,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    textStyle: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Heart icon = tap to like/unlike (your own action).
  /// Count text next to it = tap to see who liked (separate target).
  Widget _likeAction({
    required bool isLiked,
    required int likeCount,
    required Color hintColor,
    required Color labelColor,
    required VoidCallback onToggle,
    required VoidCallback onShowLikers,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onToggle,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 18,
              color: isLiked ? const Color(0xFFE24B4A) : hintColor,
            ),
          ),
        ),
        const SizedBox(width: 2),
        InkWell(
          onTap: likeCount > 0 ? onShowLikers : onToggle,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: Text(
              likeCount > 0 ? '$likeCount' : 'Like',
              style: TextStyle(
                fontSize: 12,
                color: labelColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionIcon({
    required IconData icon,
    required Color color,
    required Color labelColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: labelColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// COMMENTS BOTTOM SHEET — post / edit / delete / view
// ════════════════════════════════════════════════════════════════════════
class _CommentsSheet extends StatefulWidget {
  final String adId;
  final bool isDark;

  const _CommentsSheet({
    required this.adId,
    required this.isDark,
  });

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final _commentController = TextEditingController();

  bool _isSending = false;
  String? _editingCommentId;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  // ── POST / UPDATE COMMENT ────────────────────────────────────────────

  Future<void> _postComment() async {
    final text = _commentController.text.trim();

    if (text.isEmpty) return;

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _showMessage('Please login to comment.');
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final uid = currentUser.uid;

      // Edit existing comment
      if (_editingCommentId != null) {
        await FirebaseDatabase.instance
            .ref('ads/${widget.adId}/comments/$_editingCommentId')
            .update({
          'text': text,
          'updatedAt': DateTime.now().toIso8601String(),
        });

        _commentController.clear();

        setState(() {
          _editingCommentId = null;
        });

        _showMessage('Comment updated.');
        return;
      }

      // Get user name
      String userName = 'User';

      final userSnap =
      await FirebaseDatabase.instance.ref('users/$uid/name').get();

      if (userSnap.exists && userSnap.value != null) {
        userName = userSnap.value.toString();
      }

      // Create new comment
      await FirebaseDatabase.instance
          .ref('ads/${widget.adId}/comments')
          .push()
          .set({
        'userId': uid,
        'userName': userName,
        'text': text,
        'createdAt': DateTime.now().toIso8601String(),
      });

      _commentController.clear();
    } catch (e) {
      debugPrint('Comment error: $e');

      _showMessage(
        'Unable to post comment.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  // ── EDIT ─────────────────────────────────────────────────────────────

  void _startEditComment(String commentId, String text) {
    setState(() {
      _editingCommentId = commentId;
      _commentController.text = text;
    });

    // Cursor at end
    _commentController.selection = TextSelection.fromPosition(
      TextPosition(offset: _commentController.text.length),
    );
  }

  void _cancelEdit() {
    setState(() {
      _editingCommentId = null;
      _commentController.clear();
    });
  }

  // ── DELETE ───────────────────────────────────────────────────────────

  Future<void> _deleteComment(String commentId) async {
    try {
      await FirebaseDatabase.instance
          .ref('ads/${widget.adId}/comments/$commentId')
          .remove();

      if (_editingCommentId == commentId) {
        _editingCommentId = null;
        _commentController.clear();
      }

      _showMessage('Comment deleted.');
    } catch (e) {
      debugPrint('Delete comment error: $e');

      _showMessage(
        'Unable to delete comment.',
        isError: true,
      );
    }
  }

  Future<void> _confirmDeleteComment(String commentId) async {
    final isDark = widget.isDark;

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          title: Text(
            'Delete comment?',
            style: TextStyle(
              color:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this comment?',
            style: TextStyle(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await _deleteComment(commentId);
    }
  }

  // ── HELPERS ──────────────────────────────────────────────────────────

  String _timeAgo(String raw) {
    try {
      final date = DateTime.parse(raw);
      final diff = DateTime.now().difference(date);

      if (diff.inSeconds < 10) return 'just now';
      if (diff.inMinutes < 1) return '${diff.inSeconds}s ago';
      if (diff.inHours < 1) return '${diff.inMinutes}m ago';
      if (diff.inDays < 1) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';

      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return '';
    }
  }

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // ── COMMENT ITEM ─────────────────────────────────────────────────────

  Widget _buildCommentItem(
      BuildContext context,
      String commentId,
      Map<String, dynamic> c,
      ) {
    final isDark = widget.isDark;

    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final commentUserId = (c['userId'] ?? '').toString();
    final userName = (c['userName'] ?? 'User').toString();
    final commentText = (c['text'] ?? '').toString();
    final createdAt = (c['createdAt'] ?? '').toString();

    final isMyComment = currentUid != null && currentUid == commentUserId;

    final primaryText =
    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primarySurface,
            child: Text(
              userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : 'U',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + time + menu
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Expanded (instead of a fixed-width SizedBox) so the menu
                    // button always sits at the right edge on any screen size.
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: primaryText,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _timeAgo(createdAt),
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isMyComment)
                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        iconSize: 19,
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textHint,
                        ),
                        color:
                        isDark ? AppColors.darkSurfaceVariant : Colors.white,
                        onSelected: (value) {
                          if (value == 'edit') {
                            _startEditComment(commentId, commentText);
                          }
                          if (value == 'delete') {
                            _confirmDeleteComment(commentId);
                          }
                        },
                        itemBuilder: (context) {
                          return [
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 19,
                                    color: primaryText,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Edit',
                                    style: TextStyle(color: primaryText),
                                  ),
                                ],
                              ),
                            ),
                            const PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: AppColors.error,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Delete',
                                    style: TextStyle(color: AppColors.error),
                                  ),
                                ],
                              ),
                            ),
                          ];
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 3),

                // Comment text
                Text(
                  commentText,
                  style: TextStyle(
                    fontSize: 13,
                    color: primaryText,
                    height: 1.3,
                  ),
                ),

                // Editing indicator
                if (_editingCommentId == commentId)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Editing...',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyComments(bool isDark) {
    return Center(
      child: Text(
        'No comments yet — be the first!',
        style: TextStyle(
          color: isDark ? AppColors.darkTextSecondary : Colors.grey.shade500,
        ),
      ),
    );
  }

  // ── BUILD ────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              // Handle
              const SizedBox(height: 10),

              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              const SizedBox(height: 14),

              // Title
              Text(
                'Comments',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),

              Divider(
                height: 20,
                color: isDark ? AppColors.darkBorder : AppColors.divider,
              ),

              // Comments list
              Expanded(
                child: StreamBuilder<DatabaseEvent>(
                  stream: FirebaseDatabase.instance
                      .ref('ads/${widget.adId}/comments')
                      .onValue,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Unable to load comments',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }

                    if (!snapshot.hasData ||
                        snapshot.data!.snapshot.value == null) {
                      return _emptyComments(isDark);
                    }

                    final rawValue = snapshot.data!.snapshot.value;

                    if (rawValue is! Map) {
                      return _emptyComments(isDark);
                    }

                    // Keep comment id
                    final comments = <Map<String, dynamic>>[];

                    for (final entry in rawValue.entries) {
                      final value = entry.value;

                      if (value is Map) {
                        comments.add({
                          'commentId': entry.key.toString(),
                          ...Map<String, dynamic>.from(value),
                        });
                      }
                    }

                    // Newest first
                    comments.sort((a, b) {
                      return (b['createdAt'] ?? '')
                          .toString()
                          .compareTo((a['createdAt'] ?? '').toString());
                    });

                    if (comments.isEmpty) {
                      return _emptyComments(isDark);
                    }

                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final commentId = comment['commentId'].toString();

                        return _buildCommentItem(
                          context,
                          commentId,
                          comment,
                        );
                      },
                    );
                  },
                ),
              ),

              // Editing bar
              if (_editingCommentId != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  color: isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      const Expanded(
                        child: Text(
                          'Editing comment',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _cancelEdit,
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Comment input
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) {
                            if (!_isSending) {
                              _postComment();
                            }
                          },
                          style: TextStyle(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: _editingCommentId != null
                                ? 'Edit your comment...'
                                : 'Add a comment...',
                            hintStyle: TextStyle(
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textHint,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.surfaceVariant,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Send / update button
                      _isSending
                          ? const Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                          : Container(
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: _postComment,
                          icon: Icon(
                            _editingCommentId != null
                                ? Icons.check_rounded
                                : Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// NETWORK IMAGE — with blur/shimmer loading (YouTube style)
// ════════════════════════════════════════════════════════════════════════
class _NetworkImageWithShimmer extends StatelessWidget {
  final String url;
  final bool isDark;

  const _NetworkImageWithShimmer({required this.url, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return _ShimmerBox(isDark: isDark);
      },
      errorBuilder: (_, __, ___) => Container(
        color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textHint,
        ),
      ),
    );
  }
}

/// Grey shimmer/blur placeholder shown while loading.
class _ShimmerBox extends StatefulWidget {
  final bool isDark;

  const _ShimmerBox({this.isDark = false});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor =
    widget.isDark ? AppColors.darkSurfaceVariant : const Color(0xFFE2E1F0);
    final highlightColor =
    widget.isDark ? AppColors.darkBorder : const Color(0xFFF1F0FA);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(color: baseColor),
          child: ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) {
              return LinearGradient(
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.0, 0.5, 1.0],
                begin: Alignment(-1.0 + _controller.value * 3, 0),
                end: Alignment(0.0 + _controller.value * 3, 0),
              ).createShader(rect);
            },
            child: Container(color: baseColor),
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// SKELETON LOADER — full list shimmer while ads are first loading
// ════════════════════════════════════════════════════════════════════════
class _AdListSkeleton extends StatelessWidget {
  final bool isDark;

  const _AdListSkeleton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final barColor =
    isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
              width: 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
                child: SizedBox(height: 220, child: _ShimmerBox(isDark: isDark)),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 160,
                      height: 16,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      height: 12,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 220,
                      height: 12,
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// EMPTY STATE
// ════════════════════════════════════════════════════════════════════════
class _EmptyState extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String message;
  final String subtitle;

  const _EmptyState({
    required this.isDark,
    required this.icon,
    required this.message,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 38, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}