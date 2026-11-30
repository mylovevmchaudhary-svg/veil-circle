# VeilCircle — Mystery Reveal Circle & Vertical Reels

**VeilCircle** ek Instagram + Snapchat inspired Flutter social media app hai — lekin ek unique twist ke saath: **Mystery Reveal Circle**.

## What Makes VeilCircle Different?
1. **Blurred Mystery Snaps & Anonymous Confessions**:
   - Snaps aur confessions pehle **Frosted Blur / Neon Pixel / Noir Shadow / Confession Mask** ke peeche hidden rehte hain.
   - Unlock karne ke 3 tarike:
     - **Guess the Clue**: Multiple-choice hint solve karein (+35 Aura).
     - **Mutual Reactions**: Jab circle friends react karke threshold complete karte hain tab sabke liye unlock hota hai (+25 Aura).
     - **Tap to Unveil**: Close circle direct reveal.
2. **Close Circle Rings & Daily Streak Flames**:
   - Top horizontal story rings, active streak flames (`🔥`), aur full-screen Snapchat-style **Story Veil Viewer**.
3. **Vertical Reels with Mystery Spoiler Mode**:
   - Full-screen vertical `PageView` Reels feed, double-tap heart burst, comments sheet, aur **Mystery Spoiler Veil** toggle jisse punchline tap par reveal hoti hai.
4. **Whisper Rooms (Masked Chat)**:
   - Close circle chat rooms jahan **Masked Whispers** tap karne par reveal hote hain.
5. **Instant Demo Mode + Supabase Cloud Ready**:
   - Pehle click par rich offline Demo Mode (`SharedPreferences` persistence) ke saath chalta hai.
   - Real backend ke liye `supabase_schema.sql` execute karke app ke inside Supabase Project URL & Anon Key paste karein (ya `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...` pass karein).

## Project Architecture
- `lib/core/` — App config, Obsidian Dark + Neon Aurora theme, formatters
- `lib/domain/` — `UserProfile`, `MysteryDrop`, `ReelItem`, `CircleThread`, `AppSnapshot`
- `lib/data/` — `SharedPreferencesStorageService`, `DemoSeedFactory`, `SupabaseSocialBackendService`, `SocialRepository`
- `lib/ui/` — MVVM views & ViewModels (`auth`, `mystery_feed`, `reels`, `create_drop`, `circles`, `profile`)
- `test/` — Domain unit tests, Repository tests, aur end-to-end Widget tests
- `supabase_schema.sql` — Complete PostgreSQL schema, triggers, RLS policies & storage bucket
- `.github/workflows/build_apk.yml` — Automated `flutter analyze`, `flutter test`, & Release APK CI build

## Running & Building APK
- Local Flutter SDK installed ho to:
  ```bash
  flutter pub get
  flutter analyze --no-fatal-infos --fatal-warnings
  flutter test
  flutter run
  ```
- Bina local Flutter SDK ke APK banane ke liye `build_apk_github.bat` chalayein ya GitHub par push karein — `.github/workflows/build_apk.yml` bina GitHub Actions storage use kiye seedha repo ke **Releases** section mein `VeilCircle_App.apk` publish kar dega.
