// import 'dart:async';
// import 'dart:io';
//
// import 'package:digitalads/data/repositories/banner_repository.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:geolocator/geolocator.dart';
//
// // ════════════════════════════════════════════════════════════════════════
// // SELLER: create a banner + see my banners
// // ════════════════════════════════════════════════════════════════════════
// class SellerBannerState {
//   final List<AppBanner> banners;
//   final BannerSettings settings;
//   final bool submitting;
//   final String? message;
//   final bool isError;
//
//   const SellerBannerState({
//     this.banners = const [],
//     this.settings = const BannerSettings(),
//     this.submitting = false,
//     this.message,
//     this.isError = false,
//   });
//
//   SellerBannerState copyWith({
//     List<AppBanner>? banners,
//     BannerSettings? settings,
//     bool? submitting,
//     String? message,
//     bool isError = false,
//     bool clearMessage = false,
//   }) {
//     return SellerBannerState(
//       banners: banners ?? this.banners,
//       settings: settings ?? this.settings,
//       submitting: submitting ?? this.submitting,
//       message: clearMessage ? null : (message ?? this.message),
//       isError: isError,
//     );
//   }
// }
//
// class SellerBannerCubit extends Cubit<SellerBannerState> {
//   SellerBannerCubit(this._repo) : super(const SellerBannerState()) {
//     _mineSub = _repo.watchMine().listen(
//           (list) => emit(state.copyWith(banners: list, clearMessage: true)),
//       onError: (_) {},
//     );
//     _settingsSub = _repo.watchSettings().listen(
//           (s) => emit(state.copyWith(settings: s, clearMessage: true)),
//       onError: (_) {},
//     );
//   }
//
//   final BannerRepository _repo;
//   StreamSubscription<List<AppBanner>>? _mineSub;
//   StreamSubscription<BannerSettings>? _settingsSub;
//
//   void _notify(String message, {required bool isError}) {
//     emit(state.copyWith(message: message, isError: isError, submitting: false));
//     emit(state.copyWith(clearMessage: true));
//   }
//
//   static const String paidMessage =
//       'Payment successful! Your banner is live now.';
//
//   /// Step 1: upload the image and get a Razorpay order from the server.
//   /// Returns null (and shows an error) if anything fails.
//   Future<BannerOrder?> prepareOrder(File? image) async {
//     if (image == null) {
//       _notify('Please choose a banner image.', isError: true);
//       return null;
//     }
//     if (!state.settings.isReady) {
//       _notify('Banner booking is not open yet.', isError: true);
//       return null;
//     }
//
//     emit(state.copyWith(submitting: true, clearMessage: true));
//     try {
//       return await _repo.createOrder(image);
//     } on BannerException catch (e) {
//       _notify(e.message, isError: true);
//     } catch (_) {
//       _notify('Could not start the payment. Please try again.', isError: true);
//     }
//     return null;
//   }
//
//   /// Step 2: Razorpay reported success -> the server verifies and publishes.
//   Future<void> confirmPayment({
//     required String orderId,
//     required String paymentId,
//     required String signature,
//   }) async {
//     emit(state.copyWith(submitting: true, clearMessage: true));
//     try {
//       await _repo.verifyPayment(
//         orderId: orderId,
//         paymentId: paymentId,
//         signature: signature,
//       );
//       _notify(paidMessage, isError: false);
//     } on BannerException catch (e) {
//       // Money may already be taken: the server also hears from Razorpay and
//       // will still publish the banner.
//       _notify(
//         '${e.message} If money was deducted, your banner will go live '
//             'automatically in a minute.',
//         isError: true,
//       );
//     } catch (_) {
//       _notify(
//         'Could not confirm the payment. If money was deducted, your banner '
//             'will go live automatically in a minute.',
//         isError: true,
//       );
//     }
//   }
//
//   void paymentFailed(String message) => _notify(message, isError: true);
//
//   @override
//   Future<void> close() async {
//     await _mineSub?.cancel();
//     await _settingsSub?.cancel();
//     return super.close();
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // SUPER ADMIN: review banners + set price / UPI
// // ════════════════════════════════════════════════════════════════════════
// class AdminBannerState {
//   final List<AppBanner> banners;
//   final BannerSettings settings;
//   final Set<String> busy;
//   final String? message;
//   final bool isError;
//
//   const AdminBannerState({
//     this.banners = const [],
//     this.settings = const BannerSettings(),
//     this.busy = const {},
//     this.message,
//     this.isError = false,
//   });
//
//   AdminBannerState copyWith({
//     List<AppBanner>? banners,
//     BannerSettings? settings,
//     Set<String>? busy,
//     String? message,
//     bool isError = false,
//     bool clearMessage = false,
//   }) {
//     return AdminBannerState(
//       banners: banners ?? this.banners,
//       settings: settings ?? this.settings,
//       busy: busy ?? this.busy,
//       message: clearMessage ? null : (message ?? this.message),
//       isError: isError,
//     );
//   }
// }
//
// class AdminBannerCubit extends Cubit<AdminBannerState> {
//   AdminBannerCubit(this._repo) : super(const AdminBannerState()) {
//     _allSub = _repo.watchAll().listen(
//           (list) => emit(state.copyWith(banners: list, clearMessage: true)),
//       onError: (_) {},
//     );
//     _settingsSub = _repo.watchSettings().listen(
//           (s) => emit(state.copyWith(settings: s, clearMessage: true)),
//       onError: (_) {},
//     );
//   }
//
//   final BannerRepository _repo;
//   StreamSubscription<List<AppBanner>>? _allSub;
//   StreamSubscription<BannerSettings>? _settingsSub;
//
//   void _notify(String message, {required bool isError}) {
//     emit(state.copyWith(message: message, isError: isError));
//     emit(state.copyWith(clearMessage: true));
//   }
//
//   void _setBusy(String id, bool on) {
//     final next = {...state.busy};
//     on ? next.add(id) : next.remove(id);
//     emit(state.copyWith(busy: next, clearMessage: true));
//   }
//
//   Future<void> approve(AppBanner b) async {
//     _setBusy(b.id, true);
//     try {
//       await _repo.approve(b);
//       _notify('Banner approved. It is live for ${b.days} days.',
//           isError: false);
//     } on BannerException catch (e) {
//       _notify(e.message, isError: true);
//     } catch (_) {
//       _notify('Could not approve the banner.', isError: true);
//     } finally {
//       _setBusy(b.id, false);
//     }
//   }
//
//   Future<void> takeDown(AppBanner b, String reason) async {
//     _setBusy(b.id, true);
//     try {
//       await _repo.takeDown(b, reason.trim().isEmpty ? 'Removed' : reason);
//       _notify('Banner removed.', isError: false);
//     } catch (_) {
//       _notify('Could not remove the banner.', isError: true);
//     } finally {
//       _setBusy(b.id, false);
//     }
//   }
//
//   Future<void> reject(AppBanner b, String reason) async {
//     _setBusy(b.id, true);
//     try {
//       await _repo.reject(b, reason.trim().isEmpty ? 'Not approved' : reason);
//       _notify('Banner rejected.', isError: false);
//     } on BannerException catch (e) {
//       _notify(e.message, isError: true);
//     } catch (_) {
//       _notify('Could not reject the banner.', isError: true);
//     } finally {
//       _setBusy(b.id, false);
//     }
//   }
//
//   Future<void> saveSettings({
//     required String priceText,
//     String upiId = '',
//   }) async {
//     final price = num.tryParse(priceText.trim());
//
//     if (price == null || price <= 0) {
//       _notify('Enter a valid price.', isError: true);
//       return;
//     }
//     try {
//       await _repo.saveSettings(price: price);
//       _notify('Banner settings saved.', isError: false);
//     } catch (_) {
//       _notify('Could not save the settings.', isError: true);
//     }
//   }
//
//   @override
//   Future<void> close() async {
//     await _allSub?.cancel();
//     await _settingsSub?.cancel();
//     return super.close();
//   }
// }
//
// // ════════════════════════════════════════════════════════════════════════
// // USER HOME: live banners near the user
// // ════════════════════════════════════════════════════════════════════════
// class BannerFeedCubit extends Cubit<List<AppBanner>> {
//   BannerFeedCubit(this._repo) : super(const []) {
//     _start();
//   }
//
//   final BannerRepository _repo;
//   StreamSubscription<List<AppBanner>>? _sub;
//   double? _userLat;
//   double? _userLng;
//
//   Future<void> _start() async {
//     try {
//       final uid = FirebaseAuth.instance.currentUser?.uid;
//       if (uid != null) {
//         final snap = await FirebaseDatabase.instance.ref('users/$uid').get();
//         if (snap.value is Map) {
//           final user = snap.value as Map;
//           if (user['latitude'] is num && user['longitude'] is num) {
//             _userLat = (user['latitude'] as num).toDouble();
//             _userLng = (user['longitude'] as num).toDouble();
//           }
//         }
//       }
//     } catch (_) {}
//
//     if (isClosed) return;
//
//     _sub = _repo.watchLive().listen(
//           (list) => emit(_nearestFirst(list)),
//       onError: (_) {},
//     );
//   }
//
//   /// The feed shows ads from every distance, so banners are not hidden by
//   /// distance either. Nearby banners are simply shown first.
//   List<AppBanner> _nearestFirst(List<AppBanner> list) {
//     if (_userLat == null || _userLng == null) return list;
//
//     double km(AppBanner b) {
//       if (b.latitude == null || b.longitude == null) return double.infinity;
//       return Geolocator.distanceBetween(
//         _userLat!,
//         _userLng!,
//         b.latitude!,
//         b.longitude!,
//       ) /
//           1000;
//     }
//
//     final sorted = [...list];
//     sorted.sort((a, b) => km(a).compareTo(km(b)));
//     return sorted;
//   }
//
//   @override
//   Future<void> close() async {
//     await _sub?.cancel();
//     return super.close();
//   }
// }

