// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
//
// class SalesAdminProfile {
//   final String name;
//   final String email;
//   final String phone; // stored as +91XXXXXXXXXX
//   final String address;
//   final String city;
//   final String zipcode;
//   final String referralCode;
//   final String status;
//   final num walletBalance;
//
//   const SalesAdminProfile({
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.address,
//     required this.city,
//     required this.zipcode,
//     required this.referralCode,
//     required this.status,
//     required this.walletBalance,
//   });
//
//   /// Phone without the +91 prefix, for the edit form.
//   String get phoneDigits => phone.replaceFirst(RegExp(r'^\+91'), '');
//
//   factory SalesAdminProfile.fromMap(Map<String, dynamic> m) {
//     String s(String key) => (m[key] ?? '').toString();
//     return SalesAdminProfile(
//       name: s('name'),
//       email: s('email'),
//       phone: s('phone'),
//       address: s('address'),
//       city: s('city'),
//       zipcode: s('zipcode'),
//       referralCode: s('referralCode'),
//       status: s('status').isEmpty ? 'active' : s('status'),
//       walletBalance: m['walletBalance'] is num ? m['walletBalance'] as num : 0,
//     );
//   }
// }
//
// /// Data: sales_admins/{uid}
// class SalesAdminRepository {
//   SalesAdminRepository({FirebaseDatabase? db, FirebaseAuth? auth})
//       : _db = db ?? FirebaseDatabase.instance,
//         _auth = auth ?? FirebaseAuth.instance;
//
//   final FirebaseDatabase _db;
//   final FirebaseAuth _auth;
//
//   /// Live profile of the signed-in sales admin. Emits null if it is missing.
//   Stream<SalesAdminProfile?> watchProfile() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return const Stream.empty();
//
//     return _db.ref('sales_admins/$uid').onValue.map((event) {
//       final value = event.snapshot.value;
//       if (value is! Map) return null;
//       return SalesAdminProfile.fromMap(Map<String, dynamic>.from(value));
//     });
//   }
//
//   /// Live count of sellers added by the signed-in sales admin.
//   Stream<int> watchSellerCount() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return Stream.value(0);
//
//     return _db
//         .ref('sellers')
//         .orderByChild('createdBy')
//         .equalTo(uid)
//         .onValue
//         .map((event) {
//       final value = event.snapshot.value;
//       return value is Map ? value.length : 0;
//     });
//   }
//
//   /// Updates the editable profile fields. Email and referral code are not
//   /// editable.
//   Future<void> updateProfile({
//     required String name,
//     required String phone,
//     required String address,
//     required String city,
//     required String zipcode,
//   }) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) throw Exception('You are not signed in.');
//
//     await _db.ref('sales_admins/$uid').update({
//       'name': name,
//       'phone': '+91$phone',
//       'address': address,
//       'city': city,
//       'zipcode': zipcode,
//       'updatedAt': DateTime.now().toIso8601String(),
//     });
//   }
//
//   Future<void> signOut() => _auth.signOut();
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class SalesAdminProfile {
  final String name;
  final String email;
  final String phone; // stored as +91XXXXXXXXXX
  final String address;
  final String city;
  final String zipcode;
  final String referralCode;
  final String status;
  final String upiId; // payout UPI ID, empty until the sales admin saves it
  final num walletBalance;

  const SalesAdminProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.zipcode,
    required this.referralCode,
    required this.status,
    required this.upiId,
    required this.walletBalance,
  });

  /// Phone without the +91 prefix, for the edit form.
  String get phoneDigits => phone.replaceFirst(RegExp(r'^\+91'), '');

  factory SalesAdminProfile.fromMap(Map<String, dynamic> m) {
    String s(String key) => (m[key] ?? '').toString();
    return SalesAdminProfile(
      name: s('name'),
      email: s('email'),
      phone: s('phone'),
      address: s('address'),
      city: s('city'),
      zipcode: s('zipcode'),
      referralCode: s('referralCode'),
      status: s('status').isEmpty ? 'active' : s('status'),
      upiId: s('upiId'),
      walletBalance: m['walletBalance'] is num ? m['walletBalance'] as num : 0,
    );
  }
}

/// Data: sales_admins/{uid}
class SalesAdminRepository {
  SalesAdminRepository({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseDatabase _db;
  final FirebaseAuth _auth;

  /// Live profile of the signed-in sales admin. Emits null if it is missing.
  Stream<SalesAdminProfile?> watchProfile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _db.ref('sales_admins/$uid').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return null;
      return SalesAdminProfile.fromMap(Map<String, dynamic>.from(value));
    });
  }

  /// Live count of sellers added by the signed-in sales admin.
  Stream<int> watchSellerCount() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(0);

    return _db
        .ref('sellers')
        .orderByChild('createdBy')
        .equalTo(uid)
        .onValue
        .map((event) {
      final value = event.snapshot.value;
      return value is Map ? value.length : 0;
    });
  }

  /// Updates the editable profile fields. Email and referral code are not
  /// editable.
  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
    required String city,
    required String zipcode,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('You are not signed in.');

    await _db.ref('sales_admins/$uid').update({
      'name': name,
      'phone': '+91$phone',
      'address': address,
      'city': city,
      'zipcode': zipcode,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> signOut() => _auth.signOut();
}