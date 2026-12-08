// // import 'dart:io';
// //
// // import 'package:digitalads/services/cloudinary_service.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:firebase_database/firebase_database.dart';
// //
// // class BannerException implements Exception {
// //   final String message;
// //   BannerException(this.message);
// //
// //   @override
// //   String toString() => message;
// // }
// //
// // /// Price and payment UPI ID, set by the Super Admin (config/bannerPrice and
// // /// config/bannerUpi).
// // class BannerSettings {
// //   final num? price;
// //   final String upiId;
// //
// //   const BannerSettings({this.price, this.upiId = ''});
// //
// //   bool get isReady => price != null && price! > 0 && upiId.trim().isNotEmpty;
// // }
// //
// // class AppBanner {
// //   final String id;
// //   final String sellerId;
// //   final String shopName;
// //   final String imageUrl;
// //   final String utr;
// //   final String status; // pending | active | rejected
// //   final String rejectReason;
// //   final num amount;
// //   final int days;
// //   final DateTime? createdAt;
// //   final DateTime? startAt;
// //   final DateTime? endAt;
// //   final double? latitude;
// //   final double? longitude;
// //
// //   const AppBanner({
// //     required this.id,
// //     required this.sellerId,
// //     required this.shopName,
// //     required this.imageUrl,
// //     required this.utr,
// //     required this.status,
// //     required this.rejectReason,
// //     required this.amount,
// //     required this.days,
// //     this.createdAt,
// //     this.startAt,
// //     this.endAt,
// //     this.latitude,
// //     this.longitude,
// //   });
// //
// //   bool get isPending => status == 'pending';
// //
// //   /// Approved and still inside its 3 days.
// //   bool get isLive =>
// //       status == 'active' && endAt != null && DateTime.now().isBefore(endAt!);
// //
// //   bool get isExpired => status == 'active' && !isLive;
// //
// //   /// pending | active | rejected | expired
// //   String get displayStatus => isExpired ? 'expired' : status;
// //
// //   int get daysLeft {
// //     if (!isLive) return 0;
// //     final hours = endAt!.difference(DateTime.now()).inHours;
// //     return (hours / 24).ceil().clamp(1, days);
// //   }
// //
// //   factory AppBanner.fromMap(String id, Map<String, dynamic> m) {
// //     String s(String key) => (m[key] ?? '').toString();
// //     double? d(String key) => m[key] is num ? (m[key] as num).toDouble() : null;
// //
// //     return AppBanner(
// //       id: id,
// //       sellerId: s('sellerId'),
// //       shopName: s('shopName'),
// //       imageUrl: s('imageUrl'),
// //       utr: s('utr'),
// //       status: s('status').isEmpty ? 'pending' : s('status'),
// //       rejectReason: s('rejectReason'),
// //       amount: m['amount'] is num ? m['amount'] as num : 0,
// //       days: m['days'] is num ? (m['days'] as num).toInt() : 3,
// //       createdAt: DateTime.tryParse(s('createdAt')),
// //       startAt: DateTime.tryParse(s('startAt')),
// //       endAt: DateTime.tryParse(s('endAt')),
// //       latitude: d('latitude'),
// //       longitude: d('longitude'),
// //     );
// //   }
// // }
// //
// // /// Data:
// // ///   banners/{id}          one banner request
// // ///   banner_utrs/{utr}     stops the same payment ID being used twice
// // ///   config/bannerPrice    price for one banner (3 days)
// // ///   config/bannerUpi      UPI ID sellers pay to
// // class BannerRepository {
// //   BannerRepository({FirebaseDatabase? db, FirebaseAuth? auth})
// //       : _db = db ?? FirebaseDatabase.instance,
// //         _auth = auth ?? FirebaseAuth.instance;
// //
// //   /// A banner runs for 3 days.
// //   static const int bannerDays = 3;
// //
// //   static const String _node = 'banners';
// //   static const String _utrNode = 'banner_utrs';
// //
// //   final FirebaseDatabase _db;
// //   final FirebaseAuth _auth;
// //
// //   List<AppBanner> _parse(DatabaseEvent event) {
// //     final raw = event.snapshot.value;
// //     if (raw is! Map) return [];
// //
// //     final list = <AppBanner>[];
// //     for (final entry in raw.entries) {
// //       if (entry.value is Map) {
// //         list.add(
// //           AppBanner.fromMap(
// //             entry.key.toString(),
// //             Map<String, dynamic>.from(entry.value as Map),
// //           ),
// //         );
// //       }
// //     }
// //     list.sort((a, b) => (b.createdAt ?? DateTime(2000))
// //         .compareTo(a.createdAt ?? DateTime(2000)));
// //     return list;
// //   }
// //
// //   // ── Settings ────────────────────────────────────────────────────────
// //
// //   Stream<BannerSettings> watchSettings() {
// //     return _db.ref('config').onValue.map((event) {
// //       final v = event.snapshot.value;
// //       if (v is! Map) return const BannerSettings();
// //       return BannerSettings(
// //         price: v['bannerPrice'] is num ? v['bannerPrice'] as num : null,
// //         upiId: (v['bannerUpi'] ?? '').toString(),
// //       );
// //     });
// //   }
// //
// //   Future<void> saveSettings({required num price, required String upiId}) {
// //     return _db.ref().update({
// //       'config/bannerPrice': price,
// //       'config/bannerUpi': upiId,
// //     });
// //   }
// //
// //   // ── Seller ──────────────────────────────────────────────────────────
// //
// //   Stream<List<AppBanner>> watchMine() {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) return Stream.value(const []);
// //
// //     return _db
// //         .ref(_node)
// //         .orderByChild('sellerId')
// //         .equalTo(uid)
// //         .onValue
// //         .map(_parse);
// //   }
// //
// //   /// Latitude / longitude of the seller's latest ad, used so the banner is
// //   /// only shown to people near the shop. Null if the seller has no ad yet.
// //   Future<({double lat, double lng})?> _shopLocation(String uid) async {
// //     try {
// //       final snap = await _db
// //           .ref('ads')
// //           .orderByChild('adminId')
// //           .equalTo(uid)
// //           .limitToLast(1)
// //           .get();
// //       if (snap.value is Map) {
// //         for (final v in (snap.value as Map).values) {
// //           if (v is Map && v['latitude'] is num && v['longitude'] is num) {
// //             return (
// //             lat: (v['latitude'] as num).toDouble(),
// //             lng: (v['longitude'] as num).toDouble(),
// //             );
// //           }
// //         }
// //       }
// //     } catch (_) {}
// //     return null;
// //   }
// //
// //   Future<void> submit({required File image, required String utr}) async {
// //     final uid = _auth.currentUser?.uid;
// //     if (uid == null) throw BannerException('You are not signed in.');
// //
// //     final cleanUtr = utr.toUpperCase().replaceAll(RegExp(r'\s'), '');
// //     if (!RegExp(r'^[A-Z0-9]{8,30}$').hasMatch(cleanUtr)) {
// //       throw BannerException('Enter a valid UPI transaction ID (UTR).');
// //     }
// //
// //     // Price comes from the server, not from the app.
// //     final priceSnap = await _db.ref('config/bannerPrice').get();
// //     final price = priceSnap.value is num ? priceSnap.value as num : null;
// //     if (price == null || price <= 0) {
// //       throw BannerException('Banner booking is not open yet.');
// //     }
// //
// //     // Only one banner waiting for approval at a time.
// //     final mine =
// //     await _db.ref(_node).orderByChild('sellerId').equalTo(uid).get();
// //     if (mine.value is Map) {
// //       for (final v in (mine.value as Map).values) {
// //         if (v is Map && v['status'] == 'pending') {
// //           throw BannerException(
// //             'You already have a banner waiting for approval.',
// //           );
// //         }
// //       }
// //     }
// //
// //     if ((await _db.ref('$_utrNode/$cleanUtr').get()).exists) {
// //       throw BannerException('This transaction ID has already been used.');
// //     }
// //
// //     // Shop name: seller profile first, then the user profile.
// //     var shopName = '';
// //     final sellerSnap = await _db.ref('sellers/$uid/shopName').get();
// //     if (sellerSnap.value != null) shopName = sellerSnap.value.toString();
// //     if (shopName.isEmpty) {
// //       final nameSnap = await _db.ref('users/$uid/name').get();
// //       shopName = (nameSnap.value ?? 'Shop').toString();
// //     }
// //
// //     final location = await _shopLocation(uid);
// //
// //     final url = await CloudinaryService.uploadImage(image);
// //     if (url == null) {
// //       throw BannerException('Image upload failed. Please try again.');
// //     }
// //
// //     final key = _db.ref(_node).push().key;
// //     if (key == null) throw BannerException('Could not create the banner.');
// //
// //     await _db.ref().update({
// //       '$_node/$key': {
// //         'sellerId': uid,
// //         'shopName': shopName,
// //         'imageUrl': url,
// //         'utr': cleanUtr,
// //         'amount': price,
// //         'days': bannerDays,
// //         'status': 'pending',
// //         'createdAt': DateTime.now().toIso8601String(),
// //         if (location != null) 'latitude': location.lat,
// //         if (location != null) 'longitude': location.lng,
// //       },
// //       '$_utrNode/$cleanUtr': key,
// //     });
// //   }
// //
// //   // ── Super admin ─────────────────────────────────────────────────────
// //
// //   Stream<List<AppBanner>> watchAll() => _db.ref(_node).onValue.map(_parse);
// //
// //   Future<void> approve(AppBanner b) async {
// //     final status = await _db.ref('$_node/${b.id}/status').get();
// //     if (status.value != 'pending') {
// //       throw BannerException('This banner has already been processed.');
// //     }
// //
// //     final now = DateTime.now();
// //     await _db.ref('$_node/${b.id}').update({
// //       'status': 'active',
// //       'startAt': now.toIso8601String(),
// //       'endAt': now.add(const Duration(days: bannerDays)).toIso8601String(),
// //       'approvedAt': now.toIso8601String(),
// //       'approvedBy': _auth.currentUser?.uid,
// //     });
// //   }
// //
// //   Future<void> reject(AppBanner b, String reason) async {
// //     final status = await _db.ref('$_node/${b.id}/status').get();
// //     if (status.value != 'pending') {
// //       throw BannerException('This banner has already been processed.');
// //     }
// //
// //     await _db.ref().update({
// //       '$_node/${b.id}/status': 'rejected',
// //       '$_node/${b.id}/rejectReason': reason,
// //       '$_node/${b.id}/rejectedAt': DateTime.now().toIso8601String(),
// //       // Free the payment ID so the seller can send the right one.
// //       '$_utrNode/${b.utr}': null,
// //     });
// //   }
// //
// //   // ── Users ───────────────────────────────────────────────────────────
// //
// //   /// Banners that are approved and still inside their 3 days.
// //   Stream<List<AppBanner>> watchLive() {
// //     return _db
// //         .ref(_node)
// //         .orderByChild('status')
// //         .equalTo('active')
// //         .onValue
// //         .map((e) => _parse(e).where((b) => b.isLive).toList());
// //   }
// // }
//
//
// import 'dart:io';
//
// import 'package:digitalads/services/cloudinary_service.dart';
// import 'package:cloud_functions/cloud_functions.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
//
// class BannerException implements Exception {
//   final String message;
//   BannerException(this.message);
//
//   @override
//   String toString() => message;
// }
//
// /// Banner price, set by the Super Admin (config/bannerPrice).
// /// Money goes to the account connected to Razorpay, not to a UPI ID.
// class BannerSettings {
//   final num? price;
//   final String upiId; // not used any more, kept so old code still compiles
//
//   const BannerSettings({this.price, this.upiId = ''});
//
//   bool get isReady => price != null && price! > 0;
// }
//
// /// What the Razorpay checkout needs, created by the server.
// class BannerOrder {
//   final String orderId;
//   final String keyId;
//   final int amountPaise;
//
//   const BannerOrder({
//     required this.orderId,
//     required this.keyId,
//     required this.amountPaise,
//   });
// }
//
// class AppBanner {
//   final String id;
//   final String sellerId;
//   final String shopName;
//   final String imageUrl;
//   final String utr;
//   final String status; // pending | active | rejected
//   final String rejectReason;
//   final num amount;
//   final int days;
//   final DateTime? createdAt;
//   final DateTime? startAt;
//   final DateTime? endAt;
//   final double? latitude;
//   final double? longitude;
//
//   const AppBanner({
//     required this.id,
//     required this.sellerId,
//     required this.shopName,
//     required this.imageUrl,
//     required this.utr,
//     required this.status,
//     required this.rejectReason,
//     required this.amount,
//     required this.days,
//     this.createdAt,
//     this.startAt,
//     this.endAt,
//     this.latitude,
//     this.longitude,
//   });
//
//   bool get isPending => status == 'pending';
//
//   /// Approved and still inside its 3 days.
//   bool get isLive =>
//       status == 'active' && endAt != null && DateTime.now().isBefore(endAt!);
//
//   bool get isExpired => status == 'active' && !isLive;
//
//   /// pending | active | rejected | expired
//   String get displayStatus => isExpired ? 'expired' : status;
//
//   int get daysLeft {
//     if (!isLive) return 0;
//     final hours = endAt!.difference(DateTime.now()).inHours;
//     return (hours / 24).ceil().clamp(1, days);
//   }
//
//   factory AppBanner.fromMap(String id, Map<String, dynamic> m) {
//     String s(String key) => (m[key] ?? '').toString();
//     double? d(String key) => m[key] is num ? (m[key] as num).toDouble() : null;
//
//     return AppBanner(
//       id: id,
//       sellerId: s('sellerId'),
//       shopName: s('shopName'),
//       imageUrl: s('imageUrl'),
//       utr: s('utr'),
//       status: s('status').isEmpty ? 'pending' : s('status'),
//       rejectReason: s('rejectReason'),
//       amount: m['amount'] is num ? m['amount'] as num : 0,
//       days: m['days'] is num ? (m['days'] as num).toInt() : 3,
//       createdAt: DateTime.tryParse(s('createdAt')),
//       startAt: DateTime.tryParse(s('startAt')),
//       endAt: DateTime.tryParse(s('endAt')),
//       latitude: d('latitude'),
//       longitude: d('longitude'),
//     );
//   }
// }
//
// /// Data:
// ///   banners/{id}          one banner request
// ///   banner_utrs/{utr}     stops the same payment ID being used twice
// ///   config/bannerPrice    price for one banner (3 days)
// ///   config/bannerUpi      UPI ID sellers pay to
// class BannerRepository {
//   BannerRepository({FirebaseDatabase? db, FirebaseAuth? auth})
//       : _db = db ?? FirebaseDatabase.instance,
//         _auth = auth ?? FirebaseAuth.instance;
//
//   /// A banner runs for 3 days.
//   static const int bannerDays = 3;
//
//   static const String _node = 'banners';
//   static const String _utrNode = 'banner_utrs';
//
//   final FirebaseDatabase _db;
//   final FirebaseAuth _auth;
//
//   List<AppBanner> _parse(DatabaseEvent event) {
//     final raw = event.snapshot.value;
//     if (raw is! Map) return [];
//
//     final list = <AppBanner>[];
//     for (final entry in raw.entries) {
//       if (entry.value is Map) {
//         list.add(
//           AppBanner.fromMap(
//             entry.key.toString(),
//             Map<String, dynamic>.from(entry.value as Map),
//           ),
//         );
//       }
//     }
//     list.sort((a, b) => (b.createdAt ?? DateTime(2000))
//         .compareTo(a.createdAt ?? DateTime(2000)));
//     return list;
//   }
//
//   // ── Settings ────────────────────────────────────────────────────────
//
//   Stream<BannerSettings> watchSettings() {
//     return _db.ref('config').onValue.map((event) {
//       final v = event.snapshot.value;
//       if (v is! Map) return const BannerSettings();
//       return BannerSettings(
//         price: v['bannerPrice'] is num ? v['bannerPrice'] as num : null,
//         upiId: (v['bannerUpi'] ?? '').toString(),
//       );
//     });
//   }
//
//   Future<void> saveSettings({required num price, String upiId = ''}) {
//     return _db.ref().update({'config/bannerPrice': price});
//   }
//
//   // ── Seller ──────────────────────────────────────────────────────────
//
//   Stream<List<AppBanner>> watchMine() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return Stream.value(const []);
//
//     return _db
//         .ref(_node)
//         .orderByChild('sellerId')
//         .equalTo(uid)
//         .onValue
//         .map(_parse);
//   }
//
//   String _fnError(FirebaseFunctionsException e, String fallback) {
//     final m = (e.message ?? '').trim();
//     return m.isEmpty ? fallback : m;
//   }
//
//   /// Step 1 of payment: upload the image and ask the server for a Razorpay
//   /// order. The server decides the price.
//   Future<BannerOrder> createOrder(File image) async {
//     if (_auth.currentUser == null) {
//       throw BannerException('You are not signed in.');
//     }
//
//     final url = await CloudinaryService.uploadImage(image);
//     if (url == null) {
//       throw BannerException('Image upload failed. Please try again.');
//     }
//
//     try {
//       final res = await FirebaseFunctions.instance
//           .httpsCallable('createBannerOrder')
//           .call({'imageUrl': url});
//       final d = Map<String, dynamic>.from(res.data as Map);
//       return BannerOrder(
//         orderId: d['orderId'].toString(),
//         keyId: d['keyId'].toString(),
//         amountPaise: (d['amount'] as num).toInt(),
//       );
//     } on FirebaseFunctionsException catch (e) {
//       throw BannerException(_fnError(e, 'Could not start the payment.'));
//     }
//   }
//
//   /// Step 2: after Razorpay says "paid", the server checks the signature and
//   /// makes the banner live.
//   Future<void> verifyPayment({
//     required String orderId,
//     required String paymentId,
//     required String signature,
//   }) async {
//     try {
//       await FirebaseFunctions.instance
//           .httpsCallable('verifyBannerPayment')
//           .call({
//         'orderId': orderId,
//         'paymentId': paymentId,
//         'signature': signature,
//       });
//     } on FirebaseFunctionsException catch (e) {
//       throw BannerException(_fnError(e, 'Could not verify the payment.'));
//     }
//   }
//
//   // ── Super admin ─────────────────────────────────────────────────────
//
//   Stream<List<AppBanner>> watchAll() => _db.ref(_node).onValue.map(_parse);
//
//   Future<void> approve(AppBanner b) async {
//     final status = await _db.ref('$_node/${b.id}/status').get();
//     if (status.value != 'pending') {
//       throw BannerException('This banner has already been processed.');
//     }
//
//     final now = DateTime.now();
//     await _db.ref('$_node/${b.id}').update({
//       'status': 'active',
//       'startAt': now.toIso8601String(),
//       'endAt': now.add(const Duration(days: bannerDays)).toIso8601String(),
//       'approvedAt': now.toIso8601String(),
//       'approvedBy': _auth.currentUser?.uid,
//     });
//   }
//
//   Future<void> reject(AppBanner b, String reason) async {
//     final status = await _db.ref('$_node/${b.id}/status').get();
//     if (status.value != 'pending') {
//       throw BannerException('This banner has already been processed.');
//     }
//
//     await _db.ref().update({
//       '$_node/${b.id}/status': 'rejected',
//       '$_node/${b.id}/rejectReason': reason,
//       '$_node/${b.id}/rejectedAt': DateTime.now().toIso8601String(),
//       // Free the payment ID so the seller can send the right one.
//       '$_utrNode/${b.utr}': null,
//     });
//   }
//
//   /// Stop a banner that is already live (for example wrong content).
//   Future<void> takeDown(AppBanner b, String reason) async {
//     await _db.ref('$_node/${b.id}').update({
//       'status': 'rejected',
//       'rejectReason': reason,
//       'rejectedAt': DateTime.now().toIso8601String(),
//     });
//   }
//
//   // ── Users ───────────────────────────────────────────────────────────
//
//   /// Banners that are approved and still inside their 3 days.
//   Stream<List<AppBanner>> watchLive() {
//     return _db
//         .ref(_node)
//         .orderByChild('status')
//         .equalTo('active')
//         .onValue
//         .map((e) => _parse(e).where((b) => b.isLive).toList());
//   }
// }