import 'dart:async';
import 'dart:io';

import 'package:digitalads/data/repositories/banner_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

// ════════════════════════════════════════════════════════════════════════
// SELLER: create a banner + see my banners
// ════════════════════════════════════════════════════════════════════════
class SellerBannerState {
  final List<AppBanner> banners;
  final BannerSettings settings;
  final bool submitting;
  final String? message;
  final bool isError;

  const SellerBannerState({
    this.banners = const [],
    this.settings = const BannerSettings(),
    this.submitting = false,
    this.message,
    this.isError = false,
  });

  SellerBannerState copyWith({
    List<AppBanner>? banners,
    BannerSettings? settings,
    bool? submitting,
    String? message,
    bool isError = false,
    bool clearMessage = false,
  }) {
    return SellerBannerState(
      banners: banners ?? this.banners,
      settings: settings ?? this.settings,
      submitting: submitting ?? this.submitting,
      message: clearMessage ? null : (message ?? this.message),
      isError: isError,
    );
  }
}

class SellerBannerCubit extends Cubit<SellerBannerState> {
  SellerBannerCubit(this._repo) : super(const SellerBannerState()) {
    _mineSub = _repo.watchMine().listen(
          (list) => emit(state.copyWith(banners: list, clearMessage: true)),
      onError: (_) {},
    );
    _settingsSub = _repo.watchSettings().listen(
          (s) => emit(state.copyWith(settings: s, clearMessage: true)),
      onError: (_) {},
    );
  }

