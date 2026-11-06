part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

class ProfileUpdateSubmitted extends ProfileEvent {
  const ProfileUpdateSubmitted(this.params);

  final UpdateProfileParams params;

  @override
  List<Object?> get props => [params];
}

class ProfileDocumentDeleted extends ProfileEvent {
  const ProfileDocumentDeleted(this.documentId);

  final int documentId;

  @override
  List<Object?> get props => [documentId];
}

class ProfileDocumentUploadSubmitted extends ProfileEvent {
  const ProfileDocumentUploadSubmitted(this.params);

  final UploadDocumentParams params;

  @override
  List<Object?> get props => [params];
}
