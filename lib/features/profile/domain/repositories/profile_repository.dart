import '../../data/models/patient_profile.dart';
import '../../data/models/update_profile_request.dart';

/// Contract for reading and updating the signed-in patient's profile.
abstract interface class ProfileRepository {
  Future<PatientProfile> getMyProfile();
  Future<PatientProfile> updateMyProfile(UpdateProfileRequest request);
}
