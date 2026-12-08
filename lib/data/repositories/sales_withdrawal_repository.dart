// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
//
// class WithdrawalException implements Exception {
//   final String message;
//   WithdrawalException(this.message);
//
//   @override
//   String toString() => message;
// }
//
// class SalesWithdrawal {
//   final String id;
//   final String salesAdminId;
//   final String name;
//   final String phone;
//   final String upiId;
//   final String status; // pending | paid | rejected
//   final num amount;
//   final String createdAt;
//
//   const SalesWithdrawal({
//     required this.id,
//     required this.salesAdminId,
//     required this.name,
//     required this.phone,
//     required this.upiId,
//     required this.status,
//     required this.amount,
//     required this.createdAt,
//   });
//
//   bool get isPending => status == 'pending';
//   bool get isPaid => status == 'paid';
//
//   factory SalesWithdrawal.fromMap(String id, Map<String, dynamic> m) {
//     String s(String key) => (m[key] ?? '').toString();
//     return SalesWithdrawal(
//       id: id,
//       salesAdminId: s('salesAdminId'),
//       name: s('name'),
//       phone: s('phone'),
//       upiId: s('upiId'),
//       status: s('status').isEmpty ? 'pending' : s('status'),
//       amount: m['amount'] is num ? m['amount'] as num : 0,
//       createdAt: s('createdAt'),
//     );
//   }
//
//   String get requestedOn {
//     final date = DateTime.tryParse(createdAt);
//     if (date == null) return '-';
//     const months = [
//       'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
//       'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
//     ];
//     return '${date.day} ${months[date.month - 1]} ${date.year}';
//   }
// }
//
// /// Data: sales_admin_withdrawals/{requestId}
// ///
// /// The wallet balance is only reduced when the Super Admin marks a request
// /// as paid, so a pending request never changes the balance by itself.
// class SalesWithdrawalRepository {
//   SalesWithdrawalRepository({FirebaseDatabase? db, FirebaseAuth? auth})
//       : _db = db ?? FirebaseDatabase.instance,
//         _auth = auth ?? FirebaseAuth.instance;
//
//   static const num minWithdrawal = 100;
//   static const String _node = 'sales_admin_withdrawals';
//
//   final FirebaseDatabase _db;
//   final FirebaseAuth _auth;
//
//   List<SalesWithdrawal> _parse(DatabaseEvent event) {
//     final raw = event.snapshot.value;
//     if (raw is! Map) return [];
//
//     final list = <SalesWithdrawal>[];
//     for (final entry in raw.entries) {
//       if (entry.value is Map) {
//         list.add(
//           SalesWithdrawal.fromMap(
//             entry.key.toString(),
//             Map<String, dynamic>.from(entry.value as Map),
//           ),
//         );
//       }
//     }
//     list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
//     return list;
//   }
//
//   // ── Sales admin side ────────────────────────────────────────────────
//
//   Stream<List<SalesWithdrawal>> watchMine() {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) return Stream.value(const []);
//
//     return _db
//         .ref(_node)
//         .orderByChild('salesAdminId')
//         .equalTo(uid)
//         .onValue
//         .map(_parse);
//   }
//
//   Future<void> requestWithdrawal({
//     required num amount,
//     required String upiId,
//   }) async {
//     final uid = _auth.currentUser?.uid;
//     if (uid == null) throw WithdrawalException('You are not signed in.');
//
//     final profileSnap = await _db.ref('sales_admins/$uid').get();
//     if (!profileSnap.exists || profileSnap.value is! Map) {
//       throw WithdrawalException('Your profile could not be found.');
//     }
//     final profile = Map<String, dynamic>.from(profileSnap.value as Map);
//     final balance =
//     profile['walletBalance'] is num ? profile['walletBalance'] as num : 0;
//
//     if (amount < minWithdrawal) {
//       throw WithdrawalException(
//         'The minimum withdrawal amount is ₹$minWithdrawal.',
//       );
//     }
//
//     // Money already requested but not yet paid cannot be requested again.
//     final mine = await _db
//         .ref(_node)
//         .orderByChild('salesAdminId')
//         .equalTo(uid)
//         .get();
//     num pending = 0;
//     if (mine.value is Map) {
//       for (final v in (mine.value as Map).values) {
//         if (v is Map && v['status'] == 'pending' && v['amount'] is num) {
//           pending += v['amount'] as num;
//         }
//       }
//     }
//
//     if (amount > balance - pending) {
//       throw WithdrawalException('The amount is more than your available balance.');
//     }
//
//     await _db.ref(_node).push().set({
//       'salesAdminId': uid,
//       'name': (profile['name'] ?? '').toString(),
//       'phone': (profile['phone'] ?? '').toString(),
//       'amount': amount,
//       'upiId': upiId,
//       'status': 'pending',
//       'createdAt': DateTime.now().toIso8601String(),
//     });
//   }
//
//   // ── Super admin side ────────────────────────────────────────────────
//
//   Stream<List<SalesWithdrawal>> watchAll() =>
//       _db.ref(_node).onValue.map(_parse);
//
//   /// Marks the request as paid and reduces the sales admin's wallet in one
//   /// atomic write.
//   Future<void> markPaid(SalesWithdrawal request) async {
//     final statusSnap = await _db.ref('$_node/${request.id}/status').get();
//     if (statusSnap.value != 'pending') {
//       throw WithdrawalException('This request has already been processed.');
//     }
//
//     final walletSnap = await _db
//         .ref('sales_admins/${request.salesAdminId}/walletBalance')
//         .get();
//     final balance = walletSnap.value is num ? walletSnap.value as num : 0;
//     if (balance < request.amount) {
//       throw WithdrawalException(
//         "The sales admin's wallet balance is lower than this request.",
//       );
//     }
//
//     await _db.ref().update({
//       'sales_admins/${request.salesAdminId}/walletBalance':
//       ServerValue.increment(-request.amount),
//       '$_node/${request.id}/status': 'paid',
//       '$_node/${request.id}/paidAt': DateTime.now().toIso8601String(),
//     });
//   }
//
//   Future<void> reject(SalesWithdrawal request) async {
//     final statusSnap = await _db.ref('$_node/${request.id}/status').get();
//     if (statusSnap.value != 'pending') {
//       throw WithdrawalException('This request has already been processed.');
//     }
//
//     await _db.ref().update({
//       '$_node/${request.id}/status': 'rejected',
//       '$_node/${request.id}/rejectedAt': DateTime.now().toIso8601String(),
//     });
//   }
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class WithdrawalException implements Exception {
  final String message;
  WithdrawalException(this.message);

  @override
  String toString() => message;
}

