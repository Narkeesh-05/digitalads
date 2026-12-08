import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:digitalads/data/repositories/sales_admin_repository.dart';
class SalesAdminState {
  final bool loading;
  final SalesAdminProfile? profile;
  final int sellerCount;
  final String? error;

  const SalesAdminState({
    this.loading = true,
    this.profile,
    this.sellerCount = 0,
    this.error,
  });
}

class SalesAdminCubit extends Cubit<SalesAdminState> {
  SalesAdminCubit(this._repo) : super(const SalesAdminState()) {
    _profileSub = _repo.watchProfile().listen(
          (profile) {
        if (profile == null) {
          emit(SalesAdminState(
            loading: false,
            sellerCount: state.sellerCount,
            error: 'Your sales admin profile could not be found.',
          ));
        } else {
          emit(SalesAdminState(
            loading: false,
            profile: profile,
            sellerCount: state.sellerCount,
          ));
        }
      },
      onError: (_) => emit(SalesAdminState(
        loading: false,
        sellerCount: state.sellerCount,
        error: 'Unable to load your profile. Please try again.',
      )),
    );

    _countSub = _repo.watchSellerCount().listen(
          (count) => emit(SalesAdminState(
        loading: state.loading,
        profile: state.profile,
        sellerCount: count,
        error: state.error,
      )),
      onError: (_) {},
    );
  }

  final SalesAdminRepository _repo;
  StreamSubscription<SalesAdminProfile?>? _profileSub;
  StreamSubscription<int>? _countSub;

  Future<void> signOut() => _repo.signOut();

  @override
  Future<void> close() async {
    await _profileSub?.cancel();
    await _countSub?.cancel();
    return super.close();
  }
}