import 'real_time_integration_service.dart';
import 'real_time_update_service.dart';
import 'real_time_notification_service.dart';
import 'notification_service.dart';
import '../repositories/request_repository.dart';
import '../repositories/donation_repository.dart';

class AppInitializationService {
  static RealTimeIntegrationService? _realTimeIntegrationService;
  static bool _isInitialized = false;

  /// Initialize all real-time services
  static void initializeRealTimeServices() {
    if (_isInitialized) return;

    try {
      // Create repositories
      final requestRepository = RequestRepository();
      final donationRepository = DonationRepository();
      final notificationService = NotificationService();

      // Create real-time services
      final realTimeUpdateService = RealTimeUpdateService(
        requestRepository: requestRepository,
        donationRepository: donationRepository,
      );

      final realTimeNotificationService = RealTimeNotificationService(
        notificationService: notificationService,
      );

      // Create integration service
      _realTimeIntegrationService = RealTimeIntegrationService(
        realTimeUpdateService: realTimeUpdateService,
        realTimeNotificationService: realTimeNotificationService,
      );

      // Start all monitoring
      _realTimeIntegrationService!.startAllMonitoring();

      _isInitialized = true;
      print('Real-time services initialized successfully');
    } catch (e) {
      print('Error initializing real-time services: $e');
    }
  }

  /// Stop all real-time services
  static void stopRealTimeServices() {
    if (_realTimeIntegrationService != null) {
      _realTimeIntegrationService!.dispose();
      _realTimeIntegrationService = null;
    }
    _isInitialized = false;
    print('Real-time services stopped');
  }

  /// Check if services are initialized
  static bool get isInitialized => _isInitialized;

  /// Get the real-time integration service
  static RealTimeIntegrationService? get realTimeIntegrationService =>
      _realTimeIntegrationService;
}
