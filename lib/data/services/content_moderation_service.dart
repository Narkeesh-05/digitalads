// import 'dart:io';
//
// import 'package:firebase_database/firebase_database.dart';
// import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
//
// class TextCheck {
//   final String? hardBlockedWord; // null means clean
//   final List<String> softFlags;
//   const TextCheck({this.hardBlockedWord, this.softFlags = const []});
//   bool get isHardBlocked => hardBlockedWord != null;
// }
//
// class ImageCheck {
//   final List<String> softFlags;
//   const ImageCheck({this.softFlags = const []});
// }
//
// /// Keyword lists live in Firebase at `config/moderation`, so a Super Admin
// /// can change them without an app update. If this node exists, it REPLACES
// /// the built-in defaults below.
// ///
// ///   config/moderation/blockedWords              -> ad is rejected
// ///   config/moderation/suspiciousWords           -> ad goes to admin review
// ///   config/moderation/suspiciousImageLabels     -> ad goes to admin review
// ///
// /// Matching rules:
// ///   "casino"  -> matches the whole word only (casino, not "casinos")
// ///   "casino*" -> matches any word that STARTS with it (casino, casinos)
// ///   "gambl*"  -> gambling, gambler, gamble ...
// class ContentModerationService {
//   ContentModerationService({FirebaseDatabase? db})
//       : _db = db ?? FirebaseDatabase.instance;
//
//   final FirebaseDatabase _db;
//
//   List<String> _blockedWords = const [
//     'porn*',
//     'xxx',
//     'nude*',
//     'nsfw',
//     'escort*',
//     'casino*',
//     'gambl*',
//     'betting',
//     'satta',
//     'matka',
//     'cocaine',
//     'heroin',
//   ];
//   List<String> _suspiciousWords = const [
//     'loan*',
//     'lottery',
//     'investment*',
//     'wa.me',
//     'telegram',
//   ];
//   // ML Kit base-model label names. Test with real photos and tune this list.
//   List<String> _suspiciousLabels = const [
//     'selfie',
//     'meme',
//     'screenshot',
//     'weapon',
//   ];
//   bool _loaded = false;
//
//   Future<void> _loadConfig() async {
//     if (_loaded) return;
//     try {
//       final snap = await _db.ref('config/moderation').get();
//       if (snap.exists && snap.value is Map) {
//         final m = Map<dynamic, dynamic>.from(snap.value as Map);
//         _blockedWords = _toList(m['blockedWords'], _blockedWords);
//         _suspiciousWords = _toList(m['suspiciousWords'], _suspiciousWords);
//         _suspiciousLabels =
//             _toList(m['suspiciousImageLabels'], _suspiciousLabels);
//       }
//     } catch (_) {
//       // If the config cannot be read, the built-in defaults are used.
//     }
//     _loaded = true;
//   }
//
//   List<String> _toList(dynamic v, List<String> fallback) {
//     if (v is List) {
//       return v.whereType<String>().map((e) => e.toLowerCase()).toList();
//     }
//     if (v is Map) {
//       return v.values.whereType<String>().map((e) => e.toLowerCase()).toList();
//     }
//     return fallback;
//   }
//
//   bool _matches(String text, String entry) {
//     final isPrefix = entry.endsWith('*');
//     final word = isPrefix ? entry.substring(0, entry.length - 1) : entry;
//     if (word.isEmpty) return false;
//
//     // Word boundary on the left; on the right only for exact-word entries.
//     final end = isPrefix ? '' : r'($|[^\p{L}\p{N}])';
//     final pattern = RegExp(
//       '(^|[^\\p{L}\\p{N}])${RegExp.escape(word)}$end',
//       unicode: true,
//     );
//     return pattern.hasMatch(text);
//   }
//
//   /// Catches simple obfuscation such as "c4sino" or "p0rn".
//   String _normalizeLeet(String text) {
//     const map = {
//       '0': 'o',
//       '1': 'i',
//       '3': 'e',
//       '4': 'a',
//       '5': 's',
//       '7': 't',
//       '@': 'a',
//       r'$': 's',
//     };
//     final sb = StringBuffer();
//     for (final ch in text.split('')) {
//       sb.write(map[ch] ?? ch);
//     }
//     return sb.toString();
//   }
//
//   Future<TextCheck> checkText(String text) async {
//     await _loadConfig();
//     final original = text.toLowerCase();
//     final normalized = _normalizeLeet(original);
//
//     for (final w in _blockedWords) {
//       if (_matches(original, w) || _matches(normalized, w)) {
//         return TextCheck(hardBlockedWord: w);
//       }
//     }
//
//     final soft = <String>[];
//     for (final w in _suspiciousWords) {
//       if (_matches(original, w)) {
//         soft.add('Suspicious word: $w');
//       }
//     }
//     return TextCheck(softFlags: soft);
//   }
//
//   /// On-device image check (free). NOTE: the ML Kit labeler detects objects,
//   /// not adult content. Use the Cloudinary moderation add-on for that. This
//   /// check only flags images that look unrelated to a product or service.
//   Future<ImageCheck> checkImages(List<File> images) async {
//     await _loadConfig();
//     if (images.isEmpty) return const ImageCheck();
//
//     final labeler = ImageLabeler(
//       options: ImageLabelerOptions(confidenceThreshold: 0.65),
//     );
//     final flags = <String>{};
//     try {
//       for (final file in images) {
//         final labels = await labeler.processImage(InputImage.fromFile(file));
//         for (final l in labels) {
//           final name = l.label.toLowerCase();
//           if (_suspiciousLabels.contains(name)) {
//             flags.add('Image label: ${l.label}');
//           }
//         }
//       }
//     } catch (_) {
//       // A failed image check must never block the post.
//     } finally {
//       await labeler.close();
//     }
//     return ImageCheck(softFlags: flags.toList());
//   }
// }

