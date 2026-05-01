# 🎓 Kids Learning Game Builder

A Flutter mobile application that allows parents and teachers to generate **unlimited educational games** and **printable PDF worksheets** for children aged 4–9.

---

## ✨ Features

### 🎮 Interactive Learning Games
- **Math Puzzles** — Addition, subtraction, multiplication
- **Missing Numbers** — Find the hidden value in equations
- **Number Patterns** — Identify what comes next in sequences
- **Logic Games** — Riddles and reasoning challenges
- **Story Math** — Real-world math word problems

### 🖨️ Printable Worksheets
- Generate beautifully formatted PDF worksheets
- Print directly or save as PDF for offline use
- Answer key included at the bottom
- Reduces screen time while keeping kids learning

### 📊 Progress Tracking
- Total games played and daily count
- Average score tracking
- Activity breakdown with visual bars
- 6 unlockable achievements (First Steps, Explorer, Perfect Score, On Fire!, Well Rounded, Champion)

### 🎯 Customization
- **Age selection**: 4–9 years with age-adaptive difficulty
- **3 difficulty levels**: Easy, Medium, Hard
- **5 activity types** with unlimited fresh questions every time
- Personalized with child's name

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK >= 3.10.0
- Dart SDK >= 3.0.0
- Android Studio / VS Code with Flutter extension
- An Android/iOS device or emulator

### Installation

```bash
# 1. Clone or extract the project
cd kids_learning_game_builder

# 2. Install dependencies
flutter pub get

# 3. Run on connected device/emulator
flutter run
```

### Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle (Play Store)
flutter build appbundle --release

# iOS (requires macOS)
flutter build ios --release
```

---

## 📁 Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/
│   └── question_model.dart      # Question & GameResult models
├── providers/
│   ├── app_provider.dart        # Global app state (age, activity, etc.)
│   ├── game_provider.dart       # Gameplay state management
│   └── progress_provider.dart   # History & achievements tracking
├── screens/
│   ├── splash_screen.dart       # Animated splash
│   ├── home_screen.dart         # Home + bottom navigation
│   ├── age_select_screen.dart   # Age picker (4–9)
│   ├── activity_select_screen.dart  # Activity type chooser
│   ├── difficulty_screen.dart   # Easy / Medium / Hard
│   ├── mode_select_screen.dart  # Play vs Worksheet
│   ├── gameplay_screen.dart     # Interactive quiz gameplay
│   ├── results_screen.dart      # Score & results display
│   ├── worksheet_screen.dart    # PDF preview & print
│   ├── progress_screen.dart     # Dashboard & achievements
│   └── settings_screen.dart     # Name, data, about
├── utils/
│   ├── constants.dart           # Colors, gradients, data
│   ├── game_generator.dart      # Question generation engine
│   └── pdf_generator.dart       # PDF worksheet builder
└── widgets/
    ├── gradient_background.dart # Shared gradient wrapper
    ├── stat_card.dart           # Stats display card
    └── action_card.dart         # Home action buttons
```

---

## 📦 Dependencies

| Package             | Purpose                          |
|---------------------|----------------------------------|
| provider            | State management                 |
| pdf                 | PDF document generation          |
| printing            | Print / share PDF documents      |
| shared_preferences  | Persist name & game history      |
| fl_chart            | Charts for progress dashboard    |
| confetti            | Celebration confetti animation   |
| google_fonts        | Nunito font family               |
| intl                | Date formatting                  |

---

## 🎨 Design

- **Colorful & playful** UI with gradient backgrounds
- **Child-friendly** large buttons and emoji icons
- **Smooth animations** on cards, questions, and transitions
- **Confetti celebrations** for streaks and high scores
- **Bottom navigation** for easy parent/child navigation

---

## 📄 License

This project is for educational purposes. Feel free to modify and distribute.
# Kids-learning-app
