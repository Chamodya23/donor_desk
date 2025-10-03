# DonorDesk - Mobile Donation Management System

## 📱 Project Overview

DonorDesk is a comprehensive Flutter-based mobile application designed to facilitate efficient donation management and coordination between donors, recipients, and volunteers. This research project demonstrates modern mobile app development practices with real-time features, location-based matching, and multi-role user management.

## 🎯 Key Features

### 🔐 Authentication & User Management
- Multi-role authentication (Donor, Recipient, Volunteer)
- Email verification and password recovery
- Social login integration
- Language selection and localization support
- User profile management

### 💰 Donation Management
- Create and manage donation requests
- Real-time donation tracking
- Donation completion workflow
- Image upload for donation items
- Category-based donation organization
- Quantity and monetary donation support

### 🤝 Smart Matching System
- Location-based donor-recipient matching
- Intelligent request-donation pairing
- Real-time status updates
- Notification system for matches

### 📍 Location Services
- GPS-based location tracking
- Geocoding for address management
- Location-based volunteer coordination
- Distance calculation for optimal matching

### 💬 Communication Features
- In-app messaging system
- Real-time notifications
- Status updates and alerts
- Volunteer coordination

### 📊 Analytics & Tracking
- Donation completion statistics
- Impact metrics and reporting
- User activity tracking
- Performance analytics

## 🛠 Technical Architecture

### Frontend Framework
- **Flutter 3.9.0** - Cross-platform mobile development
- **Dart** - Programming language
- **Material Design** - UI/UX framework

### State Management
- **Flutter Bloc** - Predictable state management
- **Provider** - Dependency injection and state sharing
- **Equatable** - Value equality for state objects

### Backend Services
- **Firebase Core** - Backend infrastructure
- **Firebase Authentication** - User authentication
- **Cloud Firestore** - NoSQL database
- **Firebase Storage** - File storage

### Key Dependencies
```yaml
dependencies:
  flutter_bloc: ^8.1.6          # State management
  firebase_core: ^3.15.2        # Firebase integration
  firebase_auth: ^5.7.0         # Authentication
  cloud_firestore: ^5.6.12      # Database
  geolocator: ^10.1.0           # Location services
  url_launcher: ^6.3.1          # External app integration
  image_picker: ^1.0.7          # Image selection
  http: ^1.1.0                  # HTTP requests
  shared_preferences: ^2.2.2   # Local storage
```

## 🏗 Project Structure

```
lib/
├── app/                    # App configuration
├── config/                 # App settings and themes
├── core/                   # Core services and repositories
├── features/               # Feature-based modules
│   ├── authentication/     # User auth and registration
│   ├── donations/          # Donation management
│   ├── donor/              # Donor-specific features
│   ├── recipient/          # Recipient-specific features
│   ├── volunteer/          # Volunteer management
│   ├── messaging/          # Communication features
│   ├── notifications/      # Push notifications
│   ├── location_matching/  # Location-based matching
│   └── smart_matching/    # AI-powered matching
├── shared/                 # Shared components
└── l10n/                   # Localization files
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.9.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Firebase project setup
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd donor_desk
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project
   - Enable Authentication and Firestore
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in the respective platform folders

4. **Run the application**
   ```bash
   flutter run
   ```

### Platform-Specific Setup

#### Android
- Minimum SDK: 21
- Target SDK: 34
- Place `google-services.json` in `android/app/`

#### iOS
- iOS 11.0 or higher
- Place `GoogleService-Info.plist` in `ios/Runner/`

## 🔧 Configuration

### Firebase Setup
1. Create a new Firebase project
2. Enable Authentication (Email/Password)
3. Enable Cloud Firestore
4. Configure security rules
5. Enable Cloud Storage for image uploads

### Environment Variables
Create a `.env` file in the root directory:
```
FIREBASE_API_KEY=your_api_key
FIREBASE_PROJECT_ID=your_project_id
```

## 📱 Screenshots

*[Add screenshots of your application here]*

## 🧪 Testing

Run the test suite:
```bash
flutter test
```

Run integration tests:
```bash
flutter drive --target=test_driver/app.dart
```

## 📊 Performance Metrics

- **App Size**: Optimized for mobile deployment
- **Startup Time**: < 3 seconds
- **Memory Usage**: Optimized for low-end devices
- **Battery Usage**: Efficient location and background services

## 🔒 Security Features

- Secure authentication with Firebase
- Data encryption in transit and at rest
- Input validation and sanitization
- Role-based access control
- Secure image upload with validation

## 🌐 Internationalization

- Multi-language support
- RTL language compatibility
- Localized date and number formats
- Dynamic language switching

## 📈 Research Contributions

This project demonstrates:
- Modern Flutter architecture patterns
- Real-time data synchronization
- Location-based service integration
- Multi-role user management
- Scalable mobile app design
- Firebase integration best practices

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is developed for research purposes. Please refer to the license file for more details.

## 👨‍💻 Author

Research Student
- Institution: NSBM Green University
- Course: BSc(hons) in Software Engineering
- Academic Year: 4th Year

## 🙏 Acknowledgments

- Flutter team for the excellent framework
- Firebase for backend services
- Open source community for various packages
- Academic supervisors and peers

---

*This project is part of academic research in mobile application development and donation management systems.*
