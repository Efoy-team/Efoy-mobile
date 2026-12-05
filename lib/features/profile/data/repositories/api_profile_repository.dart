import 'package:dio/dio.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/patient_profile.dart';
import '../models/update_profile_request.dart';

/// Real REST API implementation of [ProfileRepository].
class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._dio);

  final Dio _dio;

  @override
  Future<PatientProfile> getMyProfile() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.patientsMe,
      );
      return PatientProfile.fromJson(response.data!);
    } on DioException catch (error) {
      throw AppFailure.fromDioException(error);
    }
  }

  @override
  Future<PatientProfile> updateMyProfile(UpdateProfileRequest request) async {
    try {
      final response = await _dio.patch<Map<String, dynamic>>(
        ApiEndpoints.patientsMe,
        data: request.toJson(),
      );
      return PatientProfile.fromJson(response.data!);
    } on DioException catch (error) {
      throw AppFailure.fromDioException(error);
    }
  }
}
