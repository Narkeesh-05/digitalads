enum ModerationDecision { approved, pending, rejected }

class ModerationResult {
  final ModerationDecision decision;

  /// Seller ku kaamikka (rejected na)
  final String? reason;

  /// Admin review ku (pending na) - enna suspicious nu
  final List<String> flags;

  const ModerationResult(this.decision, {this.reason, this.flags = const []});

  /// Firebase `ads/{adId}/status` la store panna
  String get status => decision.name; // approved | pending | rejected
}

enum TrustLevel { newSeller, trusted, flagged }

class SellerTrust {
  final int approvedCount;
  final int rejectedCount;
  final int reportCount;
  final bool isBlocked;

  const SellerTrust({
    this.approvedCount = 0,
    this.rejectedCount = 0,
    this.reportCount = 0,
    this.isBlocked = false,
  });

  factory SellerTrust.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) return const SellerTrust();
    int n(dynamic v) => v is num ? v.toInt() : 0;
    return SellerTrust(
      approvedCount: n(m['approvedCount']),
      rejectedCount: n(m['rejectedCount']),
      reportCount: n(m['reportCount']),
      isBlocked: m['blocked'] == true,
    );
  }

  // Thresholds - venumna maathikalam
  static const int trustedAfterApproved = 5;
  static const int flaggedAfterRejected = 3;
  static const int flaggedAfterReports = 3;

  TrustLevel get level {
    if (rejectedCount >= flaggedAfterRejected ||
        reportCount >= flaggedAfterReports) {
      return TrustLevel.flagged;
    }
    if (approvedCount >= trustedAfterApproved &&
        rejectedCount == 0 &&
        reportCount == 0) {
      return TrustLevel.trusted;
    }
    return TrustLevel.newSeller;
  }
}