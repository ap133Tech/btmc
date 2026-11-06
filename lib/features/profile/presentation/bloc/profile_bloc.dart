// lib/features/profile/presentation/bloc/profile_bloc.dart

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/profile.dart';
import '../../domain/usecases/delete_profile_document.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/upload_profile_document.dart';

part 'profile_event.dart';
part 'profile_state.dart';

@injectable
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(
    this._getProfile,
    this._updateProfile,
    this._deleteProfileDocument,
    this._uploadProfileDocument,
  ) : super(const ProfileState()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileUpdateSubmitted>(_onUpdateSubmitted);
    on<ProfileDocumentDeleted>(_onDocumentDeleted);
    on<ProfileDocumentUploadSubmitted>(_onDocumentUploadSubmitted);
  }

  final GetProfile _getProfile;
  final UpdateProfile _updateProfile;
  final DeleteProfileDocument _deleteProfileDocument;
  final UploadProfileDocument _uploadProfileDocument;

  Future<void> _onRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loading));
    final result = await _getProfile(const NoParams());
    result.when(
      (profile) =>
          emit(state.copyWith(status: ProfileStatus.loaded, profile: profile)),
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onUpdateSubmitted(
    ProfileUpdateSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.updating));
    final result = await _updateProfile(event.params);
    result.when(
      (profile) => emit(
        state.copyWith(
          status: ProfileStatus.updated,
          profile: profile,
          successMessage: 'Profile updated successfully.',
        ),
      ),
      (failure) => emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure.message,
        ),
      ),
    );
  }

  Future<void> _onDocumentDeleted(
    ProfileDocumentDeleted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.updating));
    final result = await _deleteProfileDocument(event.documentId);
    if (result.isSuccess()) {
      final profileRes = await _getProfile(const NoParams());
      profileRes.when(
        (profile) => emit(
          state.copyWith(
            status: ProfileStatus.updated,
            profile: profile,
            successMessage: 'Document deleted successfully.',
          ),
        ),
        (_) => emit(
          state.copyWith(
            status: ProfileStatus.updated,
            successMessage: 'Document deleted successfully.',
          ),
        ),
      );
    } else {
      final failure = result.tryGetError();
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure?.message ?? 'Failed to delete document',
        ),
      );
    }
  }

  Future<void> _onDocumentUploadSubmitted(
    ProfileDocumentUploadSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.updating));
    final result = await _uploadProfileDocument(event.params);
    if (result.isSuccess()) {
      final profileRes = await _getProfile(const NoParams());
      profileRes.when(
        (profile) => emit(
          state.copyWith(
            status: ProfileStatus.updated,
            profile: profile,
            successMessage: 'Document uploaded successfully.',
          ),
        ),
        (_) => emit(
          state.copyWith(
            status: ProfileStatus.updated,
            successMessage: 'Document uploaded successfully.',
          ),
        ),
      );
    } else {
      final failure = result.tryGetError();
      emit(
        state.copyWith(
          status: ProfileStatus.failure,
          errorMessage: failure?.message ?? 'Failed to upload document',
        ),
      );
    }
  }
}
