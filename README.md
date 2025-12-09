# SongBook

A modern iOS app for managing your song collection with lyrics, built with SwiftUI and following clean architecture principles.

## Features

- 📚 **Song Library Management** - Create, edit, view, and delete songs with lyrics
- 🎵 **Metal Songs Collection** - Preloaded with 10 classic metal songs
- 👤 **User Profile** - Manage user information
- 📱 **Responsive UI** - Adaptive sidebar navigation for iPad and iPhone
- 🔄 **Pull to Refresh** - Update song list with a simple pull gesture
- 👆 **Swipe Actions** - Quick access to edit and delete functions
- 💾 **Offline Storage** - All data persisted locally with CoreData

## Architecture

This project uses a modern, clean architecture approach:

### No ViewModels - Direct Model Usage
- Models are `@Observable` classes used directly in views
- Eliminates unnecessary ViewModel layer
- Views remain simple and focused on UI

### Dependency Injection via Environment
- No singletons - all services use constructor injection
- Dependencies injected through SwiftUI's `Environment` system
- Easy to test and swap implementations

### Layer Structure

```
┌─────────────────────────────────────────┐
│           UI Layer (SwiftUI)            │
│  Views use @Environment for services    │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│      Domain Layer (@Observable)         │
│    Song, User - Observable Models       │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│        Service Layer (Managers)         │
│  SongbookManager, UserManager, etc.     │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│    Data Layer (CoreData + API)          │
│  DataModels (Codable) ↔ Entities        │
└─────────────────────────────────────────┘
```

## Project Structure

```
SongBook/
├── Features/                    # Feature modules
│   ├── Main/                   # Sidebar navigation
│   │   └── MainView.swift
│   ├── SongList/               # Song list with CRUD
│   │   └── SongListContentView.swift
│   ├── SongDetail/             # Song detail view
│   │   └── SongDetailView.swift
│   ├── SongEditor/             # Create/Edit songs
│   │   └── SongEditorView.swift
│   └── UserProfile/            # User settings
│       └── UserProfileView.swift
│
├── Models/                      # Domain models (@Observable)
│   ├── Song.swift              # Observable Song model
│   ├── User.swift              # Observable User model
│   └── SongBook.xcdatamodeld/  # CoreData schema
│
├── DataModels/                  # API response models
│   ├── SongDataModel.swift     # Codable for API/JSON
│   └── UserDataModel.swift
│
├── Services/                    # Business logic
│   ├── CoreDataManager.swift   # CoreData stack
│   ├── SongbookManager.swift   # Song CRUD + mapping
│   ├── UserManager.swift       # User management
│   ├── APIService.swift        # API/JSON loading
│   └── DependencyContainer.swift # Environment setup
│
└── Resources/
    ├── Assets.xcassets
    └── mock_songs.json         # 10 metal songs
```

## Technologies

- **Swift 6+**
- **SwiftUI** - Declarative UI framework
- **Observation Framework** - Modern state management with `@Observable`
- **CoreData** - Local data persistence
- **NavigationSplitView** - Adaptive sidebar navigation
- **Dependency Injection** - Via SwiftUI Environment

## Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd SongBook
   ```

2. **Open in Xcode**
   ```bash
   open SongBook.xcodeproj
   ```

3. **Run the app**
   - Select a simulator or device
   - Press `Cmd + R` to build and run
   - Mock data will load automatically on first launch

## Key Design Decisions

### 1. Observable Models Instead of ViewModels
Traditional MVVM uses ViewModels as intermediaries:
```swift
// Traditional MVVM ❌
View → ViewModel → Model
```

Our approach uses models directly:
```swift
// Our approach ✅
View → @Observable Model
```

**Benefits:**
- Less boilerplate code
- Simpler data flow
- Models contain business logic
- Views stay focused on UI

### 2. Dependency Injection via Environment
Instead of singletons:
```swift
// Old way ❌
SongbookManager.shared.fetchSongs()
```

We use Environment:
```swift
// Our way ✅
@Environment(\.songbookManager) var songbookManager
songbookManager.fetchSongs()
```

**Benefits:**
- No global state
- Easy to test with mocks
- Clear dependency graph
- Proper lifecycle management

### 3. Error Handling with Throws
Services throw errors instead of returning optionals:
```swift
// Returns errors properly ✅
try songbookManager.saveSong(...)
```

**Benefits:**
- UI can show specific error messages
- Errors propagate correctly
- Better debugging experience

### 4. Three-Layer Data Architecture

**DataModel (Codable)** → **CoreData Entity** → **Domain Model (@Observable)**

- **DataModel**: JSON/API responses
- **Entity**: Database persistence
- **Domain Model**: Used in UI with reactive updates

## Data Flow

### Creating a Song
```
User Input (View)
    ↓
SongbookManager.saveSong()
    ↓
Create/Update CoreData Entity
    ↓
Map to Observable Domain Model
    ↓
SwiftUI automatically updates UI
```

### Loading Mock Data
```
App Launch
    ↓
Check if database empty
    ↓
Load mock_songs.json
    ↓
Parse JSON → DataModel
    ↓
Convert to CoreData Entities
    ↓
Map to Domain Models
    ↓
Display in UI
```

## Testing

The architecture supports easy testing:

```swift
// Mock dependencies
let mockCoreData = CoreDataManager()
let mockAPI = MockAPIService()
let manager = SongbookManager(
    coreDataManager: mockCoreData,
    apiService: mockAPI
)

// Test without real dependencies
try manager.saveSong(...)
```