import 'dart:io';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

class TextCheck {
  final String? hardBlockedWord; // null means clean
  final List<String> softFlags;
  const TextCheck({this.hardBlockedWord, this.softFlags = const []});
  bool get isHardBlocked => hardBlockedWord != null;
}

class ImageCheck {
  final String? hardBlockedLabel; // null means no blocked content found
  final List<String> softFlags;
  const ImageCheck({this.hardBlockedLabel, this.softFlags = const []});
  bool get isHardBlocked => hardBlockedLabel != null;
}

/// Keyword lists live in Firebase at `config/moderation`, so a Super Admin
/// can change them without an app update. If this node exists, it REPLACES
/// the built-in defaults below.
///
///   config/moderation/blockedWords              -> ad is rejected
///   config/moderation/suspiciousWords           -> ad goes to admin review
///   config/moderation/suspiciousImageLabels     -> ad goes to admin review
///
/// Matching rules:
///   "casino"  -> matches the whole word only (casino, not "casinos")
///   "casino*" -> matches any word that STARTS with it (casino, casinos)
///   "gambl*"  -> gambling, gambler, gamble ...
class ContentModerationService {
  ContentModerationService({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;

  List<String> _blockedWords = const [
    'porn*',
    'xxx',
    'nude*',
    'nsfw',
    'escort*',
    'casino*',
    'gambl*',
    'betting',
    'satta',
    'matka',
    'cocaine',
    'heroin',
  ];
  List<String> _suspiciousWords = const [
    'loan*',
    'lottery',
    'investment*',
    'wa.me',
    'telegram',
    // Money-making / gaming claims: sent to admin review.
    'earn money',
    'earn cash',
    'earn daily',
    'win money',
    'win cash',
    'real money',
    'quick money',
    'easy money',
    'daily income',
    'jackpot',
    'lucky draw',
    'rummy',
    'teen patti',
    'fantasy',
    'prediction*',
  ];
  // Image labels that reject the ad before anything is uploaded.
  List<String> _blockedLabels = const [
    'casino',
    'gambling',
    'slot machine',
    'roulette',
    'poker',
  ];
  // ML Kit base-model label names. Test with real photos and tune this list.
  List<String> _suspiciousLabels = const [
    'selfie',
    'meme',
    'screenshot',
    'weapon',
    'poker',
    'casino',
    'gambling',
    'playing card',
    'card game',
    'slot machine',
    'roulette',
    'dice',
  ];
  bool _loaded = false;

  Future<void> _loadConfig() async {
    if (_loaded) return;
    try {
      final snap = await _db.ref('config/moderation').get();
      if (snap.exists && snap.value is Map) {
        final m = Map<dynamic, dynamic>.from(snap.value as Map);
        _blockedWords = _toList(m['blockedWords'], _blockedWords);
        _suspiciousWords = _toList(m['suspiciousWords'], _suspiciousWords);
        _suspiciousLabels =
            _toList(m['suspiciousImageLabels'], _suspiciousLabels);
        _blockedLabels = _toList(m['blockedImageLabels'], _blockedLabels);
      }
    } catch (_) {
      // If the config cannot be read, the built-in defaults are used.
    }
    _loaded = true;
  }

  List<String> _toList(dynamic v, List<String> fallback) {
    if (v is List) {
      return v.whereType<String>().map((e) => e.toLowerCase()).toList();
    }
    if (v is Map) {
      return v.values.whereType<String>().map((e) => e.toLowerCase()).toList();
    }
    return fallback;
  }

  bool _matches(String text, String entry) {
    final isPrefix = entry.endsWith('*');
    final word = isPrefix ? entry.substring(0, entry.length - 1) : entry;
    if (word.isEmpty) return false;

    // Word boundary on the left; on the right only for exact-word entries.
    final end = isPrefix ? '' : r'($|[^\p{L}\p{N}])';
    final pattern = RegExp(
      '(^|[^\\p{L}\\p{N}])${RegExp.escape(word)}$end',
      unicode: true,
    );
    return pattern.hasMatch(text);
  }

  /// Catches simple obfuscation such as "c4sino" or "p0rn".
  String _normalizeLeet(String text) {
    const map = {
      '0': 'o',
      '1': 'i',
      '3': 'e',
      '4': 'a',
      '5': 's',
      '7': 't',
      '@': 'a',
      r'$': 's',
    };
    final sb = StringBuffer();
    for (final ch in text.split('')) {
      sb.write(map[ch] ?? ch);
    }
    return sb.toString();
  }

  Future<TextCheck> checkText(String text) async {
    await _loadConfig();
    final original = text.toLowerCase();
    final normalized = _normalizeLeet(original);

    for (final w in _blockedWords) {
      if (_matches(original, w) || _matches(normalized, w)) {
        return TextCheck(hardBlockedWord: w);
      }
    }

    final soft = <String>[];
    for (final w in _suspiciousWords) {
      if (_matches(original, w)) {
        soft.add('Suspicious word: $w');
      }
    }
    return TextCheck(softFlags: soft);
  }

  /// On-device image check (free). NOTE: the ML Kit labeler detects objects,
  /// not adult content. Use the Cloudinary moderation add-on for that. This
  /// check only flags images that look unrelated to a product or service.
  Future<ImageCheck> checkImages(List<File> images) async {
    await _loadConfig();
    if (images.isEmpty) return const ImageCheck();

    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.65),
    );
    final flags = <String>{};
    if (kDebugMode) debugPrint('IMAGE CHECK: ${images.length} image(s)');
    try {
      for (final file in images) {
        final labels = await labeler.processImage(InputImage.fromFile(file));
        for (final l in labels) {
          final name = l.label.toLowerCase();
          if (kDebugMode) {
            debugPrint('IMAGE LABEL: ${l.label} (${l.confidence.toStringAsFixed(2)})');
          }
          if (_blockedLabels.any((b) => name.contains(b))) {
            return ImageCheck(hardBlockedLabel: l.label);
          }
          if (_suspiciousLabels.any((s) => name.contains(s))) {
            flags.add('Image label: ${l.label}');
          }
        }
      }
    } catch (_) {
      // A failed image check must never block the post.
    } finally {
      await labeler.close();
    }
    return ImageCheck(softFlags: flags.toList());
  }
}