  final BannerRepository _repo;
  StreamSubscription<List<AppBanner>>? _mineSub;
  StreamSubscription<BannerSettings>? _settingsSub;

  void _notify(String message, {required bool isError}) {
    emit(state.copyWith(message: message, isError: isError, submitting: false));
    emit(state.copyWith(clearMessage: true));
  }

  /// Manual mode: seller paid by UPI and typed the UTR.
  Future<void> submitManual({required File? image, required String utr}) async {
    if (image == null) {
      _notify('Please choose a banner image.', isError: true);
      return;
    }
    if (!state.settings.isReady) {
      _notify('Banner booking is not open yet.', isError: true);
      return;
    }
    if (utr.trim().isEmpty) {
      _notify('Enter the UPI transaction ID (UTR).', isError: true);
      return;
    }

    emit(state.copyWith(submitting: true, clearMessage: true));
    try {
      await _repo.submitManual(image: image, utr: utr);
      _notify('Submitted! Your banner goes live once the payment is approved.',
          isError: false);
    } on BannerException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Could not submit the banner. Please try again.', isError: true);
    }
  }

  static const String paidMessage =
      'Payment successful! Your banner is live now.';

  /// Step 1: upload the image and get a Razorpay order from the server.
  /// Returns null (and shows an error) if anything fails.
  Future<BannerOrder?> prepareOrder(File? image) async {
    if (image == null) {
      _notify('Please choose a banner image.', isError: true);
      return null;
    }
    if (!state.settings.isReady) {
      _notify('Banner booking is not open yet.', isError: true);
      return null;
    }

    emit(state.copyWith(submitting: true, clearMessage: true));
    try {
      return await _repo.createOrder(image);
    } on BannerException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Could not start the payment. Please try again.', isError: true);
    }
    return null;
  }

  /// Step 2: Razorpay reported success -> the server verifies and publishes.
  Future<void> confirmPayment({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    emit(state.copyWith(submitting: true, clearMessage: true));
    try {
      await _repo.verifyPayment(
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
      );
      _notify(paidMessage, isError: false);
    } on BannerException catch (e) {
      // Money may already be taken: the server also hears from Razorpay and
      // will still publish the banner.
      _notify(
        '${e.message} If money was deducted, your banner will go live '
            'automatically in a minute.',
        isError: true,
      );
    } catch (_) {
      _notify(
        'Could not confirm the payment. If money was deducted, your banner '
            'will go live automatically in a minute.',
        isError: true,
      );
    }
  }

  void paymentFailed(String message) => _notify(message, isError: true);

  @override
  Future<void> close() async {
    await _mineSub?.cancel();
    await _settingsSub?.cancel();
    return super.close();
  }
}

