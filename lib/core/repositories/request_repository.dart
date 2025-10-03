import '../../core/models/request_model.dart';
import '../../features/requests/data/datasources/request_datasource.dart';

class RequestRepository {
  final RequestDataSource _requestDataSource = RequestDataSource();

  // Create a new request
  Future<RequestModel> createRequest(RequestModel request) async {
    return await _requestDataSource.createRequest(request);
  }

  // Get requests for a specific recipient
  Future<List<RequestModel>> getRecipientRequests(String userId) async {
    return await _requestDataSource.getRecipientRequests(userId);
  }

  // Get all approved requests (for donors to browse)
  Future<List<RequestModel>> getAllRequests() async {
    return await _requestDataSource.getAllRequests();
  }

  // Get a specific request by ID
  Future<RequestModel?> getRequestById(String requestId) async {
    return await _requestDataSource.getRequestById(requestId);
  }

  // Update request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _requestDataSource.updateRequestStatus(requestId, status);
  }

  // Update request donor count and received quantity
  Future<void> updateRequestProgress(String requestId, int donorCount, int receivedQuantity) async {
    await _requestDataSource.updateRequestProgress(requestId, donorCount, receivedQuantity);
  }

  // Delete a request
  Future<void> deleteRequest(String requestId) async {
    await _requestDataSource.deleteRequest(requestId);
  }

  // Get request statistics for a user
  Future<Map<String, dynamic>> getRequestStats(String userId) async {
    return await _requestDataSource.getRequestStats(userId);
  }

  // Get requests by category
  Future<List<RequestModel>> getRequestsByCategory(String category) async {
    return await _requestDataSource.getRequestsByCategory(category);
  }

  // Get requests by urgency
  Future<List<RequestModel>> getRequestsByUrgency(String urgency) async {
    return await _requestDataSource.getRequestsByUrgency(urgency);
  }

  // Get user details for a request
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    return await _requestDataSource.getUserDetails(userId);
  }
}
