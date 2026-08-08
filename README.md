# FitPose

**AI-powered camera exercise coach.** Uses your phone's camera to detect joints in real time, validates your form, counts your reps, and gives instant voice + visual feedback.

A Flutter rewrite of the original desktop FitPose (Python/PyQt5 + MediaPipe), unified into one codebase with Android/iOS as the first target and Web/PC planned next.

> 🧪 **Verified on device** — tested on a Samsung Galaxy (Android 14). Detects poses, counts reps, and saves sessions.

## Features

- 🎥 **Real-time pose detection** via Google ML Kit (`camera` + `google_mlkit_pose_detection`) — front camera, stream mode.
- 🏋️ **10 exercise validators** — Squats, Lunges, Push-ups, Plank (hold), Burpees, Mountain Climbers, Glute Bridges, Jumping Jacks, High Knees, Triceps Dips. Each checks actual joint angles / alignment to grade *your* form.
- 🔁 **Rep counting + form grading** — start→target→start state machine with an accuracy percentage per rep.
- 🔊 **Voice coaching** — spoken feedback on correct/incorrect reps (`flutter_tts`, with a 3-second repeat-message debounce).
- 🗂️ **Session history** — workouts saved locally (Hive), with Daily / Weekly / Monthly progress stats.
- 🏠 **Live dashboard** — real weekly goal progress, today's reps and workout time.
- 📱 **Mobile-first architecture** — a clean `PoseDetector` interface is the seam for future Web (TensorFlow.js) and PC (TFLite) implementations.

## Screens

- **Home** — weekly rep-goal progress, quick actions, today's stats
- **Exercises** — grid of the 10 supported exercises
- **Workout** — camera feed region, live rep/accuracy rings, chat-style form feedback bubble, pause/end controls
- **Summary** — accuracy ring, total/correct reps, duration after each workout
- **History** — Daily/Weekly/Monthly stats, tip banner, correct-vs-missed reps ring

## Tech stack

Flutter · Dart · Riverpod (state) · go_router (navigation)

Camera + ML Kit pose detection · Hive CE (persistence) · flutter_tts (voice) · fl_chart & percent_indicator (UI)

## Getting started

```bash
git clone <your-repo-url>
cd fitpose_flutter
flutter pub get
# Android:      flutter run            (USB debugging / emulator)
# iOS:          open -a Simulator      (then)   flutter run
```

Camera permission is already declared (`CAMERA` on Android, `NSCameraUsageDescription` on iOS); the app prompts on first launch.

**Build system note:** requires an Android SDK and JDK 17. If `JAVA_HOME` is misconfigured, point it at a working JDK 17 before building, e.g.:

```
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-17.0.20.8-hotspot"
```

## Tests

```bash
flutter test   # e.g. rep-counting state machine
flutter analyze
```

## Project structure

Clean-architecture-style split so logic is a drop-in, not a rewrite:

```
lib/
  core/          # theme, colors, spacing, routing, shared math/errors
  data/          # models, repository interfaces, Hive datasource
  domain/        # the brain: PoseDetector, ExerciseRule, RepCounter, VoiceCoach
  presentation/  # screens + widgets + Riverpod providers
  config/        # env/build flags
test/            # unit tests
```

`domain/pose/pose_detector.dart` is the key abstraction: today it ships
`PoseDetectorMobile` (ML Kit) for Android/iOS; Web/desktop implementations plug in later without touching the UI or exercise rules.

## Roadmap

- [x] Structure + design + logic layers
- [x] Camera + pose detection + rep counting (Android/iOS) — **device-verified**
- [ ] Real camera preview on the Workout screen
- [ ] Plank hold-duration clock in the UI
- [ ] Per-device camera-rotation / threshold recalibration pass
- [ ] Web (TensorFlow.js) + desktop (TFLite) implementations

## License

MIT (pending).