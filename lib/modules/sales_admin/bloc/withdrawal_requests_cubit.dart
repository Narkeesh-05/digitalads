import 'dart:async';

import 'package:digitalads/data/repositories/sales_withdrawal_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WithdrawalRequestsState {
  final bool loading;
  final List<SalesWithdrawal> requests;
  final String? processingId;
  final String? message;
  final bool isError;

  const WithdrawalRequestsState({
    this.loading = true,
    this.requests = const [],
    this.processingId,
    this.message,
    this.isError = false,
  });

  WithdrawalRequestsState copyWith({
    bool? loading,
    List<SalesWithdrawal>? requests,
    String? processingId,
    bool clearProcessing = false,
    String? message,
    bool isError = false,
    bool clearMessage = false,
  }) {
    return WithdrawalRequestsState(
      loading: loading ?? this.loading,
      requests: requests ?? this.requests,
      processingId: clearProcessing ? null : (processingId ?? this.processingId),
      message: clearMessage ? null : (message ?? this.message),
      isError: isError,
    );
  }
}

class WithdrawalRequestsCubit extends Cubit<WithdrawalRequestsState> {
  WithdrawalRequestsCubit(this._repo) : super(const WithdrawalRequestsState()) {
    _sub = _repo.watchAll().listen(
          (list) => emit(
        state.copyWith(loading: false, requests: list, clearMessage: true),
      ),
      onError: (_) => emit(state.copyWith(loading: false)),
    );
  }

  final SalesWithdrawalRepository _repo;
  StreamSubscription<List<SalesWithdrawal>>? _sub;

  void _notify(String message, {required bool isError}) {
    emit(state.copyWith(
      message: message,
      isError: isError,
      clearProcessing: true,
    ));
    emit(state.copyWith(clearMessage: true));
  }

  Future<void> markPaid(SalesWithdrawal request) async {
    emit(state.copyWith(processingId: request.id, clearMessage: true));
    try {
      await _repo.markPaid(request);
      _notify('Marked as paid.', isError: false);
    } on WithdrawalException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Unable to update this request. Please try again.', isError: true);
    }
  }

  Future<void> reject(SalesWithdrawal request) async {
    emit(state.copyWith(processingId: request.id, clearMessage: true));
    try {
      await _repo.reject(request);
      _notify('Request rejected.', isError: false);
    } on WithdrawalException catch (e) {
      _notify(e.message, isError: true);
    } catch (_) {
      _notify('Unable to update this request. Please try again.', isError: true);
    }
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}