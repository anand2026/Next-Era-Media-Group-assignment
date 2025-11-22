# Flutter Project: Next Era Betting

# Claude Operating Manual (CLAUDE.md)

## 0) Stack & Architecture

* **Stack:** Flutter + Riverpod + go_router + Firebase (Firestore, Auth).
* **Architecture:** Simplified Architecture → Models → Services → Presentation.
* **Data Storage:** Firebase Firestore for cloud data storage with real-time synchronization.
* **Authentication:** Firebase Auth with Email/Password and Google Sign-In.

## 1) Folder Structure

```
lib/
  app/
  core/
  features/
    <feature_name>/
      models/
      services/
      presentation/
```

## 2) Layer Rules

* **Models:** Plain Dart classes with JSON serialization for Firestore.
* **Services:** Handles Firestore operations and business logic.
  - **Structure:** Main public functions at top, supportive private functions at bottom after `// ===== SUPPORTIVE FUNCTIONS =====` separator.
  - **Exceptions:** Use generic exceptions only - avoid specific exception types for consistency. Don't wrap operations in try-catch if you're just going to throw an exception anyway.
* **Presentation:** Single controller + screens/widgets.
* UI Theme: All UI must strictly use the defined theme colors from app/theme.

## 3) State Management

* Riverpod (StateNotifier / AsyncNotifier).
* Providers local to feature.

## 4) Data Persistence

* All data stored in Firebase Firestore.
* Real-time synchronization across devices.
* Offline persistence enabled by default.

## 5) Models

* Plain Dart classes.
* JSON serialization for Firestore documents.
* **All model fields must be nullable** to prevent crashes on data changes.
* **Supporting Model Naming Convention:** All supporting/helper models must end with "Supporting" (e.g., `UserStatsSupporting`, `ConfigSupporting`) to distinguish them from main entity models.

**Example:**
```dart
class User {
  final String? id;
  final String? name;
  final DateTime? createdAt;

  User({
    this.id,
    this.name,
    this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String?,
      name: map['name'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
```

## 6) Data Storage

* **Firebase Firestore:** Primary database for all app data.
  - Real-time listeners for live updates.
  - Queries and filtering using Firestore Query API.
  - Subcollections for nested data (e.g., users/{uid}/bets).
* **SharedPreferences:** Use only for simple key-value pairs.
  - User preferences, settings, flags.
  - Simple state persistence.
  - **Never use for complex data structures or large datasets.**

## 7) Data Management

**Pattern:**

* All data operations use Firebase Firestore.
* Services handle Firestore CRUD operations.
* StreamBuilders for real-time UI updates.

**Firestore Collections:**

* users/{uid}
* teams/{teamId}
* events/{eventId}
* streams/{streamId}
* notifications/{uid}/notifications/{notificationId}
* users/{uid}/bets/{betId}

**Data Operations:**

* Create: `FirebaseFirestore.instance.collection('users').add({...})`
* Read: `FirebaseFirestore.instance.collection('users').doc(uid).get()`
* Update: `FirebaseFirestore.instance.collection('users').doc(uid).update({...})`
* Delete: `FirebaseFirestore.instance.collection('users').doc(uid).delete()`
* Real-time: `FirebaseFirestore.instance.collection('users').snapshots()`

## 8) Navigation

* go_router with typed routes.
* Use AppRouteEndpoints.dart class with static variables for all route paths.

## 9) User Management

* Firebase Authentication for user management.
* Email/Password authentication.
* Google Sign-In integration.
* User data stored in Firestore `users/{uid}` collection.

## 10) Firebase Collections Structure

**users/{uid}**
```dart
{
  id: String,
  email: String,
  displayName: String,
  photoUrl: String,
  credits: int (default: 1000),
  following: List<String> (teamIds),
  seenOnboarding: bool,
  createdAt: Timestamp,
  updatedAt: Timestamp,
}
```

**teams/{teamId}**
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

**events/{eventId}**
```dart
{
  id: String,
  title: String,
  description: String,
  banner: String,
  teamAId: String,
  teamBId: String,
  status: String (ongoing, upcoming, completed),
  startTime: Timestamp,
  endTime: Timestamp,
  winner: String?, (teamId)
  createdAt: Timestamp,
}
```

**streams/{streamId}**
```dart
{
  id: String,
  title: String,
  thumbnail: String,
  videoUrl: String,
  teamId: String,
  isLive: bool,
  viewerCount: int,
  startTime: Timestamp,
  createdAt: Timestamp,
}
```

**users/{uid}/bets/{betId}**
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
  status: String (active, won, lost),
  placedAt: Timestamp,
  settledAt: Timestamp?,
}
```

## 11) Service Organization

* **Function Order:**
  - Main public methods at the top
  - Supportive private methods at the bottom after separator
  - Use `// ===== SUPPORTIVE FUNCTIONS =====` separator line

* **Exception Handling:**
  - Use generic `Exception()` only
  - Avoid specific exception types (FirebaseAuthException, etc.)
  - Keep error messages descriptive but generic

**Example Service Structure:**
```dart
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Main public methods
  Future<User> signIn(String email, String password) async {
    final userCredential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapFirebaseUser(userCredential.user!);
  }

  // ===== SUPPORTIVE FUNCTIONS =====

  User _mapFirebaseUser(FirebaseUser user) { ... }
}
```

## 12) Code Style

* final for locals, const widgets.
* Max 40 lines per method.
* **Current Task Only**: Create only what's needed for the current message/task. Don't add methods, components, classes, or variables for future features or "just in case" scenarios.

## 13) Security

* No secrets in repo.
* Validate inputs, sanitize outputs.
* Use Firebase Security Rules for Firestore and Storage.
* Never expose Firebase API keys in client code (use environment variables for sensitive operations).

## 14) No-Loss Betting Mechanic

**Critical Business Logic:**
* Users start with 1000 credits.
* When placing a bet, credits are NOT deducted.
* If user wins: Add reward to credits.
* If user loses: No credit change (this is the "no-loss" mechanic).
* Update bet status to 'won' or 'lost' after event completion.

**Implementation:**
```dart
// Placing a bet - DO NOT deduct credits
await _firestore.collection('users').doc(uid).collection('bets').add({
  'stake': stake,
  'status': 'active',
  // ... other fields
});

// If user wins
await _firestore.collection('users').doc(uid).update({
  'credits': FieldValue.increment(reward),
});
await _firestore.collection('users').doc(uid).collection('bets').doc(betId).update({
  'status': 'won',
});

// If user loses
await _firestore.collection('users').doc(uid).collection('bets').doc(betId).update({
  'status': 'lost',
  // NO credit deduction
});
```