// ════════════════════════════════════════════════════════════════════════
// SUPER ADMIN: review banners + set price / UPI
// ════════════════════════════════════════════════════════════════════════
class AdminBannerState {
  final List<AppBanner> banners;
  final BannerSettings settings;
  final Set<String> busy;
  final String? message;
  final bool isError;

  const AdminBannerState({
    this.banners = const [],
    this.settings = const BannerSettings(),
    this.busy = const {},
    this.message,
    this.isError = false,
  });

  AdminBannerState copyWith({
    List<AppBanner>? banners,
    BannerSettings? settings,
    Set<String>? busy,
    String? message,
    bool isError = false,
    bool clearMessage = false,
  }) {
    return AdminBannerState(
      banners: banners ?? this.banners,
      settings: settings ?? this.settings,
      busy: busy ?? this.busy,
      message: clearMessage ? null : (message ?? this.message),
      isError: isError,
    );
  }
}

class AdminBannerCubit extends Cubit<AdminBannerState> {
  AdminBannerCubit(this._repo) : super(const AdminBannerState()) {
    _allSub = _repo.watchAll().listen(
          (list) => emit(state.copyWith(banners: list, clearMessage: true)),
      onError: (_) {},
    );
    _settingsSub = _repo.watchSettings().listen(
          (s) => emit(state.copyWith(settings: s, clearMessage: true)),
      onError: (_) {},
    );
  }

