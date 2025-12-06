# Knovator Flutter Task - Posts Management App

A Flutter mobile application that displays posts from JSONPlaceholder API with local caching, read status tracking, and BLoC state management.

## 📱 Features

✅ **Post List Display**
- Fetches posts from [JSONPlaceholder API](https://jsonplaceholder.typicode.com/posts)
- Shows posts with light yellow background (unread) and white background (read)
- Pull-to-refresh functionality
- Smooth scrolling with optimized list rendering

✅ **Mark as Read**
- Automatically marks post as read when user taps on it
- Persistent read status using local storage
- Visual indicators for read/unread posts

✅ **Local Storage & Caching**
- Uses **Hive** for efficient local data storage
- Shows cached data immediately on app launch
- Fetches fresh data from API in the background
- Seamlessly updates UI when new data arrives
- Preserves read status across app restarts

✅ **Post Detail Screen**
- Displays full post details with title and body
- Clean, readable interface
- Error handling with retry option

✅ **Error Handling**
- Meaningful error messages for:
  - No internet connection
  - Server errors
  - API failures
- Retry functionality
- Shows cached data even when API fails
- Graceful degradation

✅ **State Management**
- **BLoC (Business Logic Component)** pattern
- Clean separation of business logic and UI
- Reactive state updates
- Proper event handling

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                      # Core utilities and services
│   ├── constants/             # API endpoints and constants
│   ├── error/                 # Error handling (Failures & Exceptions)
│   └── services/              # Network service
│
├── data/                      # Data layer
│   ├── models/                # Data models (PostModel)
│   ├── datasources/           # Data sources (Remote & Local)
│   │   ├── posts_remote_data_source.dart
│   │   └── posts_local_data_source.dart
│   └── repositories/          # Repository implementation
│       └── posts_repository.dart
│
├── logic/                     # Business Logic (BLoC)
│   ├── post_list/             # Post List BLoC
│   │   ├── post_list_bloc.dart
│   │   ├── post_list_event.dart
│   │   └── post_list_state.dart
│   └── post_detail/           # Post Detail BLoC
│       ├── post_detail_bloc.dart
│       ├── post_detail_event.dart
│       └── post_detail_state.dart
│
├── presentation/              # UI layer
│   ├── screens/               # App screens
│   │   ├── post_list_screen.dart
│   │   └── post_detail_screen.dart
│   └── widgets/               # Reusable widgets
│       └── post_tile.dart
│
└── main.dart                  # App entry point
```

### Architecture Layers Explained

1. **Core Layer**
   - Contains shared utilities, constants, and services
   - Network service handles all HTTP requests
   - Error handling with custom exceptions and failures

2. **Data Layer**
   - **Models**: Data structures (PostModel with Hive annotations)
   - **Data Sources**:
     - Remote: Fetches data from JSONPlaceholder API
     - Local: Manages Hive database operations
   - **Repository**: Implements data fetching strategy (cache-first approach)

3. **Logic Layer (BLoC)**
   - **Events**: User actions (LoadPosts, MarkAsRead, etc.)
   - **States**: UI states (Loading, Loaded, Error)
   - **BLoC**: Business logic that transforms events into states

4. **Presentation Layer**
   - **Screens**: Full-page views
   - **Widgets**: Reusable UI components
   - Consumes BLoC states and dispatches events

## 📚 Libraries Used

| Library | Version | Purpose |
|---------|---------|---------|
| **flutter_bloc** | ^8.1.3 | State management using BLoC pattern |
| **equatable** | ^2.0.5 | Value equality for BLoC states/events |
| **hive** | ^2.2.3 | NoSQL local database for caching |
| **hive_flutter** | ^1.1.0 | Hive integration with Flutter |
| **http** | ^1.1.0 | HTTP client for API requests |
| **dartz** | ^0.10.1 | Functional programming (Either type) |
| **path_provider** | ^2.1.1 | Access device storage paths |
| **hive_generator** | ^2.0.1 | Code generation for Hive adapters |
| **build_runner** | ^2.4.6 | Code generation tool |

## 🎯 State Management - BLoC Pattern

### Why BLoC?

- **Separation of Concerns**: Business logic is completely separated from UI
- **Testability**: Easy to test business logic independently
- **Reusability**: BLoC can be used across multiple widgets
- **Reactive**: UI automatically updates based on state changes
- **Predictability**: Clear flow of events → logic → states

### Data Flow

```
User Action (UI)
    ↓
Event Dispatched
    ↓
BLoC Processes Event
    ↓
New State Emitted
    ↓
UI Rebuilds with New State
```

### Example: Loading Posts

1. User opens app
2. UI dispatches `LoadPostsFromCache` event
3. BLoC fetches cached posts from local storage
4. BLoC emits `PostListLoaded` state with cached posts
5. UI displays posts immediately
6. BLoC automatically fetches fresh data from API in background
7. When API responds, BLoC updates cache and emits new `PostListLoaded` state
8. UI automatically updates with latest data

## 🚀 How to Run

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android Emulator or Physical Device

### Setup Steps

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd knovator_flutter_task
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate Hive adapters**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Build APK

To build a release APK:

```bash
flutter build apk --release
```

The APK will be available at: `build/app/outputs/flutter-apk/app-release.apk`

## 🧪 Testing the App

### Features to Test

1. **Initial Load**
   - App should show loading indicator
   - Posts should appear with yellow background (unread)

2. **Read Status**
   - Tap any post → it opens detail screen
   - Go back → post should now have white background (read)
   - Close and reopen app → read status should persist

3. **Offline Mode**
   - Open app with internet → posts load
   - Turn off internet
   - Close and reopen app → cached posts still visible
   - Try to refresh → error message appears but cached data remains

4. **Pull to Refresh**
   - Pull down on post list → loading indicator
   - Posts refresh with latest data

5. **Error Handling**
   - Turn off internet → open app → meaningful error message
   - Tap retry → attempts to fetch data
   - Error messages are user-friendly

## 📊 Caching Strategy

```
App Launch
    ↓
Load from Cache (Instant) ←────┐
    ↓                          │
Display Cached Posts           │
    ↓                          │
Fetch from API (Background)    │
    ↓                          │
Update Cache ──────────────────┘
    ↓
Update UI
```

Benefits:
- **Fast startup**: Users see content immediately
- **Always fresh**: Background updates ensure latest data
- **Offline support**: App works without internet
- **Read status preservation**: User progress is never lost

## 🎨 UI/UX Highlights

- **Material Design 3**: Modern, clean interface
- **Color Coding**:
  - 🟡 Yellow: Unread posts
  - ⚪ White: Read posts
- **Visual Feedback**:
  - Loading indicators during data fetch
  - Pull-to-refresh animation
  - Smooth navigation transitions
- **Error States**: Friendly error messages with retry options
- **Responsive**: Adapts to different screen sizes

## 📁 Key Files

| File | Purpose |
|------|---------|
| `main.dart` | App entry point, Hive initialization |
| `post_model.dart` | Post data structure with Hive annotations |
| `posts_repository.dart` | Data fetching strategy implementation |
| `post_list_bloc.dart` | Post list business logic |
| `post_list_screen.dart` | Main screen displaying posts |
| `post_detail_screen.dart` | Detailed view of a post |
| `network_service.dart` | HTTP request handler |

## 🔍 Code Quality

- ✅ Clean, modular, and maintainable code
- ✅ Proper error handling throughout the app
- ✅ Comments on complex logic
- ✅ Consistent naming conventions
- ✅ Separation of concerns
- ✅ Reusable components
- ✅ Type safety with Dart

## 📝 Evaluation Criteria Coverage

| Criteria | Weight | Implementation |
|----------|--------|----------------|
| Core Logic + Structure | 25% | Clean Architecture with clear layers |
| State Management | 25% | BLoC pattern with proper events/states |
| API + Async Handling | 15% | Proper async/await, error handling |
| Local Storage | 20% | Hive with caching and read status |
| UI/UX Polish | 15% | Clean, intuitive interface |
| Error/Loading UI | 5% | Meaningful messages, loading states |

## 🐛 Troubleshooting

### Issue: Hive adapter not found
**Solution**: Run code generation:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: API not loading
**Solution**: 
- Check internet connection
- Verify API endpoint is accessible
- Check app permissions for internet access

### Issue: Read status not persisting
**Solution**: 
- Ensure Hive is properly initialized
- Check storage permissions on device
- Clear app data and try again

## 📞 Contact

For any questions or issues, please contact [Your Name/Email]

## 📄 License

This project is created as part of a technical assessment for Knovator Technologies.

---

**Built with ❤️ using Flutter & BLoC**
