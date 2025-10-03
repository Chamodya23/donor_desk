import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'DonorDesk'**
  String get appTitle;

  /// Welcome message on login screen
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// Subtitle on login screen
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your journey'**
  String get signInToContinue;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn;

  /// Text before register link
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// Register link text
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Title on role selection screen
  ///
  /// In en, this message translates to:
  /// **'Choose Your Role'**
  String get chooseYourRole;

  /// Subtitle on role selection screen
  ///
  /// In en, this message translates to:
  /// **'Select how you want to make a difference'**
  String get selectHowYouWantToMakeDifference;

  /// Donor role label
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get donor;

  /// Donor role description
  ///
  /// In en, this message translates to:
  /// **'I want to donate items or money to help others'**
  String get donorDescription;

  /// Donor features list
  ///
  /// In en, this message translates to:
  /// **'Donate books, uniforms & ICT tools'**
  String get donorFeatures;

  /// Track impact feature
  ///
  /// In en, this message translates to:
  /// **'Track your impact'**
  String get trackYourImpact;

  /// Direct connection feature
  ///
  /// In en, this message translates to:
  /// **'Direct connection with recipients'**
  String get directConnectionWithRecipients;

  /// Recipient field label
  ///
  /// In en, this message translates to:
  /// **'Recipient'**
  String get recipient;

  /// Recipient role description
  ///
  /// In en, this message translates to:
  /// **'I need help and want to request donations'**
  String get recipientDescription;

  /// Create requests feature
  ///
  /// In en, this message translates to:
  /// **'Create verified requests'**
  String get createVerifiedRequests;

  /// Connect with donors feature
  ///
  /// In en, this message translates to:
  /// **'Connect with generous donors'**
  String get connectWithGenerousDonors;

  /// Track progress feature
  ///
  /// In en, this message translates to:
  /// **'Track donation progress'**
  String get trackDonationProgress;

  /// Continue button text with role
  ///
  /// In en, this message translates to:
  /// **'Continue as {role}'**
  String continueAs(String role);

  /// Information about changing role
  ///
  /// In en, this message translates to:
  /// **'You can change your role anytime from your profile settings'**
  String get changeRoleInfo;

  /// App tagline on splash screen
  ///
  /// In en, this message translates to:
  /// **'Empowering Education,\nOne Donation at a Time'**
  String get empoweringEducation;

  /// Mission message on splash screen
  ///
  /// In en, this message translates to:
  /// **'Together, we bridge the\neducation gap in Sri Lanka.'**
  String get togetherWeBridge;

  /// Profile screen title
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// Institution profile title
  ///
  /// In en, this message translates to:
  /// **'Institution Profile'**
  String get institutionProfile;

  /// Member since date
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String memberSince(String date);

  /// Contact information section title
  ///
  /// In en, this message translates to:
  /// **'10. Contact Information'**
  String get contactInformation;

  /// Phone field label
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// Label for location field
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Student count field label
  ///
  /// In en, this message translates to:
  /// **'Student Count'**
  String get studentCount;

  /// Not provided text
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// Your impact section title
  ///
  /// In en, this message translates to:
  /// **'Your Impact'**
  String get yourImpact;

  /// Donations label
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get donations;

  /// Schools label
  ///
  /// In en, this message translates to:
  /// **'Schools'**
  String get schools;

  /// Volunteer hours label
  ///
  /// In en, this message translates to:
  /// **'Volunteer Hours'**
  String get volunteerHours;

  /// Request statistics title
  ///
  /// In en, this message translates to:
  /// **'Request Statistics'**
  String get requestStatistics;

  /// Total requests label
  ///
  /// In en, this message translates to:
  /// **'Total Requests'**
  String get totalRequests;

  /// Fulfilled label
  ///
  /// In en, this message translates to:
  /// **'Fulfilled'**
  String get fulfilled;

  /// Account settings section title
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// Edit profile button text
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// Update personal information description
  ///
  /// In en, this message translates to:
  /// **'Update your personal information'**
  String get updatePersonalInformation;

  /// My donations title
  ///
  /// In en, this message translates to:
  /// **'My Donations'**
  String get myDonations;

  /// View donation history description
  ///
  /// In en, this message translates to:
  /// **'View your donation history and track your impact'**
  String get viewDonationHistory;

  /// Filter by status label
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// Volunteer applications label
  ///
  /// In en, this message translates to:
  /// **'Volunteer Applications'**
  String get volunteerApplications;

  /// Manage volunteer activities description
  ///
  /// In en, this message translates to:
  /// **'Manage your volunteer activities and applications'**
  String get manageVolunteerActivities;

  /// Notifications label
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Configure notification preferences description
  ///
  /// In en, this message translates to:
  /// **'Configure your notification preferences'**
  String get configureNotificationPreferences;

  /// Privacy and security section title
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacyAndSecurity;

  /// Manage privacy settings description
  ///
  /// In en, this message translates to:
  /// **'Manage your privacy and security settings'**
  String get managePrivacySettings;

  /// Edit institution profile option
  ///
  /// In en, this message translates to:
  /// **'Edit Institution Profile'**
  String get editInstitutionProfile;

  /// Edit institution profile description
  ///
  /// In en, this message translates to:
  /// **'Update your institution information'**
  String get updateInstitutionInformation;

  /// Verification documents option
  ///
  /// In en, this message translates to:
  /// **'Verification Documents'**
  String get verificationDocuments;

  /// Verification documents description
  ///
  /// In en, this message translates to:
  /// **'Manage verification documents'**
  String get manageVerificationDocuments;

  /// Institution details title
  ///
  /// In en, this message translates to:
  /// **'Institution Details'**
  String get institutionDetails;

  /// Government school label
  ///
  /// In en, this message translates to:
  /// **'Government School'**
  String get governmentSchool;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOut;

  /// Logout button text
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Title for theme selection dialog
  ///
  /// In en, this message translates to:
  /// **'Select Theme'**
  String get selectTheme;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System Theme'**
  String get systemTheme;

  /// Description for light theme option
  ///
  /// In en, this message translates to:
  /// **'Always use light theme'**
  String get lightModeDescription;

  /// Description for dark theme option
  ///
  /// In en, this message translates to:
  /// **'Always use dark theme'**
  String get darkModeDescription;

  /// Description for system theme option
  ///
  /// In en, this message translates to:
  /// **'Follow system setting'**
  String get systemThemeDescription;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Appearance section title
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// Theme setting
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Quick actions section title
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// Toggle theme action
  ///
  /// In en, this message translates to:
  /// **'Toggle Theme'**
  String get toggleTheme;

  /// Toggle theme description
  ///
  /// In en, this message translates to:
  /// **'Switch between light and dark mode'**
  String get toggleThemeDescription;

  /// Toggle language action
  ///
  /// In en, this message translates to:
  /// **'Toggle Language'**
  String get toggleLanguage;

  /// Toggle language description
  ///
  /// In en, this message translates to:
  /// **'Switch between English and Sinhala'**
  String get toggleLanguageDescription;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'App Version'**
  String get appVersion;

  /// About app action
  ///
  /// In en, this message translates to:
  /// **'About App'**
  String get aboutApp;

  /// About app description
  ///
  /// In en, this message translates to:
  /// **'Learn more about DonorDesk'**
  String get aboutAppDescription;

  /// Greeting for donor
  ///
  /// In en, this message translates to:
  /// **'Hello, Donor'**
  String get helloDonor;

  /// Greeting for donor with name
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloDonorWithName(String name);

  /// Donor home subtitle
  ///
  /// In en, this message translates to:
  /// **'Make a difference today'**
  String get makeADifferenceToday;

  /// Motivational message for donors
  ///
  /// In en, this message translates to:
  /// **'Make a difference today'**
  String get makeDifferenceToday;

  /// Search bar placeholder text
  ///
  /// In en, this message translates to:
  /// **'Search for needs...'**
  String get searchForNeeds;

  /// Donate now button text
  ///
  /// In en, this message translates to:
  /// **'Donate Now'**
  String get donateNow;

  /// Create advertisement button text
  ///
  /// In en, this message translates to:
  /// **'Create Ad'**
  String get createAd;

  /// Track donations button text
  ///
  /// In en, this message translates to:
  /// **'Track Donations'**
  String get trackDonations;

  /// Volunteer button text
  ///
  /// In en, this message translates to:
  /// **'Volunteer'**
  String get volunteer;

  /// Featured needs section title
  ///
  /// In en, this message translates to:
  /// **'Featured Needs'**
  String get featuredNeeds;

  /// Browse requests screen title
  ///
  /// In en, this message translates to:
  /// **'Browse Requests'**
  String get browseRequests;

  /// Number of requests found
  ///
  /// In en, this message translates to:
  /// **'{count} requests found'**
  String requestsFound(int count);

  /// No requests found message
  ///
  /// In en, this message translates to:
  /// **'No requests found'**
  String get noRequestsFound;

  /// No requests available message
  ///
  /// In en, this message translates to:
  /// **'No requests available'**
  String get noRequestsAvailable;

  /// All filter option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// High urgency filter option
  ///
  /// In en, this message translates to:
  /// **'High Urgency'**
  String get highUrgency;

  /// Profile update success message
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdatedSuccessfully;

  /// Change photo button text
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// Personal information section title
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// Full name field label
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// Full name field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourFullName;

  /// Full name validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get pleaseEnterYourFullName;

  /// Volunteer email field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get enterYourEmail;

  /// Email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterYourEmail;

  /// Email format validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// Phone number field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// Phone number field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterYourPhoneNumber;

  /// Phone number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get pleaseEnterYourPhoneNumber;

  /// User type label
  ///
  /// In en, this message translates to:
  /// **'User Type'**
  String get userType;

  /// Save changes button text
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// Error loading donations message
  ///
  /// In en, this message translates to:
  /// **'Error loading donations'**
  String get errorLoadingDonations;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No donations found message
  ///
  /// In en, this message translates to:
  /// **'No donations found'**
  String get noDonationsFound;

  /// To label
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// Type label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Label for quantity field
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// Amount label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// Items label
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get items;

  /// Delivery label
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// Donated on label
  ///
  /// In en, this message translates to:
  /// **'Donated on'**
  String get donatedOn;

  /// Notes field label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Label for pending count
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// Confirmed status
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// In Transit status
  ///
  /// In en, this message translates to:
  /// **'In Transit'**
  String get inTransit;

  /// Delivered status
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// Completed status
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// Cancelled status
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// Greeting for recipient with name
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloRecipient(String name);

  /// Recipient home subtitle
  ///
  /// In en, this message translates to:
  /// **'Create requests for resources'**
  String get createRequestsForResources;

  /// Coming soon message
  ///
  /// In en, this message translates to:
  /// **'Coming soon!'**
  String get comingSoon;

  /// Edit profile coming soon message
  ///
  /// In en, this message translates to:
  /// **'Edit profile coming soon!'**
  String get editProfileComingSoon;

  /// Notification settings coming soon message
  ///
  /// In en, this message translates to:
  /// **'Notification settings coming soon!'**
  String get notificationSettingsComingSoon;

  /// Verification documents coming soon message
  ///
  /// In en, this message translates to:
  /// **'Verification documents coming soon!'**
  String get verificationDocumentsComingSoon;

  /// Privacy settings coming soon message
  ///
  /// In en, this message translates to:
  /// **'Privacy settings coming soon!'**
  String get privacySettingsComingSoon;

  /// Message when user is not logged in
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your profile'**
  String get pleaseLogInToViewProfile;

  /// Welcome message on language selection screen
  ///
  /// In en, this message translates to:
  /// **'Welcome to DonorDesk'**
  String get welcomeToDonorDesk;

  /// Language selection subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get chooseYourPreferredLanguage;

  /// English language option
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Sinhala language option
  ///
  /// In en, this message translates to:
  /// **'සිංහල'**
  String get sinhala;

  /// Continue button text
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// Language change info text
  ///
  /// In en, this message translates to:
  /// **'You can change the language later in settings'**
  String get youCanChangeLanguageLater;

  /// Language settings option
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Change language option
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguage;

  /// Language selection title
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// Create advertisement button text
  ///
  /// In en, this message translates to:
  /// **'Create Advertisement'**
  String get createAdvertisement;

  /// Advertisement title field label
  ///
  /// In en, this message translates to:
  /// **'Advertisement Title'**
  String get advertisementTitle;

  /// Advertisement description field label
  ///
  /// In en, this message translates to:
  /// **'Advertisement Description'**
  String get advertisementDescription;

  /// Advertisement type field label
  ///
  /// In en, this message translates to:
  /// **'Advertisement Type'**
  String get advertisementType;

  /// Expiry date field label
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// Select expiry date placeholder
  ///
  /// In en, this message translates to:
  /// **'Select expiry date'**
  String get selectExpiryDate;

  /// Add advertisement image text
  ///
  /// In en, this message translates to:
  /// **'Add Advertisement Image'**
  String get addAdvertisementImage;

  /// Tap to select image text
  ///
  /// In en, this message translates to:
  /// **'Tap to select image'**
  String get tapToSelectImage;

  /// Advertisement created success message
  ///
  /// In en, this message translates to:
  /// **'Advertisement created successfully!'**
  String get advertisementCreatedSuccessfully;

  /// No advertisements available message
  ///
  /// In en, this message translates to:
  /// **'No advertisements available'**
  String get noAdvertisementsAvailable;

  /// Error loading advertisements message
  ///
  /// In en, this message translates to:
  /// **'Error loading advertisements'**
  String get errorLoadingAdvertisements;

  /// New request button text
  ///
  /// In en, this message translates to:
  /// **'New Request'**
  String get newRequest;

  /// My requests button text
  ///
  /// In en, this message translates to:
  /// **'My Requests'**
  String get myRequests;

  /// Volunteer services section title
  ///
  /// In en, this message translates to:
  /// **'Volunteer Services'**
  String get volunteerServices;

  /// Volunteer services description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers for teaching, mentoring, and workshops'**
  String get requestVolunteersForTeaching;

  /// Create request button text
  ///
  /// In en, this message translates to:
  /// **'Create Request'**
  String get createRequest;

  /// Request volunteers title
  ///
  /// In en, this message translates to:
  /// **'Request Volunteers'**
  String get requestVolunteers;

  /// Manage requests button text
  ///
  /// In en, this message translates to:
  /// **'Manage Requests'**
  String get manageRequests;

  /// View all button text
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// Volunteer request description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers to help with teaching, mentoring, and workshops.'**
  String get requestVolunteersToHelp;

  /// How it works section title
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howItWorks;

  /// Step 1 description
  ///
  /// In en, this message translates to:
  /// **'Create request'**
  String get createRequestStep;

  /// Step 2 description
  ///
  /// In en, this message translates to:
  /// **'Review applications'**
  String get reviewApplications;

  /// Step 3 description
  ///
  /// In en, this message translates to:
  /// **'Select volunteers'**
  String get selectVolunteers;

  /// Create volunteer request button text
  ///
  /// In en, this message translates to:
  /// **'Create Volunteer Request'**
  String get createVolunteerRequest;

  /// No description provided for @requestVolunteersForTeachingMentoring.
  ///
  /// In en, this message translates to:
  /// **'Request volunteers for teaching, mentoring, or workshops'**
  String get requestVolunteersForTeachingMentoring;

  /// My volunteer requests screen title
  ///
  /// In en, this message translates to:
  /// **'My Volunteer Requests'**
  String get myVolunteerRequests;

  /// My volunteer requests description
  ///
  /// In en, this message translates to:
  /// **'View and manage your volunteer requests'**
  String get viewAndManageRequests;

  /// Types of volunteers section title
  ///
  /// In en, this message translates to:
  /// **'Types of Volunteers You Can Request'**
  String get typesOfVolunteers;

  /// Teaching volunteers title
  ///
  /// In en, this message translates to:
  /// **'Teaching Volunteers'**
  String get teachingVolunteers;

  /// Teaching volunteers description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers to help with teaching subjects like Mathematics, Science, English, etc.'**
  String get requestVolunteersForTeachingSubjects;

  /// Mentoring volunteers title
  ///
  /// In en, this message translates to:
  /// **'Mentoring Volunteers'**
  String get mentoringVolunteers;

  /// Mentoring volunteers description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers to provide one-on-one or group mentoring sessions for students.'**
  String get requestVolunteersForMentoring;

  /// Workshop volunteers title
  ///
  /// In en, this message translates to:
  /// **'Workshop Volunteers'**
  String get workshopVolunteers;

  /// Workshop volunteers description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers to conduct workshops on specific topics or skills.'**
  String get requestVolunteersForWorkshops;

  /// Benefits section title
  ///
  /// In en, this message translates to:
  /// **'Benefits of Requesting Volunteers'**
  String get benefitsOfRequestingVolunteers;

  /// Expert knowledge benefit title
  ///
  /// In en, this message translates to:
  /// **'Expert Knowledge'**
  String get expertKnowledge;

  /// Expert knowledge benefit description
  ///
  /// In en, this message translates to:
  /// **'Access to skilled volunteers with relevant expertise'**
  String get accessToSkilledVolunteers;

  /// Flexible scheduling benefit title
  ///
  /// In en, this message translates to:
  /// **'Flexible Scheduling'**
  String get flexibleScheduling;

  /// Flexible scheduling benefit description
  ///
  /// In en, this message translates to:
  /// **'Work with volunteers to find suitable time slots'**
  String get workWithVolunteersForScheduling;

  /// Cost effective benefit title
  ///
  /// In en, this message translates to:
  /// **'Cost Effective'**
  String get costEffective;

  /// Cost effective benefit description
  ///
  /// In en, this message translates to:
  /// **'Get quality support without additional costs'**
  String get getQualitySupportWithoutCosts;

  /// Community building benefit title
  ///
  /// In en, this message translates to:
  /// **'Community Building'**
  String get communityBuilding;

  /// Community building benefit description
  ///
  /// In en, this message translates to:
  /// **'Connect with like-minded individuals in your community'**
  String get connectWithLikeMindedIndividuals;

  /// Volunteer request title field label
  ///
  /// In en, this message translates to:
  /// **'Volunteer Request Title'**
  String get volunteerRequestTitle;

  /// Volunteer request title field hint
  ///
  /// In en, this message translates to:
  /// **'Enter a descriptive title for your request'**
  String get enterRequestTitle;

  /// Volunteer request description field label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get volunteerRequestDescription;

  /// Volunteer request description field hint
  ///
  /// In en, this message translates to:
  /// **'Describe what kind of volunteer help you need'**
  String get describeYourRequest;

  /// Volunteer request type field label
  ///
  /// In en, this message translates to:
  /// **'Type of Volunteer Needed'**
  String get volunteerRequestType;

  /// Volunteer request type field hint
  ///
  /// In en, this message translates to:
  /// **'Select the type of volunteer you need'**
  String get selectVolunteerType;

  /// Teaching volunteer type
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get teaching;

  /// Mentoring volunteer type
  ///
  /// In en, this message translates to:
  /// **'Mentoring'**
  String get mentoring;

  /// Workshop volunteer type
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get workshop;

  /// Urgency level field label
  ///
  /// In en, this message translates to:
  /// **'Urgency Level'**
  String get urgencyLevel;

  /// Urgency level field hint
  ///
  /// In en, this message translates to:
  /// **'How urgent is this request?'**
  String get selectUrgencyLevel;

  /// Low urgency level
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// Medium urgency level
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// High urgency level
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// Location field hint
  ///
  /// In en, this message translates to:
  /// **'Enter the location where volunteers will work'**
  String get enterLocation;

  /// District field label
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// District field hint
  ///
  /// In en, this message translates to:
  /// **'Select your district'**
  String get selectDistrict;

  /// Preferred dates field label
  ///
  /// In en, this message translates to:
  /// **'Preferred Dates'**
  String get preferredDates;

  /// Preferred dates field hint
  ///
  /// In en, this message translates to:
  /// **'Select when you need volunteers'**
  String get selectPreferredDates;

  /// Start date field label
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// End date field label
  ///
  /// In en, this message translates to:
  /// **'End Date'**
  String get endDate;

  /// Duration field label
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// Duration field hint
  ///
  /// In en, this message translates to:
  /// **'How many hours will volunteers work?'**
  String get enterDuration;

  /// Max volunteers field label
  ///
  /// In en, this message translates to:
  /// **'Max Volunteers'**
  String get maxVolunteers;

  /// Maximum volunteers field hint
  ///
  /// In en, this message translates to:
  /// **'How many volunteers do you need?'**
  String get enterMaxVolunteers;

  /// Required skills field label
  ///
  /// In en, this message translates to:
  /// **'Required Skills'**
  String get requiredSkills;

  /// Required skills field hint
  ///
  /// In en, this message translates to:
  /// **'What skills should volunteers have? (comma separated)'**
  String get enterRequiredSkills;

  /// Submit request button text
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// Request submitted success message
  ///
  /// In en, this message translates to:
  /// **'Volunteer request submitted successfully!'**
  String get requestSubmittedSuccessfully;

  /// Request submission error message
  ///
  /// In en, this message translates to:
  /// **'Error submitting request. Please try again.'**
  String get errorSubmittingRequest;

  /// Volunteer requests screen title
  ///
  /// In en, this message translates to:
  /// **'Volunteer Requests'**
  String get volunteerRequests;

  /// No volunteer requests message
  ///
  /// In en, this message translates to:
  /// **'No volunteer requests found'**
  String get noVolunteerRequests;

  /// Error loading requests message
  ///
  /// In en, this message translates to:
  /// **'Error loading volunteer requests'**
  String get errorLoadingRequests;

  /// Request details screen title
  ///
  /// In en, this message translates to:
  /// **'Request Details'**
  String get requestDetails;

  /// Schedule section title
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get schedule;

  /// Duration section title
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationHours;

  /// Volunteers needed section title
  ///
  /// In en, this message translates to:
  /// **'Volunteers Needed'**
  String get volunteersNeeded;

  /// Posted section title
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get posted;

  /// Additional requirements field label
  ///
  /// In en, this message translates to:
  /// **'Additional Requirements'**
  String get additionalRequirements;

  /// Organization field label
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// Apply to volunteer step
  ///
  /// In en, this message translates to:
  /// **'Apply to volunteer'**
  String get applyToVolunteer;

  /// Share request button text
  ///
  /// In en, this message translates to:
  /// **'Share Request'**
  String get shareRequest;

  /// Sharing coming soon message
  ///
  /// In en, this message translates to:
  /// **'Sharing functionality coming soon!'**
  String get sharingFunctionalityComingSoon;

  /// Apply to volunteer request screen title
  ///
  /// In en, this message translates to:
  /// **'Apply to Volunteer Request'**
  String get applyToVolunteerRequest;

  /// Request summary section title
  ///
  /// In en, this message translates to:
  /// **'Request Summary'**
  String get requestSummary;

  /// Your application section title
  ///
  /// In en, this message translates to:
  /// **'Your Application'**
  String get yourApplication;

  /// Volunteer name field label
  ///
  /// In en, this message translates to:
  /// **'Your Name'**
  String get volunteerName;

  /// Volunteer name field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get enterYourName;

  /// Volunteer email field label
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get volunteerEmail;

  /// Volunteer phone field label
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get volunteerPhone;

  /// Volunteer phone field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterYourPhone;

  /// Volunteer area field label
  ///
  /// In en, this message translates to:
  /// **'Your Area'**
  String get volunteerArea;

  /// Volunteer area field hint
  ///
  /// In en, this message translates to:
  /// **'Enter your area or location'**
  String get enterYourArea;

  /// Your skills field label
  ///
  /// In en, this message translates to:
  /// **'Your Skills'**
  String get yourSkills;

  /// Your skills field hint
  ///
  /// In en, this message translates to:
  /// **'List your relevant skills (comma separated)'**
  String get enterYourSkills;

  /// Motivation field label
  ///
  /// In en, this message translates to:
  /// **'Motivation'**
  String get motivation;

  /// Motivation field hint
  ///
  /// In en, this message translates to:
  /// **'Why do you want to volunteer for this request?'**
  String get whyDoYouWantToVolunteer;

  /// Experience field label
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get experience;

  /// Experience field hint
  ///
  /// In en, this message translates to:
  /// **'Describe your relevant experience'**
  String get describeYourExperience;

  /// Submit application button text
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;

  /// Application submitted success message
  ///
  /// In en, this message translates to:
  /// **'Application submitted successfully!'**
  String get applicationSubmittedSuccessfully;

  /// Application submission error message
  ///
  /// In en, this message translates to:
  /// **'Error submitting application. Please try again.'**
  String get errorSubmittingApplication;

  /// Error loading my requests message
  ///
  /// In en, this message translates to:
  /// **'Error loading your requests'**
  String get errorLoadingMyRequests;

  /// Volunteer request applications screen title
  ///
  /// In en, this message translates to:
  /// **'Volunteer Request Applications'**
  String get volunteerRequestApplications;

  /// No applications found message
  ///
  /// In en, this message translates to:
  /// **'No applications found'**
  String get noApplicationsFound;

  /// Error loading applications message
  ///
  /// In en, this message translates to:
  /// **'Error loading applications'**
  String get errorLoadingApplications;

  /// Accept button text
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// Reject button text
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// Application accepted success message
  ///
  /// In en, this message translates to:
  /// **'Application accepted successfully!'**
  String get applicationAccepted;

  /// Application rejected message
  ///
  /// In en, this message translates to:
  /// **'Application rejected'**
  String get applicationRejected;

  /// Error updating application message
  ///
  /// In en, this message translates to:
  /// **'Error updating application. Please try again.'**
  String get errorUpdatingApplication;

  /// Label for accepted count
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// Label for rejected count
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// Open status
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// Closed status
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// Home navigation label
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// Create navigation label
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// Requests navigation label
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requests;

  /// Volunteers navigation label
  ///
  /// In en, this message translates to:
  /// **'Volunteers'**
  String get volunteers;

  /// Profile navigation label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Donation offers section title
  ///
  /// In en, this message translates to:
  /// **'Donation Offers'**
  String get donationOffers;

  /// No donation offers message
  ///
  /// In en, this message translates to:
  /// **'No donation offers yet'**
  String get noDonationOffersYet;

  /// Request status section title
  ///
  /// In en, this message translates to:
  /// **'Request Status'**
  String get requestStatus;

  /// No notifications message
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// Impact section title
  ///
  /// In en, this message translates to:
  /// **'Impact'**
  String get impact;

  /// Total donations count label
  ///
  /// In en, this message translates to:
  /// **'Total Donations'**
  String get totalDonations;

  /// Total schools label
  ///
  /// In en, this message translates to:
  /// **'Total Schools'**
  String get totalSchools;

  /// Total volunteer hours label
  ///
  /// In en, this message translates to:
  /// **'Total Volunteer Hours'**
  String get totalVolunteerHours;

  /// Please log in to view dashboard message
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your dashboard'**
  String get pleaseLogInToViewDashboard;

  /// Please log in to access recipient dashboard message
  ///
  /// In en, this message translates to:
  /// **'Please log in to access recipient dashboard'**
  String get pleaseLogInToAccessRecipientDashboard;

  /// Firebase test screen title
  ///
  /// In en, this message translates to:
  /// **'Firebase Test'**
  String get firebaseTest;

  /// Running tests loading text
  ///
  /// In en, this message translates to:
  /// **'Running Tests...'**
  String get runningTests;

  /// Run Firebase tests button text
  ///
  /// In en, this message translates to:
  /// **'Run Firebase Tests'**
  String get runFirebaseTests;

  /// Instructions section title
  ///
  /// In en, this message translates to:
  /// **'Instructions:'**
  String get instructions;

  /// Firebase test instructions
  ///
  /// In en, this message translates to:
  /// **'1. Make sure you have created the collections in Firebase Console\n2. Verify your security rules are updated\n3. Check that your Firebase project is properly configured\n4. If tests fail, check the console logs for detailed error messages'**
  String get firebaseTestInstructions;

  /// Firebase connection test name
  ///
  /// In en, this message translates to:
  /// **'Firebase Connection'**
  String get firebaseConnection;

  /// Volunteer requests collection test name
  ///
  /// In en, this message translates to:
  /// **'Volunteer Requests Collection'**
  String get volunteerRequestsCollection;

  /// Volunteer applications collection test name
  ///
  /// In en, this message translates to:
  /// **'Volunteer Applications Collection'**
  String get volunteerApplicationsCollection;

  /// Decline button text
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// Volunteer request created success message
  ///
  /// In en, this message translates to:
  /// **'Volunteer request created successfully!'**
  String get volunteerRequestCreatedSuccessfully;

  /// Please log in to create volunteer request message
  ///
  /// In en, this message translates to:
  /// **'Please log in to create a volunteer request'**
  String get pleaseLogInToCreateVolunteerRequest;

  /// Image picker coming soon message
  ///
  /// In en, this message translates to:
  /// **'Image picker coming soon!'**
  String get imagePickerComingSoon;

  /// Add photo button text
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// Button text to try again
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Accept application dialog title
  ///
  /// In en, this message translates to:
  /// **'Accept Application'**
  String get acceptApplication;

  /// Reject application dialog title
  ///
  /// In en, this message translates to:
  /// **'Reject Application'**
  String get rejectApplication;

  /// Refresh button text
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// Filter requests dialog title
  ///
  /// In en, this message translates to:
  /// **'Filter Requests'**
  String get filterRequests;

  /// All types filter option
  ///
  /// In en, this message translates to:
  /// **'All Types'**
  String get allTypes;

  /// Clear button text
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Apply button text
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// Error creating advertisement message
  ///
  /// In en, this message translates to:
  /// **'Error creating advertisement: {error}'**
  String errorCreatingAdvertisement(String error);

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Please enter valid amount message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterValidAmount;

  /// Please log in to make donation message
  ///
  /// In en, this message translates to:
  /// **'Please log in to make a donation'**
  String get pleaseLogInToMakeDonation;

  /// Please select availability option message
  ///
  /// In en, this message translates to:
  /// **'Please select at least one availability option'**
  String get pleaseSelectAvailabilityOption;

  /// Please log in to submit application message
  ///
  /// In en, this message translates to:
  /// **'Please log in to submit a volunteer application'**
  String get pleaseLogInToSubmitApplication;

  /// Language changed success message
  ///
  /// In en, this message translates to:
  /// **'Language changed successfully!'**
  String get languageChangedSuccessfully;

  /// Please log in to view requests message
  ///
  /// In en, this message translates to:
  /// **'Please log in to view your requests'**
  String get pleaseLogInToViewRequests;

  /// Mark as received button text
  ///
  /// In en, this message translates to:
  /// **'Mark as Received'**
  String get markAsReceived;

  /// Complete donation button text
  ///
  /// In en, this message translates to:
  /// **'Complete Donation'**
  String get completeDonation;

  /// Donation accepted success message
  ///
  /// In en, this message translates to:
  /// **'Donation accepted successfully!'**
  String get donationAcceptedSuccessfully;

  /// Donation rejected message
  ///
  /// In en, this message translates to:
  /// **'Donation rejected'**
  String get donationRejected;

  /// Donation marked as received message
  ///
  /// In en, this message translates to:
  /// **'Donation marked as received!'**
  String get donationMarkedAsReceived;

  /// Donation completed success message
  ///
  /// In en, this message translates to:
  /// **'Donation completed successfully!'**
  String get donationCompletedSuccessfully;

  /// Request not found message
  ///
  /// In en, this message translates to:
  /// **'Request not found'**
  String get requestNotFound;

  /// Error loading request message
  ///
  /// In en, this message translates to:
  /// **'Error loading request: {error}'**
  String errorLoadingRequest(String error);

  /// Edit button text
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Delete button text
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Donate items button text
  ///
  /// In en, this message translates to:
  /// **'Donate Items'**
  String get donateItems;

  /// Donate money button text
  ///
  /// In en, this message translates to:
  /// **'Donate Money'**
  String get donateMoney;

  /// Delete request dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Request'**
  String get deleteRequest;

  /// Monetary donation coming soon message
  ///
  /// In en, this message translates to:
  /// **'Monetary donation feature coming soon!'**
  String get monetaryDonationFeatureComingSoon;

  /// Donation created success message
  ///
  /// In en, this message translates to:
  /// **'Donation created successfully!'**
  String get donationCreatedSuccessfully;

  /// Anonymous donor label
  ///
  /// In en, this message translates to:
  /// **'Anonymous Donor'**
  String get anonymousDonor;

  /// Tests completed message
  ///
  /// In en, this message translates to:
  /// **'Tests completed!'**
  String get testsCompleted;

  /// Error running tests message
  ///
  /// In en, this message translates to:
  /// **'Error running tests: {error}'**
  String errorRunningTests(String error);

  /// Request volunteers description
  ///
  /// In en, this message translates to:
  /// **'Request volunteers for teaching, mentoring, or workshops.'**
  String get requestVolunteersDescription;

  /// Request type label
  ///
  /// In en, this message translates to:
  /// **'Request Type'**
  String get requestType;

  /// Basic information label
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// Title field label
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// Description field label
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// Label for urgency field
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get urgency;

  /// Preferred start date field label
  ///
  /// In en, this message translates to:
  /// **'Preferred Start Date'**
  String get preferredStartDate;

  /// Preferred end date field label
  ///
  /// In en, this message translates to:
  /// **'Preferred End Date'**
  String get preferredEndDate;

  /// Upload photos description
  ///
  /// In en, this message translates to:
  /// **'Upload photos to help volunteers understand your request better.'**
  String get uploadPhotosDescription;

  /// Request title field label
  ///
  /// In en, this message translates to:
  /// **'Request Title'**
  String get requestTitle;

  /// Request title hint text
  ///
  /// In en, this message translates to:
  /// **'e.g., Mathematics Teaching Support'**
  String get requestTitleHint;

  /// Description hint text
  ///
  /// In en, this message translates to:
  /// **'Describe what volunteers will do...'**
  String get descriptionHint;

  /// Request title validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a request title'**
  String get pleaseEnterRequestTitle;

  /// Description validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a description'**
  String get pleaseEnterDescription;

  /// Hello greeting with name
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String hello(String name);

  /// Volunteer opportunities title
  ///
  /// In en, this message translates to:
  /// **'Volunteer Opportunities'**
  String get volunteerOpportunities;

  /// Volunteer opportunities description
  ///
  /// In en, this message translates to:
  /// **'Share your time and skills to make a difference in children\'s education.'**
  String get shareTimeAndSkills;

  /// Browse opportunities step
  ///
  /// In en, this message translates to:
  /// **'Browse opportunities'**
  String get browseOpportunities;

  /// Make an impact step
  ///
  /// In en, this message translates to:
  /// **'Make an impact'**
  String get makeAnImpact;

  /// Available opportunities section title
  ///
  /// In en, this message translates to:
  /// **'Available Opportunities'**
  String get availableOpportunities;

  /// Browse volunteer requests card title
  ///
  /// In en, this message translates to:
  /// **'Browse Volunteer Requests'**
  String get browseVolunteerRequests;

  /// Browse volunteer requests description
  ///
  /// In en, this message translates to:
  /// **'View all available volunteer opportunities'**
  String get viewAllAvailableOpportunities;

  /// Register as volunteer card title
  ///
  /// In en, this message translates to:
  /// **'Register as Volunteer'**
  String get registerAsVolunteer;

  /// Register as volunteer description
  ///
  /// In en, this message translates to:
  /// **'Register your skills and availability'**
  String get registerSkillsAndAvailability;

  /// Become regular volunteer section title
  ///
  /// In en, this message translates to:
  /// **'Become a Regular Volunteer'**
  String get becomeRegularVolunteer;

  /// Register skills description
  ///
  /// In en, this message translates to:
  /// **'Register your skills and availability to be notified about matching opportunities.'**
  String get registerSkillsDescription;

  /// No donations yet message
  ///
  /// In en, this message translates to:
  /// **'No donations yet'**
  String get noDonationsYet;

  /// Start making donations message
  ///
  /// In en, this message translates to:
  /// **'Start making donations to help children in need'**
  String get startMakingDonations;

  /// Make donation button text
  ///
  /// In en, this message translates to:
  /// **'Make Donation'**
  String get makeDonation;

  /// Donor profile title
  ///
  /// In en, this message translates to:
  /// **'Donor Profile'**
  String get donorProfile;

  /// Schools helped count label
  ///
  /// In en, this message translates to:
  /// **'Schools Helped'**
  String get schoolsHelped;

  /// Manage notifications description
  ///
  /// In en, this message translates to:
  /// **'Manage your notification preferences'**
  String get manageNotifications;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get areYouSureLogout;

  /// Yes button text
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No button text
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Title for smart matching suggestions screen
  ///
  /// In en, this message translates to:
  /// **'Smart Matching Suggestions'**
  String get smartMatchingSuggestions;

  /// Title for donation matches screen
  ///
  /// In en, this message translates to:
  /// **'Donation Matches'**
  String get donationMatches;

  /// Message when no matching donations are found
  ///
  /// In en, this message translates to:
  /// **'No Matching Donations Found'**
  String get noMatchingDonations;

  /// Description when no matching donations are found
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any donations that match your current requests. Try creating more specific requests or check back later.'**
  String get noMatchingDonationsDescription;

  /// Message when no matching requests are found
  ///
  /// In en, this message translates to:
  /// **'No Matching Requests Found'**
  String get noMatchingRequests;

  /// Description when no matching requests are found
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any requests that match your current donations. Try creating more diverse donations or check back later.'**
  String get noMatchingRequestsDescription;

  /// Title for match statistics
  ///
  /// In en, this message translates to:
  /// **'Match Statistics'**
  String get matchStatistics;

  /// Button text to view statistics
  ///
  /// In en, this message translates to:
  /// **'View Statistics'**
  String get viewStatistics;

  /// Button text to go back to matches list
  ///
  /// In en, this message translates to:
  /// **'Back to Matches'**
  String get backToMatches;

  /// Label for total matches count
  ///
  /// In en, this message translates to:
  /// **'Total Matches'**
  String get totalMatches;

  /// Label for accepted matches count
  ///
  /// In en, this message translates to:
  /// **'Accepted Matches'**
  String get acceptedMatches;

  /// Label for pending matches count
  ///
  /// In en, this message translates to:
  /// **'Pending Matches'**
  String get pendingMatches;

  /// Label for rejected matches count
  ///
  /// In en, this message translates to:
  /// **'Rejected Matches'**
  String get rejectedMatches;

  /// Label for acceptance rate
  ///
  /// In en, this message translates to:
  /// **'Acceptance Rate'**
  String get acceptanceRate;

  /// Label for match details section
  ///
  /// In en, this message translates to:
  /// **'Match Details'**
  String get matchDetails;

  /// Label for matching factors
  ///
  /// In en, this message translates to:
  /// **'Matching Factors'**
  String get matchingFactors;

  /// Text for exact match
  ///
  /// In en, this message translates to:
  /// **'Exact Match'**
  String get exactMatch;

  /// Text for related match
  ///
  /// In en, this message translates to:
  /// **'Related Match'**
  String get relatedMatch;

  /// Text for compatible match
  ///
  /// In en, this message translates to:
  /// **'Compatible Match'**
  String get compatibleMatch;

  /// Text for nearby match
  ///
  /// In en, this message translates to:
  /// **'Nearby Match'**
  String get nearbyMatch;

  /// Text for category match
  ///
  /// In en, this message translates to:
  /// **'Category Match'**
  String get categoryMatch;

  /// Text for urgency match
  ///
  /// In en, this message translates to:
  /// **'Urgency Match'**
  String get urgencyMatch;

  /// Text for location match
  ///
  /// In en, this message translates to:
  /// **'Location Match'**
  String get locationMatch;

  /// Text for quantity match
  ///
  /// In en, this message translates to:
  /// **'Quantity Match'**
  String get quantityMatch;

  /// Text for description match
  ///
  /// In en, this message translates to:
  /// **'Description Match'**
  String get descriptionMatch;

  /// Text for combined match
  ///
  /// In en, this message translates to:
  /// **'Combined Match'**
  String get combinedMatch;

  /// Text for perfect match score
  ///
  /// In en, this message translates to:
  /// **'Perfect Match'**
  String get perfectMatch;

  /// Text for excellent match score
  ///
  /// In en, this message translates to:
  /// **'Excellent Match'**
  String get excellentMatch;

  /// Text for very good match score
  ///
  /// In en, this message translates to:
  /// **'Very Good Match'**
  String get veryGoodMatch;

  /// Text for good match score
  ///
  /// In en, this message translates to:
  /// **'Good Match'**
  String get goodMatch;

  /// Text for fair match score
  ///
  /// In en, this message translates to:
  /// **'Fair Match'**
  String get fairMatch;

  /// Text for poor match score
  ///
  /// In en, this message translates to:
  /// **'Poor Match'**
  String get poorMatch;

  /// Button text to accept a match
  ///
  /// In en, this message translates to:
  /// **'Accept Match'**
  String get acceptMatch;

  /// Button text to reject a match
  ///
  /// In en, this message translates to:
  /// **'Reject Match'**
  String get rejectMatch;

  /// Confirmation message for accepting a match
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to accept this match?'**
  String get acceptMatchConfirmation;

  /// Confirmation message for rejecting a match
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this match?'**
  String get rejectMatchConfirmation;

  /// Label for optional notes field
  ///
  /// In en, this message translates to:
  /// **'Notes (Optional)'**
  String get notesOptional;

  /// Placeholder for notes field
  ///
  /// In en, this message translates to:
  /// **'Add any additional notes...'**
  String get addNotes;

  /// Label for optional reason field
  ///
  /// In en, this message translates to:
  /// **'Reason (Optional)'**
  String get reasonOptional;

  /// Placeholder for reason field
  ///
  /// In en, this message translates to:
  /// **'Add reason for rejection...'**
  String get addReason;

  /// Message when match is accepted
  ///
  /// In en, this message translates to:
  /// **'Match Accepted'**
  String get matchAccepted;

  /// Message when match is rejected
  ///
  /// In en, this message translates to:
  /// **'Match Rejected'**
  String get matchRejected;

  /// Label for total count
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// Label for category field
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// Donation details section title
  ///
  /// In en, this message translates to:
  /// **'Donation Details'**
  String get donationDetails;

  /// Completion details section title
  ///
  /// In en, this message translates to:
  /// **'Completion Details'**
  String get completionDetails;

  /// Tracking number field label
  ///
  /// In en, this message translates to:
  /// **'Tracking Number'**
  String get trackingNumber;

  /// Tracking number field hint
  ///
  /// In en, this message translates to:
  /// **'Enter tracking number'**
  String get enterTrackingNumber;

  /// Tracking number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter tracking number'**
  String get pleaseEnterTrackingNumber;

  /// Completion notes field label
  ///
  /// In en, this message translates to:
  /// **'Completion Notes'**
  String get completionNotes;

  /// Completion notes field hint
  ///
  /// In en, this message translates to:
  /// **'Enter completion notes'**
  String get enterCompletionNotes;

  /// Delivery photos section title
  ///
  /// In en, this message translates to:
  /// **'Delivery Photos'**
  String get deliveryPhotos;

  /// Add delivery photos text
  ///
  /// In en, this message translates to:
  /// **'Add delivery photos'**
  String get addDeliveryPhotos;

  /// Completed donations count label
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedDonations;

  /// Message when there are no completed donations
  ///
  /// In en, this message translates to:
  /// **'No completed donations'**
  String get noCompletedDonations;

  /// No completed donations description
  ///
  /// In en, this message translates to:
  /// **'You haven\'t received any completed donations yet. When donors complete their donations, they will appear here.'**
  String get noCompletedDonationsDescription;

  /// Completed on date text
  ///
  /// In en, this message translates to:
  /// **'Completed on {date}'**
  String completedOn(String date);

  /// Donation statistics title
  ///
  /// In en, this message translates to:
  /// **'Donation Statistics'**
  String get donationStats;

  /// Request statistics title
  ///
  /// In en, this message translates to:
  /// **'Request Statistics'**
  String get requestStats;

  /// Completion rate label
  ///
  /// In en, this message translates to:
  /// **'Completion Rate'**
  String get completionRate;

  /// Approved status
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// Item name field label
  ///
  /// In en, this message translates to:
  /// **'Item Name'**
  String get itemName;

  /// Delivery method field label
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get deliveryMethod;

  /// Request progress section title
  ///
  /// In en, this message translates to:
  /// **'Request Progress'**
  String get requestProgress;

  /// Received label
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// Request fully fulfilled message
  ///
  /// In en, this message translates to:
  /// **'Request is fully fulfilled!'**
  String get requestFullyFulfilled;

  /// Status updated section title
  ///
  /// In en, this message translates to:
  /// **'Status Updated'**
  String get statusUpdated;

  /// Request ID label
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get requestId;

  /// New status label
  ///
  /// In en, this message translates to:
  /// **'New Status'**
  String get newStatus;

  /// Received quantity label
  ///
  /// In en, this message translates to:
  /// **'Received Quantity'**
  String get receivedQuantity;

  /// Loading request status message
  ///
  /// In en, this message translates to:
  /// **'Loading request status...'**
  String get loadingRequestStatus;

  /// Real-time test screen title
  ///
  /// In en, this message translates to:
  /// **'Real-Time Test'**
  String get realTimeTest;

  /// Call button text
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// Message button text
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// Contact information section title
  ///
  /// In en, this message translates to:
  /// **'Contact Information'**
  String get contactInfo;

  /// Contact number field label
  ///
  /// In en, this message translates to:
  /// **'Contact Number'**
  String get contactNumber;

  /// Contact number field hint
  ///
  /// In en, this message translates to:
  /// **'Enter contact number'**
  String get enterContactNumber;

  /// Contact number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter contact number'**
  String get pleaseEnterContactNumber;

  /// Valid contact number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid contact number'**
  String get pleaseEnterValidContactNumber;

  /// Courier service selection dialog title
  ///
  /// In en, this message translates to:
  /// **'Select Courier Service'**
  String get selectCourierService;

  /// Courier service selection message
  ///
  /// In en, this message translates to:
  /// **'Choose a courier service to handle the delivery of your donation:'**
  String get chooseCourierServiceMessage;

  /// PickMe service description
  ///
  /// In en, this message translates to:
  /// **'Fast and reliable delivery service'**
  String get pickmeDescription;

  /// Uber Eats service description
  ///
  /// In en, this message translates to:
  /// **'Uber\'s delivery platform'**
  String get uberEatsDescription;

  /// Foodpanda service description
  ///
  /// In en, this message translates to:
  /// **'Food and goods delivery service'**
  String get foodpandaDescription;

  /// Success message when courier service is opened
  ///
  /// In en, this message translates to:
  /// **'Courier service opened successfully'**
  String get courierServiceOpened;

  /// Error message when courier service fails to open
  ///
  /// In en, this message translates to:
  /// **'Could not open courier service'**
  String get courierServiceError;

  /// Skip button text
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Live status indicator
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// Offline status indicator
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Error status indicator
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Real-time updates active status
  ///
  /// In en, this message translates to:
  /// **'Real-time Updates Active'**
  String get realTimeUpdatesActive;

  /// Real-time updates inactive status
  ///
  /// In en, this message translates to:
  /// **'Real-time Updates Inactive'**
  String get realTimeUpdatesInactive;

  /// Real-time updates error status
  ///
  /// In en, this message translates to:
  /// **'Real-time Updates Error'**
  String get realTimeUpdatesError;

  /// Real-time updates description
  ///
  /// In en, this message translates to:
  /// **'Your data is being updated in real-time'**
  String get realTimeUpdatesDescription;

  /// Real-time updates inactive description
  ///
  /// In en, this message translates to:
  /// **'Real-time updates are not active'**
  String get realTimeUpdatesInactiveDescription;

  /// Request status updated notification
  ///
  /// In en, this message translates to:
  /// **'Request status updated'**
  String get requestStatusUpdated;

  /// New donation received notification
  ///
  /// In en, this message translates to:
  /// **'New donation received'**
  String get newDonationReceived;

  /// Donation completed notification
  ///
  /// In en, this message translates to:
  /// **'Donation completed'**
  String get donationCompleted;

  /// Real-time update notification title
  ///
  /// In en, this message translates to:
  /// **'Real-time Update'**
  String get realTimeUpdateNotification;

  /// Items donated count label
  ///
  /// In en, this message translates to:
  /// **'Items Donated'**
  String get itemsDonated;

  /// Recent activity section title
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get recentActivity;

  /// Title for donation approvals screen
  ///
  /// In en, this message translates to:
  /// **'Donation Approvals'**
  String get donationApprovals;

  /// Tab title for pending approval donations
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApproval;

  /// Tab title for pending acceptance donations
  ///
  /// In en, this message translates to:
  /// **'Pending Acceptance'**
  String get pendingAcceptance;

  /// Message when there are no pending approvals
  ///
  /// In en, this message translates to:
  /// **'No pending approvals'**
  String get noPendingApprovals;

  /// Message when there are no pending acceptance
  ///
  /// In en, this message translates to:
  /// **'No pending acceptance'**
  String get noPendingAcceptance;

  /// Terms and conditions title
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditions;

  /// Terms and conditions description
  ///
  /// In en, this message translates to:
  /// **'Read our terms and conditions'**
  String get termsAndConditionsDescription;

  /// Terms and conditions page title
  ///
  /// In en, this message translates to:
  /// **'Terms and Conditions'**
  String get termsAndConditionsTitle;

  /// Last updated date
  ///
  /// In en, this message translates to:
  /// **'Last Updated: {date}'**
  String lastUpdated(String date);

  /// Acceptance of terms section title
  ///
  /// In en, this message translates to:
  /// **'1. Acceptance of Terms'**
  String get acceptanceOfTerms;

  /// Acceptance of terms content
  ///
  /// In en, this message translates to:
  /// **'By accessing and using DonorDesk, you accept and agree to be bound by the terms and provision of this agreement. If you do not agree to abide by the above, please do not use this service.'**
  String get acceptanceOfTermsContent;

  /// Use of service section title
  ///
  /// In en, this message translates to:
  /// **'2. Use of Service'**
  String get useOfService;

  /// Use of service content
  ///
  /// In en, this message translates to:
  /// **'DonorDesk is designed to connect donors with educational institutions in need. Users may:\n• Create donation requests for educational materials\n• Browse and fulfill donation requests\n• Track donation progress\n• Participate in volunteer activities\n\nAll requests must include a valid approval form signed by the Zonal Education Office or relevant authority.'**
  String get useOfServiceContent;

  /// User responsibilities section title
  ///
  /// In en, this message translates to:
  /// **'3. User Responsibilities'**
  String get userResponsibilities;

  /// User responsibilities content
  ///
  /// In en, this message translates to:
  /// **'Users are responsible for:\n• Providing accurate and truthful information\n• Ensuring all donation requests are legitimate and properly authorized\n• Maintaining the security of their account\n• Complying with all applicable laws and regulations\n• Respecting the privacy and dignity of other users'**
  String get userResponsibilitiesContent;

  /// Prohibited activities section title
  ///
  /// In en, this message translates to:
  /// **'4. Prohibited Activities'**
  String get prohibitedActivities;

  /// Prohibited activities content
  ///
  /// In en, this message translates to:
  /// **'The following activities are prohibited:\n• Creating false or misleading donation requests\n• Using the service for commercial purposes without authorization\n• Harassing or abusing other users\n• Violating any applicable laws or regulations\n• Attempting to gain unauthorized access to the system'**
  String get prohibitedActivitiesContent;

  /// Privacy policy section title
  ///
  /// In en, this message translates to:
  /// **'5. Privacy Policy'**
  String get privacyPolicy;

  /// Privacy policy content
  ///
  /// In en, this message translates to:
  /// **'Your privacy is important to us. We collect and use your information in accordance with our Privacy Policy. By using our service, you consent to the collection and use of information as described in our Privacy Policy.'**
  String get privacyPolicyContent;

  /// Disclaimer section title
  ///
  /// In en, this message translates to:
  /// **'6. Disclaimer'**
  String get disclaimer;

  /// Disclaimer content
  ///
  /// In en, this message translates to:
  /// **'DonorDesk provides a platform for connecting donors and recipients. We do not guarantee the quality, safety, or legality of donations or the accuracy of user-provided information. Users participate at their own risk.'**
  String get disclaimerContent;

  /// Limitation of liability section title
  ///
  /// In en, this message translates to:
  /// **'7. Limitation of Liability'**
  String get limitationOfLiability;

  /// Limitation of liability content
  ///
  /// In en, this message translates to:
  /// **'DonorDesk shall not be liable for any direct, indirect, incidental, special, or consequential damages resulting from the use or inability to use the service, even if we have been advised of the possibility of such damages.'**
  String get limitationOfLiabilityContent;

  /// Termination section title
  ///
  /// In en, this message translates to:
  /// **'8. Termination'**
  String get termination;

  /// Termination content
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to terminate or suspend your account at any time, with or without notice, for any reason, including violation of these terms and conditions.'**
  String get terminationContent;

  /// Changes to terms section title
  ///
  /// In en, this message translates to:
  /// **'9. Changes to Terms'**
  String get changesToTerms;

  /// Changes to terms content
  ///
  /// In en, this message translates to:
  /// **'We reserve the right to modify these terms and conditions at any time. Users will be notified of significant changes, and continued use of the service constitutes acceptance of the modified terms.'**
  String get changesToTermsContent;

  /// Contact information content
  ///
  /// In en, this message translates to:
  /// **'If you have any questions about these Terms and Conditions, please contact us at:\n\nEmail: support@donordesk.lk\nPhone: +94 11 234 5678\nAddress: 123 Education Street, Colombo 07, Sri Lanka'**
  String get contactInformationContent;

  /// Governing law section title
  ///
  /// In en, this message translates to:
  /// **'11. Governing Law'**
  String get governingLaw;

  /// Governing law content
  ///
  /// In en, this message translates to:
  /// **'These terms and conditions are governed by and construed in accordance with the laws of Sri Lanka. Any disputes arising from these terms shall be subject to the exclusive jurisdiction of the courts of Sri Lanka.'**
  String get governingLawContent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