import 'dart:io';

import 'package:digitalads/services/cloudinary_service.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class BannerException implements Exception {
  final String message;
  BannerException(this.message);

  @override
  String toString() => message;
}

/// Banner price, payment mode and UPI ID, set by the Super Admin.
///   config/bannerPrice    price for one banner (3 days)
///   config/bannerPayMode  'manual' (UPI + UTR + approval) or 'razorpay'
///   config/bannerUpi      UPI ID sellers pay to (manual mode only)
class BannerSettings {
  final num? price;
  final String upiId;
  final String mode;

  const BannerSettings({this.price, this.upiId = '', this.mode = 'manual'});

  bool get isRazorpay => mode == 'razorpay';
  bool get isManual => !isRazorpay;

  bool get isReady {
    if (price == null || price! <= 0) return false;
    return isRazorpay || upiId.trim().isNotEmpty;
  }
}

/// What the Razorpay checkout needs, created by the server.
class BannerOrder {
  final String orderId;
  final String keyId;
  final int amountPaise;

  const BannerOrder({
    required this.orderId,
    required this.keyId,
    required this.amountPaise,
  });
}

class AppBanner {
  final String id;
  final String sellerId;
  final String shopName;
  final String imageUrl;
  final String utr;
  final String status; // pending | active | rejected
  final String rejectReason;
  final num amount;
  final int days;
  final DateTime? createdAt;
  final DateTime? startAt;
  final DateTime? endAt;
  final double? latitude;
  final double? longitude;

