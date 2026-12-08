import 'package:digitalads/data/repositories/sales_admin_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum SalesAdminEditStatus { idle, saving, success, failure }

class SalesAdminEditState {
  final SalesAdminEditStatus status;
  final String? message;

  const SalesAdminEditState({
    this.status = SalesAdminEditStatus.idle,
    this.message,
  });

  bool get isSaving => status == SalesAdminEditStatus.saving;
}

class SalesAdminEditCubit extends Cubit<SalesAdminEditState> {
  SalesAdminEditCubit(this._repo) : super(const SalesAdminEditState());

  final SalesAdminRepository _repo;

  Future<void> save({
    required String name,
    required String phone,
    required String address,
    required String? district,
    required String zipcode,
  }) async {
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    final cleanAddress = address.trim();
    final cleanZip = zipcode.trim();

    if (cleanName.isEmpty ||
        cleanPhone.isEmpty ||
        cleanAddress.isEmpty ||
        cleanZip.isEmpty ||
        district == null) {
      emit(const SalesAdminEditState(
        status: SalesAdminEditStatus.failure,
        message: 'Please fill all required fields.',
      ));
      return;
    }

    if (cleanPhone.length != 10) {
      emit(const SalesAdminEditState(
        status: SalesAdminEditStatus.failure,
        message: 'Please enter a valid 10-digit phone number.',
      ));
      return;
    }

    if (cleanZip.length != 6) {
      emit(const SalesAdminEditState(
        status: SalesAdminEditStatus.failure,
        message: 'Please enter a valid 6-digit zipcode.',
      ));
      return;
    }

    emit(const SalesAdminEditState(status: SalesAdminEditStatus.saving));

    try {
      await _repo.updateProfile(
        name: cleanName,
        phone: cleanPhone,
        address: cleanAddress,
        city: district,
        zipcode: cleanZip,
      );
      emit(const SalesAdminEditState(
        status: SalesAdminEditStatus.success,
        message: 'Profile updated successfully.',
      ));
    } catch (_) {
      emit(const SalesAdminEditState(
        status: SalesAdminEditStatus.failure,
        message: 'Unable to update your profile. Please try again.',
      ));
    }
  }
}