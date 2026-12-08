// import 'dart:io';
//
// import '../models/moderation_models.dart';
// import '../repositories/seller_trust_repository.dart';
// import 'content_moderation_service.dart';
//
// class AdModerationService {
//   AdModerationService({
//     ContentModerationService? content,
//     SellerTrustRepository? trustRepo,
//   })  : _content = content ?? ContentModerationService(),
//         _trustRepo = trustRepo ?? SellerTrustRepository();
//
//   final ContentModerationService _content;
//   final SellerTrustRepository _trustRepo;
//
//   static const String _blockedContentMessage =
//       'Your ad contains content that is not permitted on DigitalAds. '
//       'Please review the title and description and try again.';
//
//   static const String _restrictedAccountMessage =
//       'Your seller account is currently restricted from posting ads. '
//       'Please contact support for assistance.';
//
//   /// Call this BEFORE uploading media, so rejected ads waste no uploads.
//   Future<ModerationResult> evaluate({
//     required String role, // 'seller' | 'admin' | 'super_admin'
//     required String sellerId,
//     required String title,
//     required String description,
//     required List<File> images,
//   }) async {
//     // Admins and Super Admins skip trust checks and soft flags,
//     // but blocked words apply to everyone.
//     if (role != 'seller') {
//       final text = await _content.checkText('$title $description');
//       if (text.isHardBlocked) {
//         return const ModerationResult(
//           ModerationDecision.rejected,
//           reason: _blockedContentMessage,
//         );
//       }
//       return const ModerationResult(ModerationDecision.approved);
//     }
//
//     final trust = await _trustRepo.getTrust(sellerId);
//
//     if (trust.isBlocked) {
//       return const ModerationResult(
//         ModerationDecision.rejected,
//         reason: _restrictedAccountMessage,
//       );
//     }
//
//     // 1) Text check: a blocked word means automatic rejection.
//     final text = await _content.checkText('$title $description');
//     if (text.isHardBlocked) {
//       return const ModerationResult(
//         ModerationDecision.rejected,
//         reason: _blockedContentMessage,
//       );
//     }
//
//     // 2) Image check.
//     final img = await _content.checkImages(images);
//     final softFlags = [...text.softFlags, ...img.softFlags];
//
//     // 3) Decision based on the seller's trust level.
//     switch (trust.level) {
//       case TrustLevel.flagged:
//       // Flagged sellers: every ad goes to admin review.
//         return ModerationResult(
//           ModerationDecision.pending,
//           flags: ['Flagged seller', ...softFlags],
//         );
//       case TrustLevel.trusted:
//       // Trusted sellers: soft flags are ignored, the ad goes live.
//       // Problems are caught by user reports.
//         return const ModerationResult(ModerationDecision.approved);
//       case TrustLevel.newSeller:
//         return softFlags.isEmpty
//             ? const ModerationResult(ModerationDecision.approved)
//             : ModerationResult(ModerationDecision.pending, flags: softFlags);
//     }
//   }
//
//   /// Updates the seller's trust counters after an ad is saved or rejected.
//   Future<void> recordOutcome(String sellerId, ModerationResult result) async {
//     switch (result.decision) {
//       case ModerationDecision.approved:
//         await _trustRepo.recordApproved(sellerId);
//       case ModerationDecision.rejected:
//         await _trustRepo.recordRejected(sellerId);
//       case ModerationDecision.pending:
//         break; // Counted once an admin approves or rejects it.
//     }
//   }
// }

import 'dart:io';

import '../models/moderation_models.dart';
import '../repositories/seller_trust_repository.dart';
import 'content_moderation_service.dart';

class AdModerationService {
  AdModerationService({
    ContentModerationService? content,
    SellerTrustRepository? trustRepo,
  })  : _content = content ?? ContentModerationService(),
        _trustRepo = trustRepo ?? SellerTrustRepository();

  final ContentModerationService _content;
  final SellerTrustRepository _trustRepo;

  /// A new seller's first ads are always reviewed by an admin, even when the
  /// automatic checks find nothing. Set to 0 to turn this off.
  static const int reviewFirstAds = 3;

  static const String _blockedContentMessage =
      'Your ad contains content that is not permitted on DigitalAds. '
      'Please review the title and description and try again.';

  static const String _blockedImageMessage =
      'One or more of your images are not permitted on DigitalAds. '
      'Please choose different images and try again.';

  static const String _restrictedAccountMessage =
      'Your seller account is currently restricted from posting ads. '
      'Please contact support for assistance.';

  /// Call this BEFORE uploading media, so rejected ads waste no uploads.
  Future<ModerationResult> evaluate({
    required String role, // 'seller' | 'admin' | 'super_admin'
    required String sellerId,
    required String title,
    required String description,
    required List<File> images,
  }) async {
    // Admins and Super Admins skip trust checks and soft flags,
    // but blocked words apply to everyone.
    if (role != 'seller') {
      final text = await _content.checkText('$title $description');
      if (text.isHardBlocked) {
        return const ModerationResult(
          ModerationDecision.rejected,
          reason: _blockedContentMessage,
        );
      }
      final adminImg = await _content.checkImages(images);
      if (adminImg.isHardBlocked) {
        return const ModerationResult(
          ModerationDecision.rejected,
          reason: _blockedImageMessage,
        );
      }
      return const ModerationResult(ModerationDecision.approved);
    }

    final trust = await _trustRepo.getTrust(sellerId);

    if (trust.isBlocked) {
      return const ModerationResult(
        ModerationDecision.rejected,
        reason: _restrictedAccountMessage,
      );
    }

    // 1) Text check: a blocked word means automatic rejection.
    final text = await _content.checkText('$title $description');
    if (text.isHardBlocked) {
      return const ModerationResult(
        ModerationDecision.rejected,
        reason: _blockedContentMessage,
      );
    }

    // 2) Image check.
    final img = await _content.checkImages(images);
    if (img.isHardBlocked) {
      return const ModerationResult(
        ModerationDecision.rejected,
        reason: _blockedImageMessage,
      );
    }
    final softFlags = [...text.softFlags, ...img.softFlags];

    // 3) Decision based on the seller's trust level.
    switch (trust.level) {
      case TrustLevel.flagged:
      // Flagged sellers: every ad goes to admin review.
        return ModerationResult(
          ModerationDecision.pending,
          flags: ['Flagged seller', ...softFlags],
        );
      case TrustLevel.trusted:
      // Trusted sellers: soft flags are ignored, the ad goes live.
      // Problems are caught by user reports.
        return const ModerationResult(ModerationDecision.approved);
      case TrustLevel.newSeller:
        if (trust.approvedCount < reviewFirstAds) {
          return ModerationResult(
            ModerationDecision.pending,
            flags: ['New seller: first ads require review', ...softFlags],
          );
        }
        return softFlags.isEmpty
            ? const ModerationResult(ModerationDecision.approved)
            : ModerationResult(ModerationDecision.pending, flags: softFlags);
    }
  }

  /// Updates the seller's trust counters after an ad is saved or rejected.
  Future<void> recordOutcome(String sellerId, ModerationResult result) async {
    switch (result.decision) {
      case ModerationDecision.approved:
        await _trustRepo.recordApproved(sellerId);
      case ModerationDecision.rejected:
        await _trustRepo.recordRejected(sellerId);
      case ModerationDecision.pending:
        break; // Counted once an admin approves or rejects it.
    }
  }
}