  const AppBanner({
    required this.id,
    required this.sellerId,
    required this.shopName,
    required this.imageUrl,
    required this.utr,
    required this.status,
    required this.rejectReason,
    required this.amount,
    required this.days,
    this.createdAt,
    this.startAt,
    this.endAt,
    this.latitude,
    this.longitude,
  });

  bool get isPending => status == 'pending';

  /// Approved and still inside its 3 days.
  bool get isLive =>
      status == 'active' && endAt != null && DateTime.now().isBefore(endAt!);

  bool get isExpired => status == 'active' && !isLive;

  /// pending | active | rejected | expired
  String get displayStatus => isExpired ? 'expired' : status;

  int get daysLeft {
    if (!isLive) return 0;
    final hours = endAt!.difference(DateTime.now()).inHours;
    return (hours / 24).ceil().clamp(1, days);
  }

  factory AppBanner.fromMap(String id, Map<String, dynamic> m) {
    String s(String key) => (m[key] ?? '').toString();
    double? d(String key) => m[key] is num ? (m[key] as num).toDouble() : null;

    return AppBanner(
      id: id,
      sellerId: s('sellerId'),
      shopName: s('shopName'),
      imageUrl: s('imageUrl'),
      utr: s('utr'),
      status: s('status').isEmpty ? 'pending' : s('status'),
      rejectReason: s('rejectReason'),
      amount: m['amount'] is num ? m['amount'] as num : 0,
      days: m['days'] is num ? (m['days'] as num).toInt() : 3,
      createdAt: DateTime.tryParse(s('createdAt')),
      startAt: DateTime.tryParse(s('startAt')),
      endAt: DateTime.tryParse(s('endAt')),
      latitude: d('latitude'),
      longitude: d('longitude'),
    );
  }
}

