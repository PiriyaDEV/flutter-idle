# 🎤 T-POP IDLE: Idol Agency

A Thai idol management idle game built in Flutter.

## 📱 Features

- **Agency Setup** — Name your agency, choose a group concept (Cute / Hip-Hop / Traditional Fusion / Street / Ballad), set group size (3–6 members), and choose gender mix
- **Audition System** — Browse trainees with unique stats (Vocal, Dance, Charm) and prices — hire who fits your budget and vision
- **Training System** — Train each idol in Vocal, Dance, or Charm with real timers (30 min each, runs offline-style)
- **Content Production** — Post on social, release songs, shoot MVs, hold mini-concerts & university festivals
- **Idle Fan Income** — Fans passively generate income every second: Casual → Hardcore → Fan Club
- **Trend System** — Every 5 minutes a new trending concept boosts matching content rewards (1.5–2x)
- **Viral Events** — Random 5% chance of a viral moment for a huge fan spike
- **Upgrade System** — Upgrade your studio, social manager, merch store, and fan club for compounding bonuses
- **Milestone Tracking** — Progress from 100 to 100K fans with unlockable rewards
- **Stage Progression** — Small Studio → RCA Studio → Bangkok Arena based on songs released

## 🚀 Setup

### Prerequisites
- Flutter SDK ≥ 3.0.0
- Dart ≥ 3.0.0

### Install & Run

```bash
cd tpop_idle
flutter pub get
flutter run
```

### Build APK (Android)
```bash
flutter build apk --release
```

### Build for iOS
```bash
flutter build ios --release
```

## 🗂 Project Structure

```
lib/
├── main.dart                    # App entry + splash screen
├── models/
│   └── idol.dart               # All game data models
├── services/
│   └── game_state.dart         # Game logic & state management
├── screens/
│   ├── setup_screen.dart       # Agency/group creation wizard
│   ├── audition_screen.dart    # Hire trainees
│   ├── main_game_screen.dart   # Main shell with tabs
│   └── tabs/
│       ├── agency_tab.dart     # Overview + fan stats
│       ├── content_tab.dart    # Content production
│       ├── idol_tab.dart       # Member training
│       └── upgrade_tab.dart    # Upgrades + venue progression
└── utils/
    └── theme.dart              # Colors, fonts, theme
```

## 🎮 How to Play

1. **Setup** — Name your agency, pick a concept, choose group size
2. **Audition** — Hire at least 1 trainee (you start with ฿5,000)
3. **Produce Content** — Tap "Post Social Media" to get your first fans
4. **Train** — Send members to train Vocal/Dance/Charm while you earn idle income
5. **Upgrade** — Reinvest money into studio upgrades for compounding income
6. **Release Songs** — Unlock higher-tier venues and hit milestones
7. **Ride Trends** — Watch for trending concepts and match content to them for 2x fans!

## 🇹🇭 Thai Flavor

- Thai names (เฟิน, มิ้นท์, พลอย, ไบร์ท, วิน, กัลฟ์...)
- Baht (฿) currency
- Thai locations: Small Studio → RCA → Bangkok Arena
- Events: Mall showcases, University festivals
- Concepts: Cute Thai school, Traditional Fusion, Street Bangkok

## 📦 Dependencies

- `provider` — State management
- `google_fonts` — Poppins + Noto Sans Thai
- `flutter_animate` — Smooth enter animations
- `percent_indicator` — Training/cooldown bars
- `shared_preferences` — Save game (ready to integrate)
- `animated_text_kit` — Text animations

---

Made with ❤️ for T-POP fans everywhere 🇹🇭✨
