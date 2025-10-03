import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'core/repositories/auth_repository.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';
import 'features/authentication/presentation/bloc/auth_event.dart';
import 'features/authentication/presentation/screens/language_selection_wrapper.dart';
import 'features/donations/presentation/bloc/donation_bloc.dart';
import 'features/donations/presentation/bloc/simplified_donation_bloc.dart';
import 'core/services/simplified_donation_workflow_service.dart';
import 'features/volunteer/presentation/bloc/volunteer_bloc.dart';
import 'features/volunteer/presentation/bloc/volunteer_request_bloc.dart';
import 'core/repositories/request_repository.dart';
import 'core/repositories/donation_repository.dart';
import 'core/repositories/volunteer_request_repository.dart';
import 'core/repositories/volunteer_application_repository.dart';
import 'core/repositories/smart_matching_repository.dart';
import 'core/repositories/location_repository.dart';
import 'core/services/volunteer_request_service.dart';
import 'features/smart_matching/presentation/bloc/smart_matching_bloc.dart';
import 'features/requests/presentation/bloc/request_bloc.dart';
import 'features/advertisements/data/datasources/advertisement_datasource.dart';
import 'features/advertisements/presentation/bloc/advertisement_bloc.dart';
import 'features/donations/presentation/bloc/donation_completion_bloc.dart';
import 'core/services/donation_completion_service.dart';
import 'core/services/request_status_service.dart';
import 'core/services/real_time_update_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/real_time_notification_service.dart';
import 'features/notifications/presentation/bloc/notification_bloc.dart';
import 'features/location_matching/presentation/bloc/location_matching_bloc.dart';
import 'core/services/app_initialization_service.dart';
import 'core/providers/language_provider.dart';
import 'core/providers/theme_provider.dart';
import 'config/app_themes.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize real-time services
  AppInitializationService.initializeRealTimeServices();

  // Optional: Test Firebase connection (remove in production)
  // Uncomment the line below to test Firebase connection on app startup
  // import 'core/utils/firebase_test.dart';
  // await FirebaseTest.runAllTests();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (context) =>
                  AuthBloc(authRepository: AuthRepository())
                    ..add(const AuthCheckRequested()),
            ),
            BlocProvider<DonationBloc>(
              create: (context) => DonationBloc(
                donationRepository: DonationRepository(),
                notificationService: NotificationService(),
              ),
            ),
            BlocProvider<SimplifiedDonationBloc>(
              create: (context) => SimplifiedDonationBloc(
                workflowService: SimplifiedDonationWorkflowService(
                  donationRepository: DonationRepository(),
                  requestRepository: RequestRepository(),
                  notificationService: NotificationService(),
                ),
                donationRepository: DonationRepository(),
              ),
            ),
            BlocProvider<VolunteerBloc>(create: (context) => VolunteerBloc()),
            BlocProvider<VolunteerRequestBloc>(
              create: (context) => VolunteerRequestBloc(
                volunteerRequestService: VolunteerRequestService(
                  volunteerRequestRepository: VolunteerRequestRepository(),
                  volunteerApplicationRepository:
                      VolunteerApplicationRepository(),
                ),
              ),
            ),
            BlocProvider<RequestBloc>(
              create: (context) =>
                  RequestBloc(requestRepository: RequestRepository()),
            ),
            BlocProvider<AdvertisementBloc>(
              create: (context) => AdvertisementBloc(
                advertisementRepository: AdvertisementDataSource(),
              ),
            ),
            BlocProvider<SmartMatchingBloc>(
              create: (context) => SmartMatchingBloc(
                smartMatchingRepository: SmartMatchingRepository(),
                requestRepository: RequestRepository(),
                donationRepository: DonationRepository(),
                locationRepository: LocationRepository(),
              ),
            ),
            BlocProvider<DonationCompletionBloc>(
              create: (context) => DonationCompletionBloc(
                completionService: DonationCompletionService(
                  donationRepository: DonationRepository(),
                  requestRepository: RequestRepository(),
                ),
                requestStatusService: RequestStatusService(
                  requestRepository: RequestRepository(),
                  donationRepository: DonationRepository(),
                ),
                realTimeService: RealTimeUpdateService(
                  requestRepository: RequestRepository(),
                  donationRepository: DonationRepository(),
                ),
              ),
            ),
            BlocProvider<NotificationBloc>(
              create: (context) => NotificationBloc(
                notificationService: NotificationService(),
                realTimeNotificationService: RealTimeNotificationService(
                  notificationService: NotificationService(),
                ),
              ),
            ),
            BlocProvider<LocationMatchingBloc>(
              create: (context) => LocationMatchingBloc(
                locationRepository: LocationRepository(),
                requestRepository: RequestRepository(),
                donationRepository: DonationRepository(),
              ),
            ),
          ],
          child: Consumer2<LanguageProvider, ThemeProvider>(
            builder: (context, languageProvider, themeProvider, child) {
              return MaterialApp(
                title: 'DonorDesk',
                debugShowCheckedModeBanner: false,
                theme: AppThemes.lightTheme,
                darkTheme: AppThemes.darkTheme,
                themeMode: themeProvider.themeMode,
                // Localization support
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: languageProvider.currentLocale,
                home: const LanguageSelectionWrapper(),
              );
            },
          ),
        ),
      ],
    );
  }
}