/// Data:
///   banners/{id}          one banner request
///   banner_utrs/{utr}     stops the same payment ID being used twice
///   config/bannerPrice    price for one banner (3 days)
///   config/bannerUpi      UPI ID sellers pay to
class BannerRepository {
  BannerRepository({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  /// A banner runs for 3 days.
  static const int bannerDays = 3;

  static const String _node = 'banners';
  static const String _utrNode = 'banner_utrs';

  final FirebaseDatabase _db;
  final FirebaseAuth _auth;

  List<AppBanner> _parse(DatabaseEvent event) {
    final raw = event.snapshot.value;
    if (raw is! Map) return [];

    final list = <AppBanner>[];
    for (final entry in raw.entries) {
      if (entry.value is Map) {
        list.add(
          AppBanner.fromMap(
            entry.key.toString(),
            Map<String, dynamic>.from(entry.value as Map),
          ),
        );
      }
    }
    list.sort((a, b) => (b.createdAt ?? DateTime(2000))
        .compareTo(a.createdAt ?? DateTime(2000)));
    return list;
  }

  // ── Settings ────────────────────────────────────────────────────────

  Stream<BannerSettings> watchSettings() {
    return _db.ref('config').onValue.map((event) {
      final v = event.snapshot.value;
      if (v is! Map) return const BannerSettings();
      return BannerSettings(
        price: v['bannerPrice'] is num ? v['bannerPrice'] as num : null,
        upiId: (v['bannerUpi'] ?? '').toString(),
        mode: (v['bannerPayMode'] ?? 'manual').toString() == 'razorpay'
            ? 'razorpay'
            : 'manual',
      );
    });
  }

  Future<void> saveSettings({
    required num price,
    String upiId = '',
    String mode = 'manual',
  }) {
    return _db.ref().update({
      'config/bannerPrice': price,
      'config/bannerUpi': upiId.trim(),
      'config/bannerPayMode': mode == 'razorpay' ? 'razorpay' : 'manual',
    });
  }

  // ── Seller ──────────────────────────────────────────────────────────

  Stream<List<AppBanner>> watchMine() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);

    return _db
        .ref(_node)
        .orderByChild('sellerId')
        .equalTo(uid)
        .onValue
        .map(_parse);
  }

