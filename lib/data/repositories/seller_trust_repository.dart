import 'package:firebase_database/firebase_database.dart';

import '../models/moderation_models.dart';

/// Data: sellers/{sellerId}/trust/{approvedCount, rejectedCount, reportCount, blocked}
class SellerTrustRepository {
  SellerTrustRepository({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  DatabaseReference _trustRef(String sellerId) =>
      _db.ref('sellers/$sellerId/trust');

  Future<SellerTrust> getTrust(String sellerId) async {
    final snap = await _trustRef(sellerId).get();
    if (!snap.exists || snap.value is! Map) return const SellerTrust();
    return SellerTrust.fromMap(snap.value as Map);
  }

  Future<void> _increment(String sellerId, String field) =>
      _trustRef(sellerId).child(field).set(ServerValue.increment(1));

  /// Ad approved aanapo (auto or admin) call pannunga
  Future<void> recordApproved(String sellerId) =>
      _increment(sellerId, 'approvedCount');

  /// Ad rejected aanapo (auto or admin) call pannunga
  Future<void> recordRejected(String sellerId) =>
      _increment(sellerId, 'rejectedCount');

  /// Reports la ad auto-hide aanapo call pannunga
  Future<void> recordReported(String sellerId) =>
      _increment(sellerId, 'reportCount');

  /// Admin seller ah block / unblock panna
  Future<void> setBlocked(String sellerId, bool blocked) =>
      _trustRef(sellerId).child('blocked').set(blocked);
}