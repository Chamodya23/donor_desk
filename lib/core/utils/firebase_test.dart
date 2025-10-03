import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseTest {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Test Firebase connection
  static Future<bool> testConnection() async {
    try {
      // Test basic connection
      await _firestore.collection('test').doc('connection').set({
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Connection test successful',
      });

      // Clean up test document
      await _firestore.collection('test').doc('connection').delete();

      print('✅ Firebase connection successful!');
      return true;
    } catch (e) {
      print('❌ Firebase connection failed: $e');
      return false;
    }
  }

  /// Test volunteer_requests collection
  static Future<bool> testVolunteerRequestsCollection() async {
    try {
      // Test if collection exists and is accessible
      await _firestore.collection('volunteer_requests').limit(1).get();

      print('✅ volunteer_requests collection accessible!');
      return true;
    } catch (e) {
      print('❌ volunteer_requests collection test failed: $e');
      return false;
    }
  }

  /// Test volunteer_applications collection
  static Future<bool> testVolunteerApplicationsCollection() async {
    try {
      // Test if collection exists and is accessible
      await _firestore.collection('volunteer_applications').limit(1).get();

      print('✅ volunteer_applications collection accessible!');
      return true;
    } catch (e) {
      print('❌ volunteer_applications collection test failed: $e');
      return false;
    }
  }

  /// Run all Firebase tests
  static Future<Map<String, bool>> runAllTests() async {
    print('🧪 Running Firebase tests...');

    final results = <String, bool>{};

    results['connection'] = await testConnection();
    results['volunteer_requests'] = await testVolunteerRequestsCollection();
    results['volunteer_applications'] =
        await testVolunteerApplicationsCollection();

    print('\n📊 Test Results:');
    results.forEach((test, passed) {
      print('${passed ? '✅' : '❌'} $test: ${passed ? 'PASSED' : 'FAILED'}');
    });

    final allPassed = results.values.every((passed) => passed);
    print(
      '\n${allPassed ? '🎉 All tests passed!' : '⚠️ Some tests failed. Check the errors above.'}',
    );

    return results;
  }
}
