# CluedoZ

A minimalist, cross-platform note-taking app for tracking clues in Cluedo (Clue) board games. Built with Flutter and Material Design 3.

[![Flutter](https://img.shields.io/badge/Flutter-3.35.6-02569B?logo=flutter)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Windows-blue)]()

## Features

### 🎯 Core Functionality
- **Interactive Matrix Grid**: Track clues for suspects, weapons, and rooms across multiple players
- **Mark System**: Four-state marking (Unknown, No ✕, Maybe ?, Yes ✓) with color-coded backgrounds
- **Player Management**: Add and remove players dynamically during gameplay
- **Virtual Center Column**: Track shared/elimination clues in a dedicated "Mitte" (Center) column

### 🌍 Bilingual Support
- **English Edition**: Classic Cluedo cards (Miss Scarlett, Colonel Mustard, etc.)
- **German Edition**: Deutsche Cluedo version (Fräulein Gloria, Oberst von Gatow, etc.)
- Seamless switching between editions via dropdown

### 💾 State Management
- **Auto-Save**: Automatic state persistence with 300ms debouncing
- **Import/Export**: JSON-based state transfer via clipboard
- **Session Recovery**: Automatically loads last game state on startup

### 🎨 User Experience
- **Color-Coded Marks**: 
  - Red background for "No" (✕)
  - Amber background for "Maybe" (?)
  - Green background for "Yes" (✓)
- **Tooltips**: Helpful hints on hover/long-press
- **Long-Press Menu**: Quick mark selection without cycling
- **Responsive Layout**: Optimized for mobile (portrait/landscape) and desktop

### 🔍 Advanced Features
- **Filtering**: Show only cards with specific marks (?, ✓, ✕, or all)
- **Category Headers**: Cards organized by Suspects, Weapons, and Rooms
- **Reset Function**: Clear all marks to start a new game
- **Horizontal Scrolling**: Matrix adapts to any number of players

## Screenshots

### Mobile (Portrait)
Compact player management with horizontal chip layout, leaving maximum space for the clue matrix.

### Desktop
Side-by-side layout with player list on the left and full matrix on the right.

## Installation

### Android
Download the latest APK from the [Releases](../../releases) page and install on your Android device.

### Windows
Download the Windows executable from the [Releases](../../releases) page or build from source.

### Build from Source

#### Prerequisites
- Flutter SDK 3.35.6 or higher
- Dart SDK 3.8.1 or higher

#### Steps
```bash
# Clone the repository
git clone https://github.com/yourusername/cluedoz.git
cd cluedoz

# Install dependencies
flutter pub get

# Run on your device
flutter run

# Build for Android
flutter build apk --release

# Build for Windows
flutter build windows --release
```

## Usage

### Starting a New Game
1. Launch CluedoZ
2. Select your edition (English 🇬🇧 or Deutsch 🇩🇪)
3. Add players using the input field
4. Start marking clues by tapping cells

### Marking Clues
- **Tap**: Cycle through marks (✕ → ? → ✓ → blank)
- **Long-press**: Open quick-select menu for direct mark placement

### Managing State
- **Export**: Save your game state to clipboard as JSON
- **Import**: Load a previously saved game from clipboard
- **Reset**: Clear all marks to start fresh

### Filtering
Use the filter dropdown to show only cards with specific marks, making it easier to focus on uncertain clues.

## Technical Details

### Architecture
- **State Management**: Pure Flutter `setState` (no external state management)
- **Persistence**: `shared_preferences` package for local storage
- **Serialization**: Manual JSON encoding/decoding
- **UI Framework**: Material Design 3 with system theme support

### Project Structure
```
lib/
├── main.dart           # App entry point
├── home_screen.dart    # Main UI and logic
├── model.dart          # Data structures (Mark, Player, CardItem)
├── io_simple.dart      # JSON serialization
└── prefs_store.dart    # SharedPreferences wrapper
```

### Supported Platforms
- ✅ Android (API 21+)
- ✅ Windows (10+)
- 🚧 iOS (untested, but should work)
- 🚧 macOS (untested, but should work)
- 🚧 Linux (untested, but should work)
- 🚧 Web (untested, but should work)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

### Development Guidelines
- Follow Flutter/Dart best practices
- Keep the codebase minimal and readable
- Test on both mobile and desktop platforms
- Update README for new features

## License

This project is licensed under the MIT License - see below for details:

```
MIT License

Copyright (c) 2025 CluedoZ Contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Acknowledgments

- Built with [Flutter](https://flutter.dev)
- Inspired by classic Cluedo/Clue detective note-taking sheets
- Material Design 3 theming

## Roadmap

- [ ] iOS/macOS releases
- [ ] Dark theme customization
- [ ] Multiple game sessions
- [ ] Statistics and game history
- [ ] Custom card sets
- [ ] Undo/Redo functionality

---

**Note**: CluedoZ is not affiliated with or endorsed by Hasbro or any official Cluedo/Clue trademark holders. This is a fan-made tool for personal use.
