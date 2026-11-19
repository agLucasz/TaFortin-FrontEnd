import 'dart:async';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/profile_draft.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/zip_code_address.dart';
import '../../domain/repositories/user_profile_repository.dart';
import '../datasources/user_profile_remote_data_source.dart';
import '../models/save_user_profile_request.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  UserProfileRepositoryImpl(this._remoteDataSource);

  final UserProfileRemoteDataSource _remoteDataSource;

  // Singleton no `get_it`: vive enquanto o app estiver aberto.
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<UserProfile?> getMyProfile() async {
    try {
      return (await _remoteDataSource.getMyProfile()).toEntity();
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<UserProfile> createProfile(ProfileDraft draft) async {
    final model = await _remoteDataSource.createProfile(SaveUserProfileRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<UserProfile> updateProfile(ProfileDraft draft) async {
    final model = await _remoteDataSource.updateProfile(SaveUserProfileRequest(draft));
    _changes.add(null);
    return model.toEntity();
  }

  @override
  Future<ZipCodeAddress?> findAddress(String zipCode) async {
    try {
      return (await _remoteDataSource.findAddress(zipCode)).toEntity();
    } on NotFoundException {
      return null;
    }
  }
}
