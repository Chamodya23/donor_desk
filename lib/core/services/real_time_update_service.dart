import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/request_model.dart';
import '../models/donation_model.dart';
import '../repositories/request_repository.dart';
import '../repositories/donation_repository.dart';
import '../exceptions/firestore_exception.dart';
import '../../shared/enums/donation_status.dart';

class RealTimeUpdateService {
  final RequestRepository _requestRepository;
  final DonationRepository _donationRepository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream controllers for real-time updates
  final Map<String, StreamController<RequestModel>> _requestStreams = {};
  final Map<String, StreamController<List<DonationModel>>> _donationStreams =
      {};
  final Map<String, StreamController<Map<String, dynamic>>> _progressStreams =
      {};
  final Map<String, StreamController<List<RequestModel>>> _userRequestStreams =
      {};
  final Map<String, StreamController<List<DonationModel>>>
  _userDonationStreams = {};
  final Map<String, StreamController<List<DonationModel>>>
  _completedDonationStreams = {};

  // Stream subscriptions for cleanup
  final Map<String, StreamSubscription> _requestSubscriptions = {};
  final Map<String, StreamSubscription> _donationSubscriptions = {};
  final Map<String, StreamSubscription> _userRequestSubscriptions = {};
  final Map<String, StreamSubscription> _userDonationSubscriptions = {};
  final Map<String, StreamSubscription> _completedDonationSubscriptions = {};

  RealTimeUpdateService({
    required RequestRepository requestRepository,
    required DonationRepository donationRepository,
  }) : _requestRepository = requestRepository,
       _donationRepository = donationRepository;

