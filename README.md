# Next Era Betting

> A revolutionary betting platform where you win but never lose - built with Flutter and Firebase.

## Overview

Next Era Betting is a modern sports betting mobile application that introduces a unique "no-loss" betting mechanic. Users can place bets on esports events, follow their favorite teams, watch live streams, and climb the leaderboard - all without the risk of losing their credits when bets don't go their way.

## Features

### Core Functionality
- **No-Loss Betting System**: Place bets without losing credits on unsuccessful predictions
- **Real-time Event Tracking**: Stay updated with live esports events and matches
- **Team Following**: Follow your favorite teams and get personalized updates
- **Live Streaming**: Watch live esports streams directly in the app
- **Leaderboard**: Compete with other users and climb the rankings
- **Achievements System**: Unlock achievements and earn rewards
- **Daily Login Rewards**: Earn bonus credits for consecutive logins
- **Referral Program**: Invite friends and earn rewards

### User Experience
- **Dark/Light Theme**: Customizable app theme with persistent preferences
- **Push Notifications**: Real-time updates on events, bets, and achievements
- **Betting History**: Track all your past and active bets
- **Wallet Management**: Monitor your credits and transaction history
- **Onboarding Flow**: Smooth introduction for new users

## Tech Stack

### Framework & Language
- **Flutter** (SDK ^3.9.2) - Cross-platform mobile development
- **Dart** - Programming language

### State Management
- **Riverpod** (^2.4.9) - Reactive state management
- **Riverpod Annotation** (^2.3.3) - Code generation for providers

### Backend & Database
- **Firebase Core** (^3.3.0) - Firebase SDK
- **Firebase Authentication** (^5.1.4) - User authentication
- **Cloud Firestore** (^5.2.1) - NoSQL cloud database
- **Firebase Messaging** (^15.0.4) - Push notifications
- **Google Sign-In** (^6.2.1) - OAuth authentication

### Navigation
- **go_router** (^14.2.0) - Declarative routing

### UI Components
- **Cached Network Image** (^3.3.1) - Efficient image loading
- **Carousel Slider** (^5.0.0) - Image carousels
- **Shimmer** (^3.0.0) - Loading placeholders
- **Lottie** (^3.1.0) - Animations
- **Confetti** (^0.7.0) - Celebration effects
- **Smooth Page Indicator** (^1.1.0) - Page indicators

### Media
- **Video Player** (^2.8.7) - Video playback
- **Chewie** (^1.8.1) - Video player UI

### Utilities
- **Shared Preferences** (^2.2.2) - Local key-value storage
- **Intl** (^0.19.0) - Internationalization
- **UUID** (^4.4.0) - Unique ID generation
- **Timeago** (^3.6.1) - Human-readable timestamps
- **Share Plus** (^10.1.2) - Social sharing

## Architecture

The project follows a simplified feature-based architecture:

```
lib/
├── app/                    # App-level configuration
│   ├── routes.dart        # Route definitions
│   ├── theme.dart         # Theme configuration
│   └── theme_provider.dart
├── core/                  # Shared utilities
│   ├── constants/
│   ├── services/
│   └── widgets/
└── features/              # Feature modules
    ├── auth/              # Authentication & user management
    ├── betting/           # Betting system
    ├── events/            # Event management
    ├── teams/             # Team profiles
    ├── streams/           # Live streaming
    ├── leaderboard/       # Rankings
    ├── achievements/      # Achievement system
    ├── wallet/            # Credit management
    ├── notifications/     # Push notifications
    ├── onboarding/        # User onboarding
    └── home/              # Main navigation
```

Each feature follows a three-layer structure:
- **Models**: Data structures and JSON serialization
- **Services**: Business logic and Firebase operations
- **Presentation**: UI components and controllers

## Getting Started

### Prerequisites

- Flutter SDK (^3.9.2 or higher)
- Dart SDK
- Android Studio / Xcode
- Firebase account

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/anand2026/Next-Era-Media-Group-assignment.git
   cd next_era_betting
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**

   This project requires Firebase configuration files:

   - **Android**: Place `google-services.json` in `android/app/`
   - **iOS**: Place `GoogleService-Info.plist` in `ios/Runner/`

   To set up Firebase:
   1. Create a new project in [Firebase Console](https://console.firebase.google.com/)
   2. Enable Authentication (Email/Password and Google Sign-In)
   3. Create a Firestore database
   4. Enable Firebase Cloud Messaging
   5. Download configuration files for Android and iOS
   6. Add the configuration files to your project

4. **Run the app**
   ```bash
   flutter run
   ```

## Firebase Collections Structure

### users/{uid}
```dart
{
  id: String,
  email: String,
  displayName: String,
  photoUrl: String,
  credits: int,                    // Default: 1000
  following: List<String>,         // Team IDs
  seenOnboarding: bool,
  createdAt: Timestamp,
  updatedAt: Timestamp,
}
```

### teams/{teamId}
```dart
{
  id: String,
  name: String,
  logo: String,
  banner: String,
  followersCount: int,
  winRate: double,
  totalMatches: int,
  description: String,
  createdAt: Timestamp,
}
```

### events/{eventId}
```dart
{
  id: String,
  title: String,
  description: String,
  banner: String,
  teamAId: String,
  teamBId: String,
  status: String,                  // ongoing, upcoming, completed
  startTime: Timestamp,
  endTime: Timestamp,
  winner: String?,                 // Team ID
  createdAt: Timestamp,
}
```

### users/{uid}/bets/{betId}
```dart
{
  id: String,
  eventId: String,
  eventTitle: String,
  teamId: String,
  teamName: String,
  stake: int,
  odds: double,
  potentialReward: int,
  status: String,                  // active, won, lost
  placedAt: Timestamp,
  settledAt: Timestamp?,
}
```

## No-Loss Betting Mechanic

The core innovation of this app is the no-loss betting system:

1. **Initial Credits**: Users start with 1,000 credits
2. **Placing Bets**: Credits are NOT deducted when placing a bet
3. **Winning**: Reward credits are added to the user's balance
4. **Losing**: No credits are deducted - user keeps their balance
5. **Leaderboard**: Rankings based on total credits earned

This creates a risk-free environment where users can enjoy betting without financial loss.

## Key Features Explained

### Authentication
- Email/Password registration and login
- Google Sign-In integration
- Automatic user profile creation in Firestore
- Persistent session management

### Betting System
- Browse upcoming and ongoing events
- Place bets with customizable stake amounts
- Real-time odds calculation
- Betting history tracking
- Automatic bet settlement

### Live Streaming
- Watch live esports streams
- Integrated video player with controls
- Real-time viewer count
- Team-specific streams

### Achievements
- Unlock achievements through app usage
- Track progress towards goals
- Earn bonus credits for achievements
- Multiple achievement categories

### Daily Rewards
- Consecutive login tracking
- Increasing rewards for login streaks
- Bonus credits for daily check-ins
- Streak reset notification

## Development

### Running Tests
```bash
flutter test
```

### Building for Production

**Android:**
```bash
flutter build apk --release
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

### Code Generation
The project uses code generation for Riverpod providers:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## Project Guidelines

Refer to `CLAUDE.md` for detailed development guidelines including:
- Architecture patterns
- Code style conventions
- Service organization
- Exception handling
- Security best practices

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is developed as part of Next Era Media Group assignment.

## Contact

For questions or feedback, please open an issue on GitHub.

---

Built with ❤️ using Flutter