  final BannerRepository _repo;
  StreamSubscription<List<AppBanner>>? _allSub;
  StreamSubscription<BannerSettings>? _settingsSub;

  void _notify(String message, {required bool isError}) {
    emit(state.copyWith(message: message, isError: isError));
    emit(state.copyWith(clearMessage: true));
  }

  void _setBusy(String id, bool on) {
    final next = {...state.busy};
    on ? next.add(id) : next.remove(id);
    emit(state.copyWith(busy: next, clearMessage: true));
  }

  Future<void> approve(AppBanner b) async {
    _setBusy(b.id, true);
    try {
      await _repo.approve(b);
      _notify('Banner approved. It is live for ${b.days} days.',
          isError: false);
    } on BannerException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Could not approve the banner.', isError: true);
    } finally {
      _setBusy(b.id, false);
    }
  }

  Future<void> takeDown(AppBanner b, String reason) async {
    _setBusy(b.id, true);
    try {
      await _repo.takeDown(b, reason.trim().isEmpty ? 'Removed' : reason);
      _notify('Banner removed.', isError: false);
    } catch (_) {
      _notify('Could not remove the banner.', isError: true);
    } finally {
      _setBusy(b.id, false);
    }
  }

  Future<void> reject(AppBanner b, String reason) async {
    _setBusy(b.id, true);
    try {
      await _repo.reject(b, reason.trim().isEmpty ? 'Not approved' : reason);
      _notify('Banner rejected.', isError: false);
    } on BannerException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Could not reject the banner.', isError: true);
    } finally {
      _setBusy(b.id, false);
    }
  }

  Future<void> saveSettings({
    required String priceText,
    String upiId = '',
    String mode = 'manual',
  }) async {
    final price = num.tryParse(priceText.trim());

    if (price == null || price <= 0) {
      _notify('Enter a valid price.', isError: true);
      return;
    }
    if (mode == 'manual' && upiId.trim().isEmpty) {
      _notify('Enter the UPI ID that receives the payments.', isError: true);
      return;
    }
    try {
      await _repo.saveSettings(price: price, upiId: upiId, mode: mode);
      _notify('Banner settings saved.', isError: false);
    } catch (_) {
      _notify('Could not save the settings.', isError: true);
    }
  }

  @override
  Future<void> close() async {
    await _allSub?.cancel();
    await _settingsSub?.cancel();
    return super.close();
  }
}

// ════════════════════════════════════════════════════════════════════════
// USER HOME: live banners near the user
// ════════════════════════════════════════════════════════════════════════
class BannerFeedCubit extends Cubit<List<AppBanner>> {
  BannerFeedCubit(this._repo) : super(const []) {
    _start();
  }

  final BannerRepository _repo;
  StreamSubscription<List<AppBanner>>? _sub;
  double? _userLat;
  double? _userLng;

  Future<void> _start() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        final snap = await FirebaseDatabase.instance.ref('users/$uid').get();
        if (snap.value is Map) {
          final user = snap.value as Map;
          if (user['latitude'] is num && user['longitude'] is num) {
            _userLat = (user['latitude'] as num).toDouble();
            _userLng = (user['longitude'] as num).toDouble();
          }
        }
      }
    } catch (_) {}

    if (isClosed) return;

    _sub = _repo.watchLive().listen(
          (list) => emit(_nearestFirst(list)),
      onError: (_) {},
    );
  }

  /// The feed shows ads from every distance, so banners are not hidden by
  /// distance either. Nearby banners are simply shown first.
  List<AppBanner> _nearestFirst(List<AppBanner> list) {
    if (_userLat == null || _userLng == null) return list;

    double km(AppBanner b) {
      if (b.latitude == null || b.longitude == null) return double.infinity;
      return Geolocator.distanceBetween(
        _userLat!,
        _userLng!,
        b.latitude!,
        b.longitude!,
      ) /
          1000;
    }

    final sorted = [...list];
    sorted.sort((a, b) => km(a).compareTo(km(b)));
    return sorted;
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}