// lib/features/profile/data/datasources/profile_remote_data_source.dart

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/dio_exception_mapper.dart';
import '../../../../core/network/response_parser.dart';
import '../../domain/usecases/update_profile.dart';
import '../models/profile_model.dart';

import '../../domain/usecases/upload_profile_document.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  Future<ProfileModel> updateProfile(UpdateProfileParams params);
  Future<void> deleteDocument(int documentId);
  Future<void> uploadDocument(UploadDocumentParams params);
}

@Injectable(as: ProfileRemoteDataSource)
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  const ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final responseFuture = _dio.get('/profile');
      final docsFuture = _dio.get('/profile/documents');

      final results = await Future.wait([
        responseFuture,
        docsFuture.catchError(
          (_) => Response(requestOptions: RequestOptions(path: '')),
        ),
      ]);

      final response = results[0];
      final docsResponse = results[1];

      final rawMap = extractObject(response.data, keys: const ['user']);

      if (docsResponse.data is Map<String, dynamic> &&
          docsResponse.data['documents'] != null) {
        rawMap['documents'] = docsResponse.data['documents'];
      } else if (response.data is Map<String, dynamic> &&
          response.data['documents'] != null) {
        rawMap['documents'] = response.data['documents'];
      }

      return ProfileModel.fromJson(rawMap);
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<ProfileModel> updateProfile(UpdateProfileParams params) async {
    try {
      dynamic data;
      if (params.hasFiles) {
        final map = <String, dynamic>{};
        if (params.mobileNumber2 != null && params.mobileNumber2!.isNotEmpty) {
          map['mobile_number_2'] = params.mobileNumber2;
        }
        if (params.isDriver) {
          if (params.licenseNumber != null &&
              params.licenseNumber!.isNotEmpty) {
            map['license_number'] = params.licenseNumber;
          }
          if (params.licenseExpiryDate != null &&
              params.licenseExpiryDate!.isNotEmpty) {
            map['license_expiry_date'] = params.licenseExpiryDate;
          }
          if (params.licenseDocumentPath != null &&
              params.licenseDocumentPath!.isNotEmpty) {
            map['license_document'] = await MultipartFile.fromFile(
              params.licenseDocumentPath!,
              filename: params.licenseDocumentPath!.split('/').last,
            );
          }
        }
        if (params.aadhaarDocumentPath != null &&
            params.aadhaarDocumentPath!.isNotEmpty) {
          map['aadhaar_document'] = await MultipartFile.fromFile(
            params.aadhaarDocumentPath!,
            filename: params.aadhaarDocumentPath!.split('/').last,
          );
        }
        data = FormData.fromMap(map);
      } else {
        data = params.toJson();
      }

      final response = await _dio.put('/profile', data: data);
      return ProfileModel.fromJson(
        extractObject(response.data, keys: const ['user']),
      );
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> deleteDocument(int documentId) async {
    try {
      await _dio.delete('/profile/documents/$documentId');
    } on DioException catch (e) {
      mapDioException(e);
    }
  }

  @override
  Future<void> uploadDocument(UploadDocumentParams params) async {
    try {
      final map = <String, dynamic>{
        'document_type': params.documentType,
        'file': await MultipartFile.fromFile(
          params.filePath,
          filename: params.filePath.split('/').last,
        ),
      };
      if (params.documentNumber != null && params.documentNumber!.isNotEmpty) {
        map['document_number'] = params.documentNumber;
      }
      if (params.issueDate != null && params.issueDate!.isNotEmpty) {
        map['issue_date'] = params.issueDate;
      }
      if (params.expiryDate != null && params.expiryDate!.isNotEmpty) {
        map['expiry_date'] = params.expiryDate;
      }
      if (params.notes != null && params.notes!.isNotEmpty) {
        map['notes'] = params.notes;
      }
      final formData = FormData.fromMap(map);
      await _dio.post('/profile/documents', data: formData);
    } on DioException catch (e) {
      mapDioException(e);
    }
  }
}
