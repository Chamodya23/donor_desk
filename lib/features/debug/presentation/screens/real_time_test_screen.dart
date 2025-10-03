import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';
import '../../../../l10n/app_localizations.dart';

class RealTimeTestScreen extends StatefulWidget {
  const RealTimeTestScreen({super.key});

  @override
  State<RealTimeTestScreen> createState() => _RealTimeTestScreenState();
}

class _RealTimeTestScreenState extends State<RealTimeTestScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<RequestModel> _requests = [];
  List<DonationModel> _donations = [];
  bool _isListening = false;
  String _status = 'Ready to test';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load requests
      final requestsSnapshot = await _firestore
          .collection('requests')
          .limit(5)
          .get();

      setState(() {
        _requests = requestsSnapshot.docs
            .map((doc) => RequestModel.fromMap(doc.data()))
            .toList();
      });

      // Load donations
      if (_requests.isNotEmpty) {
        final donationsSnapshot = await _firestore
            .collection('donations')
            .where('requestId', isEqualTo: _requests.first.id)
            .get();

        setState(() {
          _donations = donationsSnapshot.docs
              .map((doc) => DonationModel.fromMap(doc.data()))
              .toList();
        });
      }
    } catch (e) {
      setState(() {
        _status = 'Error loading data: $e';
      });
    }
  }

  void _startRealTimeTest() {
    setState(() {
      _isListening = true;
      _status = 'Listening for real-time updates...';
    });

    // Set up real-time listeners
    _firestore.collection('requests').snapshots().listen((snapshot) {
      setState(() {
        _requests = snapshot.docs
            .map((doc) => RequestModel.fromMap(doc.data()))
            .toList();
        _status = 'Request updated: ${DateTime.now().toString()}';
      });
    });

    _firestore.collection('donations').snapshots().listen((snapshot) {
      setState(() {
        _donations = snapshot.docs
            .map((doc) => DonationModel.fromMap(doc.data()))
            .toList();
        _status = 'Donation updated: ${DateTime.now().toString()}';
      });
    });
  }

  void _stopRealTimeTest() {
    setState(() {
      _isListening = false;
      _status = 'Real-time updates stopped';
    });
  }

  Future<void> _testDonationCompletion(String donationId) async {
    try {
      await _firestore.collection('donations').doc(donationId).update({
        'status': DonationStatus.completed.name,
        'completedAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        _status = 'Donation $donationId marked as completed';
      });
    } catch (e) {
      setState(() {
        _status = 'Error completing donation: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.realTimeTest),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: $_status',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: _isListening ? null : _startRealTimeTest,
                          child: const Text('Start Real-Time Test'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isListening ? _stopRealTimeTest : null,
                          child: const Text('Stop Test'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Requests
            Text(
              'Requests (${_requests.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _requests.length,
                itemBuilder: (context, index) {
                  final request = _requests[index];
                  return Card(
                    child: ListTile(
                      title: Text(request.title),
                      subtitle: Text(
                        '${request.receivedQuantity}/${request.quantity} - ${request.status.name}',
                      ),
                      trailing: Text('ID: ${request.id.substring(0, 8)}...'),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Donations
            Text(
              'Donations (${_donations.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _donations.length,
                itemBuilder: (context, index) {
                  final donation = _donations[index];
                  return Card(
                    child: ListTile(
                      title: Text(donation.itemName),
                      subtitle: Text(
                        '${donation.quantity} - ${donation.status.name}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('ID: ${donation.id.substring(0, 8)}...'),
                          const SizedBox(width: 8),
                          if (donation.status != DonationStatus.completed)
                            ElevatedButton(
                              onPressed: () =>
                                  _testDonationCompletion(donation.id),
                              child: const Text('Complete'),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