  /// Listen to real-time updates for a specific request
  Stream<RequestModel> watchRequest(String requestId) {
    if (!_requestStreams.containsKey(requestId)) {
      _requestStreams[requestId] = StreamController<RequestModel>.broadcast();

      _requestSubscriptions[requestId] = _firestore
          .collection('requests')
          .doc(requestId)
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.exists && !snapshot.metadata.hasPendingWrites) {
                try {
                  final request = RequestModel.fromMap(snapshot.data()!);
                  if (!_requestStreams[requestId]!.isClosed) {
                    _requestStreams[requestId]!.add(request);
                  }
                } catch (e) {
                  print('Error processing request update: $e');
                }
              }
            },
            onError: (error) {
              print('Error in request stream: $error');
              if (!_requestStreams[requestId]!.isClosed) {
                _requestStreams[requestId]!.addError(error);
              }
            },
          );
    }

    return _requestStreams[requestId]!.stream;
  }

  /// Listen to real-time updates for donations related to a request
  Stream<List<DonationModel>> watchRequestDonations(String requestId) {
    if (!_donationStreams.containsKey(requestId)) {
      _donationStreams[requestId] =
          StreamController<List<DonationModel>>.broadcast();

      _donationSubscriptions[requestId] = _firestore
          .collection('donations')
          .where('requestId', isEqualTo: requestId)
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.metadata.hasPendingWrites) {
                try {
                  final donations = snapshot.docs
                      .map((doc) => DonationModel.fromMap(doc.data()))
                      .toList();
                  if (!_donationStreams[requestId]!.isClosed) {
                    _donationStreams[requestId]!.add(donations);
                  }
                } catch (e) {
                  print('Error processing donation updates: $e');
                }
              }
            },
            onError: (error) {
              print('Error in donation stream: $error');
              if (!_donationStreams[requestId]!.isClosed) {
                _donationStreams[requestId]!.addError(error);
              }
            },
          );
    }

    return _donationStreams[requestId]!.stream;
  }

  /// Listen to real-time updates for request progress
  Stream<Map<String, dynamic>> watchRequestProgress(String requestId) {
    if (!_progressStreams.containsKey(requestId)) {
      _progressStreams[requestId] =
          StreamController<Map<String, dynamic>>.broadcast();

      // Combine request and donation streams to calculate progress
      watchRequest(requestId).listen((request) {
        _updateRequestProgress(requestId, request);
      });

      watchRequestDonations(requestId).listen((donations) {
        _updateRequestProgress(requestId, null, donations);
      });
    }

    return _progressStreams[requestId]!.stream;
  }

  /// Update request progress based on current request and donations
  Future<void> _updateRequestProgress(
    String requestId,
    RequestModel? request, [
    List<DonationModel>? donations,
  ]) async {
    try {
      // Get current request if not provided
      if (request == null) {
        request = await _requestRepository.getRequestById(requestId);
        if (request == null) return;
      }

      // Get current donations if not provided
      if (donations == null) {
        donations = await _donationRepository.getRequestDonations(requestId);
      }

      // Calculate progress
      final totalReceived = donations
          .where((d) => d.status == DonationStatus.completed)
          .fold(0, (sum, donation) => sum + donation.quantity);

      final fulfillmentPercentage = request.quantity > 0
          ? ((totalReceived / request.quantity) * 100).round()
          : 0;

      final isFullyFulfilled = totalReceived >= request.quantity;
      final remainingQuantity = request.quantity - totalReceived;

      final progress = {
        'requestId': requestId,
        'requestedQuantity': request.quantity,
        'receivedQuantity': totalReceived,
        'remainingQuantity': remainingQuantity > 0 ? remainingQuantity : 0,
        'fulfillmentPercentage': fulfillmentPercentage,
        'isFullyFulfilled': isFullyFulfilled,
        'totalDonations': donations.length,
        'completedDonations': donations
            .where((d) => d.status == DonationStatus.completed)
            .length,
        'pendingDonations': donations
            .where((d) => d.status == DonationStatus.pending)
            .length,
        'inTransitDonations': donations
            .where((d) => d.status == DonationStatus.inTransit)
            .length,
        'status': request.status.name,
        'lastUpdated': DateTime.now().toIso8601String(),
      };

      _progressStreams[requestId]?.add(progress);
    } catch (e) {
      // Handle error silently to avoid breaking the stream
      print('Error updating request progress: $e');
    }
  }

  /// Listen to real-time updates for all requests of a user
  Stream<List<RequestModel>> watchUserRequests(String userId) {
    if (!_userRequestStreams.containsKey(userId)) {
      _userRequestStreams[userId] =
          StreamController<List<RequestModel>>.broadcast();

      _userRequestSubscriptions[userId] = _firestore
          .collection('requests')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.metadata.hasPendingWrites) {
                try {
                  final requests = snapshot.docs
                      .map((doc) => RequestModel.fromMap(doc.data()))
                      .toList();
                  if (!_userRequestStreams[userId]!.isClosed) {
                    _userRequestStreams[userId]!.add(requests);
                  }
                } catch (e) {
                  print('Error processing user requests: $e');
                }
              }
            },
            onError: (error) {
              print('Error in user requests stream: $error');
              if (!_userRequestStreams[userId]!.isClosed) {
                _userRequestStreams[userId]!.addError(error);
              }
            },
          );
    }

    return _userRequestStreams[userId]!.stream;
  }

  /// Listen to real-time updates for all donations of a user
  Stream<List<DonationModel>> watchUserDonations(String userId) {
    if (!_userDonationStreams.containsKey(userId)) {
      _userDonationStreams[userId] =
          StreamController<List<DonationModel>>.broadcast();

      _userDonationSubscriptions[userId] = _firestore
          .collection('donations')
          .where('donorId', isEqualTo: userId)
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.metadata.hasPendingWrites) {
                try {
                  final donations = snapshot.docs
                      .map((doc) => DonationModel.fromMap(doc.data()))
                      .toList();
                  if (!_userDonationStreams[userId]!.isClosed) {
                    _userDonationStreams[userId]!.add(donations);
                  }
                } catch (e) {
                  print('Error processing user donations: $e');
                }
              }
            },
            onError: (error) {
              print('Error in user donations stream: $error');
              if (!_userDonationStreams[userId]!.isClosed) {
                _userDonationStreams[userId]!.addError(error);
              }
            },
          );
    }

    return _userDonationStreams[userId]!.stream;
  }

  /// Listen to real-time updates for completed donations of a recipient
  Stream<List<DonationModel>> watchCompletedDonationsForRecipient(
    String recipientId,
  ) {
    if (!_completedDonationStreams.containsKey(recipientId)) {
      _completedDonationStreams[recipientId] =
          StreamController<List<DonationModel>>.broadcast();

      _completedDonationSubscriptions[recipientId] = _firestore
          .collection('donations')
          .where('recipientId', isEqualTo: recipientId)
          .where('status', isEqualTo: DonationStatus.completed.name)
          .orderBy('completedAt', descending: true)
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.metadata.hasPendingWrites) {
                try {
                  final donations = snapshot.docs
                      .map((doc) => DonationModel.fromMap(doc.data()))
                      .toList();
                  if (!_completedDonationStreams[recipientId]!.isClosed) {
                    _completedDonationStreams[recipientId]!.add(donations);
                  }
                } catch (e) {
                  print('Error processing completed donations: $e');
                }
              }
            },
            onError: (error) {
              print('Error in completed donations stream: $error');
              if (!_completedDonationStreams[recipientId]!.isClosed) {
                _completedDonationStreams[recipientId]!.addError(error);
              }
            },
          );
    }

    return _completedDonationStreams[recipientId]!.stream;
  }

  /// Check if a request status needs to be updated based on completed donations
  Future<void> checkAndUpdateRequestStatus(String requestId) async {
    try {
      final request = await _requestRepository.getRequestById(requestId);
      if (request == null) return;

      final donations = await _donationRepository.getRequestDonations(
        requestId,
      );
      final totalReceived = donations
          .where((d) => d.status == DonationStatus.completed)
          .fold(0, (sum, donation) => sum + donation.quantity);

      // Determine new status
      RequestStatus newStatus;
      if (totalReceived >= request.quantity) {
        newStatus = RequestStatus.completed;
      } else if (totalReceived > 0) {
        newStatus = RequestStatus.approved; // Partially fulfilled
      } else {
        newStatus = request.status; // No change
      }

      // Update request if status changed
      if (newStatus != request.status) {
        final updatedRequest = request.copyWith(
          receivedQuantity: totalReceived,
          status: newStatus,
          updatedAt: DateTime.now(),
        );

        await _requestRepository.updateRequestProgress(
          updatedRequest.id,
          0, // donorCount - not used in this context
          updatedRequest.receivedQuantity,
        );
      }
    } catch (e) {
      throw FirestoreException(
        'Failed to check and update request status: ${e.toString()}',
        code: 'CHECK_UPDATE_REQUEST_STATUS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Dispose all streams
  void dispose() {
    // Cancel all subscriptions
    for (final subscription in _requestSubscriptions.values) {
      subscription.cancel();
    }
    for (final subscription in _donationSubscriptions.values) {
      subscription.cancel();
    }
    for (final subscription in _userRequestSubscriptions.values) {
      subscription.cancel();
    }
    for (final subscription in _userDonationSubscriptions.values) {
      subscription.cancel();
    }
    for (final subscription in _completedDonationSubscriptions.values) {
      subscription.cancel();
    }

    // Close all stream controllers
    for (final stream in _requestStreams.values) {
      if (!stream.isClosed) stream.close();
    }
    for (final stream in _donationStreams.values) {
      if (!stream.isClosed) stream.close();
    }
    for (final stream in _progressStreams.values) {
      if (!stream.isClosed) stream.close();
    }
    for (final stream in _userRequestStreams.values) {
      if (!stream.isClosed) stream.close();
    }
    for (final stream in _userDonationStreams.values) {
      if (!stream.isClosed) stream.close();
    }
    for (final stream in _completedDonationStreams.values) {
      if (!stream.isClosed) stream.close();
    }

    // Clear all maps
    _requestStreams.clear();
    _donationStreams.clear();
    _progressStreams.clear();
    _userRequestStreams.clear();
    _userDonationStreams.clear();
    _completedDonationStreams.clear();
    _requestSubscriptions.clear();
    _donationSubscriptions.clear();
    _userRequestSubscriptions.clear();
    _userDonationSubscriptions.clear();
    _completedDonationSubscriptions.clear();
  }

  /// Dispose specific streams
  void disposeRequestStream(String requestId) {
    _requestSubscriptions[requestId]?.cancel();
    _requestStreams[requestId]?.close();
    _requestStreams.remove(requestId);
    _requestSubscriptions.remove(requestId);
  }

  void disposeDonationStream(String requestId) {
    _donationSubscriptions[requestId]?.cancel();
    _donationStreams[requestId]?.close();
    _donationStreams.remove(requestId);
    _donationSubscriptions.remove(requestId);
  }

  void disposeProgressStream(String requestId) {
    _progressStreams[requestId]?.close();
    _progressStreams.remove(requestId);
  }

  void disposeUserRequestStream(String userId) {
    _userRequestSubscriptions[userId]?.cancel();
    _userRequestStreams[userId]?.close();
    _userRequestStreams.remove(userId);
    _userRequestSubscriptions.remove(userId);
  }

  void disposeUserDonationStream(String userId) {
    _userDonationSubscriptions[userId]?.cancel();
    _userDonationStreams[userId]?.close();
    _userDonationStreams.remove(userId);
    _userDonationSubscriptions.remove(userId);
  }

  void disposeCompletedDonationStream(String recipientId) {
    _completedDonationSubscriptions[recipientId]?.cancel();
    _completedDonationStreams[recipientId]?.close();
    _completedDonationStreams.remove(recipientId);
    _completedDonationSubscriptions.remove(recipientId);
  }
}
