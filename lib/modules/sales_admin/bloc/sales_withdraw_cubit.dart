// import 'dart:async';
//
// import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// class SalesWithdrawState {
//   final List<SalesWithdrawal> requests;
//   final bool submitting;
//   final String? message;
//   final bool isError;
//
//   const SalesWithdrawState({
//     this.requests = const [],
//     this.submitting = false,
//     this.message,
//     this.isError = false,
//   });
//
//   /// Total of requests that are still waiting to be paid.
//   num get pendingTotal => requests
//       .where((r) => r.isPending)
//       .fold<num>(0, (sum, r) => sum + r.amount);
//
//   SalesWithdrawState copyWith({
//     List<SalesWithdrawal>? requests,
//     bool? submitting,
//     String? message,
//     bool isError = false,
//     bool clearMessage = false,
//   }) {
//     return SalesWithdrawState(
//       requests: requests ?? this.requests,
//       submitting: submitting ?? this.submitting,
//       message: clearMessage ? null : (message ?? this.message),
//       isError: isError,
//     );
//   }
// }
//
// class SalesWithdrawCubit extends Cubit<SalesWithdrawState> {
//   SalesWithdrawCubit(this._repo) : super(const SalesWithdrawState()) {
//     _sub = _repo.watchMine().listen(
//           (list) => emit(state.copyWith(requests: list, clearMessage: true)),
//       onError: (_) {},
//     );
//   }
//
//   final SalesWithdrawalRepository _repo;
//   StreamSubscription<List<SalesWithdrawal>>? _sub;
//
//   static final RegExp _upiPattern =
//   RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$');
//
//   void _notify(String message, {required bool isError}) {
//     emit(state.copyWith(message: message, isError: isError, submitting: false));
//     emit(state.copyWith(clearMessage: true));
//   }
//
//   Future<void> submit({
//     required String amountText,
//     required String upiId,
//   }) async {
//     final amount = num.tryParse(amountText.trim());
//     final upi = upiId.trim();
//
//     if (amount == null || amount <= 0) {
//       _notify('Please enter a valid amount.', isError: true);
//       return;
//     }
//     if (!_upiPattern.hasMatch(upi)) {
//       _notify(
//         'Please enter a valid UPI ID, for example name@bank.',
//         isError: true,
//       );
//       return;
//     }
//
//     emit(state.copyWith(submitting: true, clearMessage: true));
//
//     try {
//       await _repo.requestWithdrawal(amount: amount, upiId: upi);
//       _notify('Withdrawal request submitted.', isError: false);
//     } on WithdrawalException catch (e) {
//       _notify(e.message, isError: true);
//     } catch (_) {
//       _notify('Unable to submit your request. Please try again.', isError: true);
//     }
//   }
//
//   @override
//   Future<void> close() async {
//     await _sub?.cancel();
//     return super.close();
//   }
// }

import 'dart:async';

import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SalesWithdrawState {
  final List<SalesWithdrawal> requests;
  final bool submitting;
  final String? message;
  final bool isError;

  const SalesWithdrawState({
    this.requests = const [],
    this.submitting = false,
    this.message,
    this.isError = false,
  });

  /// Total of requests that are still waiting to be paid.
  num get pendingTotal => requests
      .where((r) => r.isPending)
      .fold<num>(0, (sum, r) => sum + r.amount);

  SalesWithdrawState copyWith({
    List<SalesWithdrawal>? requests,
    bool? submitting,
    String? message,
    bool isError = false,
    bool clearMessage = false,
  }) {
    return SalesWithdrawState(
      requests: requests ?? this.requests,
      submitting: submitting ?? this.submitting,
      message: clearMessage ? null : (message ?? this.message),
      isError: isError,
    );
  }
}

class SalesWithdrawCubit extends Cubit<SalesWithdrawState> {
  SalesWithdrawCubit(this._repo) : super(const SalesWithdrawState()) {
    _sub = _repo.watchMine().listen(
          (list) => emit(state.copyWith(requests: list, clearMessage: true)),
      onError: (_) {},
    );
  }

  final SalesWithdrawalRepository _repo;
  StreamSubscription<List<SalesWithdrawal>>? _sub;

  static final RegExp _upiPattern =
  RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$');

  void _notify(String message, {required bool isError}) {
    emit(state.copyWith(message: message, isError: isError, submitting: false));
    emit(state.copyWith(clearMessage: true));
  }

  /// Saves the UPI ID that the weekly payout is sent to.
  Future<void> saveUpi(String upiId) async {
    final upi = upiId.trim();

    if (!_upiPattern.hasMatch(upi)) {
      _notify(
        'Please enter a valid UPI ID, for example name@bank.',
        isError: true,
      );
      return;
    }

    emit(state.copyWith(submitting: true, clearMessage: true));

    try {
      await _repo.saveUpiId(upi);
      _notify('UPI ID saved.', isError: false);
    } on WithdrawalException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Unable to save your UPI ID. Please try again.', isError: true);
    }
  }

  Future<void> submit({
    required String amountText,
    required String upiId,
  }) async {
    final amount = num.tryParse(amountText.trim());
    final upi = upiId.trim();

    if (amount == null || amount <= 0) {
      _notify('Please enter a valid amount.', isError: true);
      return;
    }
    if (!_upiPattern.hasMatch(upi)) {
      _notify(
        'Please enter a valid UPI ID, for example name@bank.',
        isError: true,
      );
      return;
    }

    emit(state.copyWith(submitting: true, clearMessage: true));

    try {
      await _repo.requestWithdrawal(amount: amount, upiId: upi);
      _notify('Withdrawal request submitted.', isError: false);
    } on WithdrawalException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Unable to submit your request. Please try again.', isError: true);
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}