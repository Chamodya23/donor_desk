import '../models/volunteer_model.dart';
import '../../features/volunteer/data/datasources/volunteer_datasource.dart';

class VolunteerRepository {
  final VolunteerDataSource _volunteerDataSource = VolunteerDataSource();

  // Create a new volunteer application
  Future<String> createVolunteerApplication(VolunteerModel volunteer) async {
    return await _volunteerDataSource.createVolunteerApplication(volunteer);
  }

  // Get volunteer applications by user ID
  Future<List<VolunteerModel>> getVolunteerApplicationsByUser(String userId) async {
    return await _volunteerDataSource.getVolunteerApplicationsByUser(userId);
  }

  // Get all volunteer applications (for admin)
  Future<List<VolunteerModel>> getAllVolunteerApplications() async {
    return await _volunteerDataSource.getAllVolunteerApplications();
  }

  // Get volunteer application by ID
  Future<VolunteerModel?> getVolunteerApplicationById(String applicationId) async {
    return await _volunteerDataSource.getVolunteerApplicationById(applicationId);
  }

  // Update volunteer application status
  Future<void> updateVolunteerStatus(String applicationId, String status) async {
    return await _volunteerDataSource.updateVolunteerStatus(applicationId, status);
  }

  // Update volunteer application
  Future<void> updateVolunteerApplication(VolunteerModel volunteer) async {
    return await _volunteerDataSource.updateVolunteerApplication(volunteer);
  }

  // Delete volunteer application
  Future<void> deleteVolunteerApplication(String applicationId) async {
    return await _volunteerDataSource.deleteVolunteerApplication(applicationId);
  }

  // Get volunteer statistics
  Future<Map<String, dynamic>> getVolunteerStats(String userId) async {
    return await _volunteerDataSource.getVolunteerStats(userId);
  }

  // Get volunteers by type
  Future<List<VolunteerModel>> getVolunteersByType(String volunteerType) async {
    return await _volunteerDataSource.getVolunteersByType(volunteerType);
  }

  // Get volunteers by area
  Future<List<VolunteerModel>> getVolunteersByArea(String area) async {
    return await _volunteerDataSource.getVolunteersByArea(area);
  }
}
