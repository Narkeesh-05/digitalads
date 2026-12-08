// import 'package:digitalads/data/models/ad_form_data.dart';
// import 'package:digitalads/data/repositories/ad_draft_repository.dart';
// import 'package:digitalads/data/repositories/ad_repository.dart';
// import 'package:digitalads/data/repositories/media_upload_repository.dart';
// import 'package:digitalads/data/services/location_service.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:stream_transform/stream_transform.dart';
// import 'dart:io';
// import 'package:digitalads/data/models/moderation_models.dart';
// import 'package:digitalads/data/services/ad_moderation_service.dart';
// import '../../../../../data/services/ad_moderation_service.dart';
// import 'ad_form_event.dart';
// import 'ad_form_state.dart';
//
// EventTransformer<E> _debounce<E>(Duration duration) =>
//         (events, mapper) => events.debounce(duration).switchMap(mapper);
//
// class AdFormBloc extends Bloc<AdFormEvent, AdFormState> {
//   final AdModerationService _moderation;
//
//   final String? adId;
//   final AdRepository _ads;
//   final MediaUploadRepository _media;
//   final AdDraftRepository _drafts;
//   final LocationService _location;
//
//   bool _posted = false;
//
//   bool get isEdit => adId != null;
//
//   AdFormBloc({
//     AdModerationService? moderation,
//     this.adId,
//     required AdRepository ads,
//     required MediaUploadRepository media,
//     required AdDraftRepository drafts,
//     required LocationService location,
//   })    : _moderation = moderation ?? AdModerationService(),
//         _ads = ads,
//         _media = media,
//         _drafts = drafts,
//         _location = location,
//         super(adId != null ? AdFormLoading() : AdFormInitial()) {
//     on<AdFormStarted>(_onStarted);
//     on<DraftChanged>(
//       _onDraftChanged,
//       transformer: _debounce(const Duration(milliseconds: 500)),
//     );
//     on<SubmitAd>(_onSubmit);
//   }
//
//   Future<void> _onStarted(
//       AdFormStarted event,
//       Emitter<AdFormState> emit,
//       ) async {
//     if (isEdit) {
//       emit(AdFormLoading());
//       try {
//         emit(AdFormLoaded(await _ads.fetchAdForEdit(adId!)));
//       } on AdException catch (e) {
//         emit(AdFormLoadFailed(e.message));
//       } catch (_) {
//         emit(AdFormLoadFailed('Unable to load ad. Please try again.'));
//       }
//     } else {
//       final draft = await _drafts.restore();
//       if (draft != null) emit(AdFormLoaded(draft, fromDraft: true));
//     }
//   }
//
//   Future<void> _onDraftChanged(
//       DraftChanged event,
//       Emitter<AdFormState> emit,
//       ) async {
//     if (isEdit || _posted) return;
//     await _drafts.save(event.data);
//   }
//   //
//   // Future<void> _onSubmit(SubmitAd event, Emitter<AdFormState> emit) async {
//   //   final error = AdFormValidator.validate(event.data);
//   //   if (error != null) {
//   //     emit(AdFormFailure(error));
//   //     return;
//   //   }
//   //
//   //   emit(AdFormSubmitting());
//   //
//   //   try {
//   //     final imageUrls = await _media.resolveImages(event.data.images);
//   //     final videoUrl = await _media.resolveVideo(
//   //       newVideo: event.data.video,
//   //       existingUrl: event.data.existingVideoUrl,
//   //     );
//   //
//   //     if (isEdit) {
//   //       await _ads.updateAd(
//   //         adId: adId!,
//   //         data: event.data,
//   //         imageUrls: imageUrls,
//   //         videoUrl: videoUrl,
//   //       );
//   //     } else {
//   //       final pos = await _location.current();
//   //       await _ads.createAd(
//   //         data: event.data,
//   //         imageUrls: imageUrls,
//   //         videoUrl: videoUrl,
//   //         latitude: pos?.latitude,
//   //         longitude: pos?.longitude, moderationStatus: '',
//   //       );
//   //       _posted = true;
//   //       await _drafts.clear();
//   //     }
//   //
//   //     emit(AdFormSuccess(isEdit: isEdit));
//   //   } on AdException catch (e) {
//   //     emit(AdFormFailure(e.message));
//   //   } catch (e) {
//   //     emit(AdFormFailure('Error: $e'));
//   //   }
//   // }
//
//
// }

import 'dart:io';