class SalesWithdrawal {
  final String id;
  final String salesAdminId;
  final String name;
  final String phone;
  final String upiId;
  final String status; // pending | paid | rejected
  final String source; // request | weekly
  final num amount;
  final String createdAt;

  const SalesWithdrawal({
    required this.id,
    required this.salesAdminId,
    required this.name,
    required this.phone,
    required this.upiId,
    required this.status,
    required this.source,
    required this.amount,
    required this.createdAt,
  });

  bool get isPending => status == 'pending';
  bool get isPaid => status == 'paid';
  bool get isWeekly => source == 'weekly';

  factory SalesWithdrawal.fromMap(String id, Map<String, dynamic> m) {
    String s(String key) => (m[key] ?? '').toString();
    return SalesWithdrawal(
      id: id,
      salesAdminId: s('salesAdminId'),
      name: s('name'),
      phone: s('phone'),
      upiId: s('upiId'),
      status: s('status').isEmpty ? 'pending' : s('status'),
      source: s('source').isEmpty ? 'request' : s('source'),
      amount: m['amount'] is num ? m['amount'] as num : 0,
      createdAt: s('createdAt'),
    );
  }

  String get requestedOn {
    final date = DateTime.tryParse(createdAt);
    if (date == null) return '-';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

/// One sales admin who has money waiting to be paid in the weekly payout.
class SalesAdminDue {
  final String uid;
  final String name;
  final String phone;
  final String upiId;
  final num balance;

  /// Money already covered by an older, still-pending withdrawal request.
  final num pending;

  const SalesAdminDue({
    required this.uid,
    required this.name,
    required this.phone,
    required this.upiId,
    required this.balance,
    required this.pending,
  });

  /// What the weekly payout should send.
  num get due => balance - pending;

  bool get hasUpi => upiId.trim().isNotEmpty;
}

/// Data: sales_admin_withdrawals/{requestId}
///
/// Two ways money leaves a wallet:
///  - weekly payout (Super Admin pays the due amount and marks it paid), and
///  - the older manual request flow (still supported for existing requests).
///
/// The wallet balance is only reduced when money is actually paid.
class SalesWithdrawalRepository {
  SalesWithdrawalRepository({FirebaseDatabase? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseDatabase.instance,
        _auth = auth ?? FirebaseAuth.instance;

  static const num minWithdrawal = 100;
  static const String _node = 'sales_admin_withdrawals';

  final FirebaseDatabase _db;
  final FirebaseAuth _auth;

  List<SalesWithdrawal> _parse(DatabaseEvent event) {
    final raw = event.snapshot.value;
    if (raw is! Map) return [];

    final list = <SalesWithdrawal>[];
    for (final entry in raw.entries) {
      if (entry.value is Map) {
        list.add(
          SalesWithdrawal.fromMap(
            entry.key.toString(),
            Map<String, dynamic>.from(entry.value as Map),
          ),
        );
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // ── Sales admin side ────────────────────────────────────────────────

  Stream<List<SalesWithdrawal>> watchMine() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);

    return _db
        .ref(_node)
        .orderByChild('salesAdminId')
        .equalTo(uid)
        .onValue
        .map(_parse);
  }

  /// Saves the UPI ID the weekly payout is sent to.
  Future<void> saveUpiId(String upiId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw WithdrawalException('You are not signed in.');

    await _db.ref('sales_admins/$uid').update({
      'upiId': upiId,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> requestWithdrawal({
    required num amount,
    required String upiId,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw WithdrawalException('You are not signed in.');

    final profileSnap = await _db.ref('sales_admins/$uid').get();
    if (!profileSnap.exists || profileSnap.value is! Map) {
      throw WithdrawalException('Your profile could not be found.');
    }
    final profile = Map<String, dynamic>.from(profileSnap.value as Map);
    final balance =
    profile['walletBalance'] is num ? profile['walletBalance'] as num : 0;

    if (amount < minWithdrawal) {
      throw WithdrawalException(
        'The minimum withdrawal amount is ₹$minWithdrawal.',
      );
    }

    // Money already requested but not yet paid cannot be requested again.
    final mine = await _db
        .ref(_node)
        .orderByChild('salesAdminId')
        .equalTo(uid)
        .get();
    num pending = 0;
    if (mine.value is Map) {
      for (final v in (mine.value as Map).values) {
        if (v is Map && v['status'] == 'pending' && v['amount'] is num) {
          pending += v['amount'] as num;
        }
      }
    }

    if (amount > balance - pending) {
      throw WithdrawalException('The amount is more than your available balance.');
    }

    await _db.ref(_node).push().set({
      'salesAdminId': uid,
      'name': (profile['name'] ?? '').toString(),
      'phone': (profile['phone'] ?? '').toString(),
      'amount': amount,
      'upiId': upiId,
      'status': 'pending',
      'source': 'request',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Super admin side ────────────────────────────────────────────────

  Stream<List<SalesWithdrawal>> watchAll() =>
      _db.ref(_node).onValue.map(_parse);

  /// Marks the request as paid and reduces the sales admin's wallet in one
  /// atomic write.
  Future<void> markPaid(SalesWithdrawal request) async {
    final statusSnap = await _db.ref('$_node/${request.id}/status').get();
    if (statusSnap.value != 'pending') {
      throw WithdrawalException('This request has already been processed.');
    }

    final walletSnap = await _db
        .ref('sales_admins/${request.salesAdminId}/walletBalance')
        .get();
    final balance = walletSnap.value is num ? walletSnap.value as num : 0;
    if (balance < request.amount) {
      throw WithdrawalException(
        "The sales admin's wallet balance is lower than this request.",
      );
    }

    await _db.ref().update({
      'sales_admins/${request.salesAdminId}/walletBalance':
      ServerValue.increment(-request.amount),
      '$_node/${request.id}/status': 'paid',
      '$_node/${request.id}/paidAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> reject(SalesWithdrawal request) async {
    final statusSnap = await _db.ref('$_node/${request.id}/status').get();
    if (statusSnap.value != 'pending') {
      throw WithdrawalException('This request has already been processed.');
    }

    await _db.ref().update({
      '$_node/${request.id}/status': 'rejected',
      '$_node/${request.id}/rejectedAt': DateTime.now().toIso8601String(),
    });
  }

  // ── Weekly payout (Super Admin) ─────────────────────────────────────

  /// Pending (old-style) request totals, keyed by sales admin id.
  Future<Map<String, num>> _pendingByAdmin() async {
    final snap = await _db.ref(_node).get();
    final totals = <String, num>{};
    if (snap.value is Map) {
      for (final v in (snap.value as Map).values) {
        if (v is Map && v['status'] == 'pending' && v['amount'] is num) {
          final id = (v['salesAdminId'] ?? '').toString();
          totals[id] = (totals[id] ?? 0) + (v['amount'] as num);
        }
      }
    }
    return totals;
  }

  /// Every sales admin with money waiting to be paid, biggest amount first.
  Stream<List<SalesAdminDue>> watchDue() {
    return _db.ref('sales_admins').onValue.asyncMap((event) async {
      final raw = event.snapshot.value;
      if (raw is! Map) return <SalesAdminDue>[];

      final pendingMap = await _pendingByAdmin();
      final list = <SalesAdminDue>[];

      for (final entry in raw.entries) {
        if (entry.value is! Map) continue;
        final m = Map<String, dynamic>.from(entry.value as Map);
        final uid = entry.key.toString();

        final item = SalesAdminDue(
          uid: uid,
          name: (m['name'] ?? '').toString(),
          phone: (m['phone'] ?? '').toString(),
          upiId: (m['upiId'] ?? '').toString(),
          balance: m['walletBalance'] is num ? m['walletBalance'] as num : 0,
          pending: pendingMap[uid] ?? 0,
        );
        if (item.due > 0) list.add(item);
      }

      list.sort((a, b) => b.due.compareTo(a.due));
      return list;
    });
  }

  /// Call after the Super Admin has paid [due] to the sales admin's UPI ID.
  /// Re-reads the live balance, then reduces the wallet and writes the payout
  /// record in one atomic update. Returns the amount that was marked paid.
  Future<num> payOut(SalesAdminDue due) async {
    final walletSnap =
    await _db.ref('sales_admins/${due.uid}/walletBalance').get();
    final balance = walletSnap.value is num ? walletSnap.value as num : 0;

    final pending = (await _pendingByAdmin())[due.uid] ?? 0;
    final amount = balance - pending;

    if (amount <= 0) {
      throw WithdrawalException('Nothing is due for this sales admin.');
    }

    final key = _db.ref(_node).push().key;
    if (key == null) throw WithdrawalException('Could not create the record.');

    final now = DateTime.now().toIso8601String();

    await _db.ref().update({
      'sales_admins/${due.uid}/walletBalance': ServerValue.increment(-amount),
      '$_node/$key': {
        'salesAdminId': due.uid,
        'name': due.name,
        'phone': due.phone,
        'amount': amount,
        'upiId': due.upiId,
        'status': 'paid',
        'source': 'weekly',
        'createdAt': now,
        'paidAt': now,
        'paidBy': _auth.currentUser?.uid,
      },
    });

    return amount;
  }
}