  String _fnError(FirebaseFunctionsException e, String fallback) {
    final m = (e.message ?? '').trim();
    return m.isEmpty ? fallback : m;
  }

  /// Step 1 of payment: upload the image and ask the server for a Razorpay
  /// order. The server decides the price.
  Future<BannerOrder> createOrder(File image) async {
    if (_auth.currentUser == null) {
      throw BannerException('You are not signed in.');
    }

    final url = await CloudinaryService.uploadImage(image);
    if (url == null) {
      throw BannerException('Image upload failed. Please try again.');
    }

    try {
      final res = await FirebaseFunctions.instance
          .httpsCallable('createBannerOrder')
          .call({'imageUrl': url});
      final d = Map<String, dynamic>.from(res.data as Map);
      return BannerOrder(
        orderId: d['orderId'].toString(),
        keyId: d['keyId'].toString(),
        amountPaise: (d['amount'] as num).toInt(),
      );
    } on FirebaseFunctionsException catch (e) {
      throw BannerException(_fnError(e, 'Could not start the payment.'));
    }
  }

  /// Step 2: after Razorpay says "paid", the server checks the signature and
  /// makes the banner live.
  Future<void> verifyPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('verifyBannerPayment')
          .call({
        'orderId': orderId,
        'paymentId': paymentId,
        'signature': signature,
      });
    } on FirebaseFunctionsException catch (e) {
      throw BannerException(_fnError(e, 'Could not verify the payment.'));
    }
  }


  // ── Seller: manual UPI payment (no gateway) ─────────────────────────

  Future<({double lat, double lng})?> _shopLocation(String uid) async {
    try {
      final snap = await _db
          .ref('ads')
          .orderByChild('adminId')
          .equalTo(uid)
          .limitToLast(1)
          .get();
      if (snap.value is Map) {
        for (final v in (snap.value as Map).values) {
          if (v is Map && v['latitude'] is num && v['longitude'] is num) {
            return (
            lat: (v['latitude'] as num).toDouble(),
            lng: (v['longitude'] as num).toDouble(),
            );
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<String> _shopName(String uid) async {
    for (final path in [
      'sellers/$uid/shopName',
      'admins/$uid/businessName',
      'admins/$uid/name',
      'users/$uid/name',
    ]) {
      try {
        final v = ((await _db.ref(path).get()).value ?? '').toString().trim();
        if (v.isNotEmpty) return v;
      } catch (_) {}
    }
    return 'Shop';
  }

  /// Seller paid by UPI and typed the transaction ID (UTR).
  /// The banner waits as "pending" until the Super Admin approves it.
  Future<void> submitManual({required File image, required String utr}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw BannerException('You are not signed in.');

    final cleanUtr = utr.toUpperCase().replaceAll(RegExp(r'\s'), '');
    if (!RegExp(r'^[A-Z0-9]{8,30}$').hasMatch(cleanUtr)) {
      throw BannerException('Enter a valid UPI transaction ID (UTR).');
    }

    final price = (await _db.ref('config/bannerPrice').get()).value;
    if (price is! num || price <= 0) {
      throw BannerException('Banner booking is not open yet.');
    }

    // one banner at a time per seller
    final mine =
    await _db.ref(_node).orderByChild('sellerId').equalTo(uid).get();
    if (mine.value is Map) {
      for (final v in (mine.value as Map).values) {
        if (v is! Map) continue;
        final status = (v['status'] ?? '').toString();
        final end = DateTime.tryParse((v['endAt'] ?? '').toString());
        if (status == 'pending' ||
            (status == 'active' &&
                end != null &&
                DateTime.now().isBefore(end))) {
          throw BannerException(
              'You already have a banner running or waiting for approval.');
        }
      }
    }

    if ((await _db.ref('$_utrNode/$cleanUtr').get()).exists) {
      throw BannerException('This transaction ID was already used.');
    }

    final url = await CloudinaryService.uploadImage(image);
    if (url == null) {
      throw BannerException('Image upload failed. Please try again.');
    }

    final loc = await _shopLocation(uid);
    final key = _db.ref(_node).push().key!;

    await _db.ref().update({
      '$_node/$key': {
        'sellerId': uid,
        'shopName': await _shopName(uid),
        'imageUrl': url,
        'utr': cleanUtr,
        'amount': price,
        'days': bannerDays,
        'status': 'pending',
        'createdAt': DateTime.now().toIso8601String(),
        if (loc != null) 'latitude': loc.lat,
        if (loc != null) 'longitude': loc.lng,
      },
      '$_utrNode/$cleanUtr': key,
    });
  }

  // ── Super admin ─────────────────────────────────────────────────────

  Stream<List<AppBanner>> watchAll() => _db.ref(_node).onValue.map(_parse);

  Future<void> approve(AppBanner b) async {
    final status = await _db.ref('$_node/${b.id}/status').get();
    if (status.value != 'pending') {
      throw BannerException('This banner has already been processed.');
    }

    final now = DateTime.now();
    await _db.ref('$_node/${b.id}').update({
      'status': 'active',
      'startAt': now.toIso8601String(),
      'endAt': now.add(const Duration(days: bannerDays)).toIso8601String(),
      'approvedAt': now.toIso8601String(),
      'approvedBy': _auth.currentUser?.uid,
    });
  }

  Future<void> reject(AppBanner b, String reason) async {
    final status = await _db.ref('$_node/${b.id}/status').get();
    if (status.value != 'pending') {
      throw BannerException('This banner has already been processed.');
    }

    await _db.ref().update({
      '$_node/${b.id}/status': 'rejected',
      '$_node/${b.id}/rejectReason': reason,
      '$_node/${b.id}/rejectedAt': DateTime.now().toIso8601String(),
      // Free the payment ID so the seller can send the right one.
      '$_utrNode/${b.utr}': null,
    });
  }

  /// Stop a banner that is already live (for example wrong content).
  Future<void> takeDown(AppBanner b, String reason) async {
    await _db.ref('$_node/${b.id}').update({
      'status': 'rejected',
      'rejectReason': reason,
      'rejectedAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Users ───────────────────────────────────────────────────────────

  /// Banners that are approved and still inside their 3 days.
  Stream<List<AppBanner>> watchLive() {
    return _db
        .ref(_node)
        .orderByChild('status')
        .equalTo('active')
        .onValue
        .map((e) => _parse(e).where((b) => b.isLive).toList());
  }
}