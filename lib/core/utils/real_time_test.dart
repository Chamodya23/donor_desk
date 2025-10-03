import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/request_model.dart';
import '../models/donation_model.dart';
import '../../shared/enums/donation_status.dart';

class RealTimeTest {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Test real-time updates by creating a test donation completion
  static Future<void> testRealTimeUpdates() async {
    try {
      print('🧪 Testing Real-Time Updates...');

      // 1. Get a sample request
      final requestsSnapshot = await _firestore
          .collection('requests')
          .limit(1)
          .get();

      if (requestsSnapshot.docs.isEmpty) {
        print('❌ No requests found for testing');
        return;
      }

      final request = RequestModel.fromMap(requestsSnapshot.docs.first.data());
      print('📋 Testing with request: ${request.title}');

      // 2. Get donations for this request
      final donationsSnapshot = await _firestore
          .collection('donations')
          .where('requestId', isEqualTo: request.id)
          .limit(1)
          .get();

      if (donationsSnapshot.docs.isEmpty) {
        print('❌ No donations found for this request');
        return;
      }

      final donation = DonationModel.fromMap(
        donationsSnapshot.docs.first.data(),
      );
      print('🎁 Testing with donation: ${donation.itemName}');

      // 3. Set up real-time listener for the request
      print('👂 Setting up real-time listener...');
      _firestore
          .collection('requests')
          .doc(request.id)
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.exists && !snapshot.metadata.hasPendingWrites) {
                final updatedRequest = RequestModel.fromMap(snapshot.data()!);
                print(
                  '🔄 Request updated: ${updatedRequest.status.name} - ${updatedRequest.receivedQuantity}/${updatedRequest.quantity}',
                );
              }
            },
            onError: (error) {
              print('❌ Error in request listener: $error');
            },
          );

      // 4. Set up real-time listener for donations
      _firestore
          .collection('donations')
          .where('requestId', isEqualTo: request.id)
          .snapshots()
          .listen((snapshot) {
            print('🔄 Donations updated: ${snapshot.docs.length} donations');
            for (var doc in snapshot.docs) {
              final donation = DonationModel.fromMap(doc.data());
              print('  - ${donation.itemName}: ${donation.status.name}');
            }
          });

      print('✅ Real-time listeners set up successfully!');
      print('💡 Now complete a donation in the app to see real-time updates');
    } catch (e) {
      print('❌ Error testing real-time updates: $e');
    }
  }

  /// Test donation completion
  static Future<void> testDonationCompletion(String donationId) async {
    try {
      print('🎯 Testing donation completion for: $donationId');

      // Update donation status to completed
      await _firestore.collection('donations').doc(donationId).update({
        'status': DonationStatus.completed.name,
        'completedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Donation marked as completed');
    } catch (e) {
      print('❌ Error completing donation: $e');
    }
  }
}