import 'package:digitalads/data/models/ad_form_data.dart';
import 'package:digitalads/data/models/moderation_models.dart';
import 'package:digitalads/data/repositories/ad_draft_repository.dart';
import 'package:digitalads/data/repositories/ad_repository.dart';
import 'package:digitalads/data/repositories/media_upload_repository.dart';
import 'package:digitalads/data/services/ad_moderation_service.dart';
import 'package:digitalads/data/services/location_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:stream_transform/stream_transform.dart';

import 'ad_form_event.dart';
import 'ad_form_state.dart';

EventTransformer<E> _debounce<E>(Duration duration) =>
        (events, mapper) => events.debounce(duration).switchMap(mapper);

class AdFormBloc extends Bloc<AdFormEvent, AdFormState> {
  final AdModerationService _moderation;

  final String? adId;
  final AdRepository _ads;
  final MediaUploadRepository _media;
  final AdDraftRepository _drafts;
  final LocationService _location;

  bool _posted = false;

  bool get isEdit => adId != null;

  AdFormBloc({
    AdModerationService? moderation,
    this.adId,
    required AdRepository ads,
    required MediaUploadRepository media,
    required AdDraftRepository drafts,
    required LocationService location,
  })  : _moderation = moderation ?? AdModerationService(),
        _ads = ads,
        _media = media,
        _drafts = drafts,
        _location = location,
        super(adId != null ? AdFormLoading() : AdFormInitial()) {
    on<AdFormStarted>(_onStarted);
    on<DraftChanged>(
      _onDraftChanged,
      transformer: _debounce(const Duration(milliseconds: 500)),
    );
    on<SubmitAd>(_onSubmit);
  }

  Future<void> _onStarted(
      AdFormStarted event,
      Emitter<AdFormState> emit,
      ) async {
    if (isEdit) {
      emit(AdFormLoading());
      try {
        emit(AdFormLoaded(await _ads.fetchAdForEdit(adId!)));
      } on AdException catch (e) {
        emit(AdFormLoadFailed(e.message));
      } catch (_) {
        emit(AdFormLoadFailed('Unable to load ad. Please try again.'));
      }
    } else {
      final draft = await _drafts.restore();
      if (draft != null) emit(AdFormLoaded(draft, fromDraft: true));
    }
  }

  Future<void> _onDraftChanged(
      DraftChanged event,
      Emitter<AdFormState> emit,
      ) async {
    if (isEdit || _posted) return;
    await _drafts.save(event.data);
  }

  /// Trust count update fail aanalum ad post aagiruchu, so error eduthu
  /// user ku kaamikka vendam.
  Future<void> _recordOutcomeSafely(ModerationResult result) async {
    try {
      await _moderation.recordOutcome(_ads.currentUid, result);
    } catch (_) {}
  }

  Future<void> _onSubmit(SubmitAd event, Emitter<AdFormState> emit) async {
    final error = AdFormValidator.validate(event.data);
    if (error != null) {
      emit(AdFormFailure(error));
      return;
    }

    emit(AdFormSubmitting());

    try {
      final isSeller = await _ads.isSeller();

      // Moderation: new ad ku mattum, Cloudinary upload ku MUNNADI
      ModerationResult? moderation;
      if (!isEdit) {
        moderation = await _moderation.evaluate(
          role: isSeller ? 'seller' : 'admin',
          sellerId: _ads.currentUid,
          title: event.data.title,
          description: event.data.description,
          images: event.data.images.whereType<File>().toList(),
        );

        if (moderation.decision == ModerationDecision.rejected) {
          if (isSeller) await _recordOutcomeSafely(moderation);
          emit(AdFormFailure(moderation.reason ?? 'This ad cannot be posted.'));
          return;
        }
      }

      final imageUrls = await _media.resolveImages(event.data.images);
      final videoUrl = await _media.resolveVideo(
        newVideo: event.data.video,
        existingUrl: event.data.existingVideoUrl,
      );

      if (isEdit) {
        await _ads.updateAd(
          adId: adId!,
          data: event.data,
          imageUrls: imageUrls,
          videoUrl: videoUrl,
        );
      } else {
        final pos = await _location.current();
        await _ads.createAd(
          data: event.data,
          imageUrls: imageUrls,
          videoUrl: videoUrl,
          moderationStatus: moderation!.status,
          reviewFlags: moderation.flags,
          latitude: pos?.latitude,
          longitude: pos?.longitude,
        );
        if (isSeller) await _recordOutcomeSafely(moderation);
        _posted = true;
        await _drafts.clear();
      }

      emit(AdFormSuccess(isEdit: isEdit));
    } on AdException catch (e) {
      emit(AdFormFailure(e.message));
    } catch (e) {
      emit(AdFormFailure('Error: $e'));
    }
  }
}