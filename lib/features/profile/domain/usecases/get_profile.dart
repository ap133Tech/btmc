// lib/features/profile/domain/usecases/get_profile.dart

import 'package:injectable/injectable.dart';

import '../../../../core/typedefs/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

@injectable
class GetProfile extends UseCase<Profile, NoParams> {
  const GetProfile(this._repository);

  final ProfileRepository _repository;

  @override
  ResultFuture<Profile> call(NoParams params) => _repository.getProfile();
}
