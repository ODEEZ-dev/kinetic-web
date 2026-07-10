# Kinetic — Universal Biomechanics Engine for iOS

> **Real-time form cues from your iPhone camera**  
> *\"Your right elbow flared 12° — tuck it.\"*

---

## 🎯 What It Does

Kinetic uses on-device pose estimation (Apple Vision + optional MoveNet) to analyze **any sport drill** and speak real-time form corrections:

| Sport | Example Drills | Key Joints Tracked |
|-------|---------------|-------------------|
| **Basketball** | Free Throw, Catch-and-Shoot 3PT, 2-Ball Dribble | Elbow, Knee, Wrist, Hip, Shoulder |
| **Baseball/Softball** | Fastball Pitching, Batting Swing | Shoulder, Elbow, Hip, Knee, Wrist |
| **Tennis** | Flat Serve, Forehand Topspin | Elbow, Shoulder, Hip, Knee, Wrist |
| **Golf** | Driver Swing | Hip, Knee, Elbow, Shoulder, Wrist |
| **Soccer** | Penalty Kick | Hip, Knee, Ankle |
| **Football** | QB Throwing Motion | Elbow, Shoulder, Hip, Wrist |
| **Volleyball** | Spike Approach | Knee, Hip, Elbow, Shoulder, Wrist |
| **Track & Field** | Block Start | Knee, Hip |
| **Swimming** | Freestyle Stroke | Shoulder, Elbow |
| **Weightlifting** | Snatch | Hip, Knee, Shoulder, Elbow |
| **Yoga** | Warrior II | Hip, Knee, Shoulder |
| **Martial Arts** | Roundhouse Kick | Hip, Knee, Ankle |

**Output:** Spoken cues + visual skeleton overlay + session history + CSV export.

---

## 🏗 Multi-Sport Architecture

```
Kinetic/
├── Models/
│   ├── Sport.swift              # 13 sports + 70+ drill templates
│   ├── SharedTypes.swift        # JointName, Handedness, DrillPhase, DeviationReport, Session
│   ├── DrillSpec.swift          # Individual drill with angle specs
│   ├── DrillSession.swift       # @Observable active session
│   ├── Session.swift            # SwiftData persistence
│   └── DeviationReport.swift    # Codable cue reports
├── Vision/
│   ├── PoseService.swift        # Vision + CoreML (MoveNet) fusion
│   └── AngleCalculator.swift    # Joint angles + deviation reports
├── UI/
│   ├── ContentView.swift        # Sport → Drill picker + history
│   ├── CameraView.swift         # Camera + pose overlay + cues
│   └── SessionResultsView.swift # Charts + export + 👍/👎 voting
├── KineticApp.swift             # RevenueCat + SwiftData setup
├── Package.swift                # Dependencies
├── MOVE_NET_SETUP.md            # Model download + gym lighting test
└── COACH_ONBOARDING.md          # Coach outreach + TestFlight onboarding
```

---

## 🚀 Quick Start

### Prerequisites
- Xcode 15+, iOS 17 target
- iPhone 12+ (Neural Engine required)
- Apple Developer account (TestFlight)

### 1. Clone & Open
```bash
cd Kinetic
open Package.swift  # Resolves SPM deps
```

### 2. Add MoveNet Model (Required for Best Accuracy)
```bash
# Download pre-converted model from:
# https://github.com/likedan/Awesome-CoreML-Models/tree/master/pose_estimation

# Copy to Xcode:
# Kinetic/Kinetic/Resources/MoveNet_Thunder.mlmodelc
# Target → Build Phases → Copy Bundle Resources → Add MoveNet_Thunder.mlmodelc
```

**Without MoveNet:** Falls back to Apple Vision (19 keypoints, no fingertips). Works for all drills.

### 3. Configure RevenueCat (For $19/mo Pro)
```swift
// KineticApp.swift
Purchases.configure(withAPIKey: "YOUR_REVENUECAT_API_KEY")
```

### 4. Run Lighting Validation (Monday 9am)
```bash
# Build test target on 3 iPhones
# Test at 3 courts: Varsity (bright), Practice (medium), Rec (dim)
# Pass criteria: ≥85% joint visibility, ≥25 FPS, ≤80ms latency, ≤3° jitter
```

See `MOVE_NET_SETUP.md` for full protocol.

---

## 📱 User Flow

```
1. Open app → Pick SPORT (13 options)
2. Pick DRILL (2-5 per sport)
3. Select handedness (Right/Left)
4. Prop phone at 10ft, 45° angle on tripod/bench
5. Tap "Start" → 3-sec countdown
6. Perform drill → Hear cues: "Your right elbow flared 12° — tuck it"
7. Tap "End" → Vote 👍/👎 on each cue
8. History tab → All sessions saved → Export CSV
```

---

## 🧪 Beta Testing Plan (Weeks 1-2)

| Metric | Target | Measurement |
|--------|--------|-------------|
| **Sports tested** | 3+ | Basketball, Baseball, Tennis minimum |
| **Coaches onboarded** | 3 per sport | Signed up + TestFlight sent |
| **Athletes active** | 10+ per sport | ≥1 session in last 7 days |
| **Sessions/athlete** | 5+ | Total sessions / active athletes |
| **D7 Retention** | ≥40% | Athletes with session Day 1 & Day 7 |
| **Cue 👍 Rate** | ≥70% | Helpful votes / total votes |
| **Crash-free** | 99.9% | TestFlight crash reports |

**Green Light for Week 3 (Pro Overlay):** All targets hit + ≥50 unique sessions per sport.

See `COACH_ONBOARDING.md` for outreach scripts, Loom template, and check-in cadence.

---

## 💰 Monetization

| Tier | Price | Gate |
|------|-------|------|
| **Free** | $0 | 3 drills per sport, basic cues, session history |
| **Pro** | $19/mo | All drills, Pro Overlay (side-by-side pro comparison), unlimited exports, coach dashboard |

**Revenue unlock:** 1,000 WAU + D30 ≥25% + Helpful ≥70%

---

## 🔬 Technical Decisions

| Choice | Rationale |
|--------|-----------|
| **Vision + MoveNet fusion** | Vision = 0 deps, 19 pts, 3D in iOS 17+. MoveNet = better low-light. |
| **CoreML on Neural Engine** | 30-60 FPS, zero cloud, privacy-first. |
| **SwiftData + @Observable** | Native persistence + reactive UI, no Combine boilerplate. |
| **RevenueCat** | 5-min subscription setup, handles receipts/restores. |
| **CSV export** | Coaches love spreadsheets. No backend needed. |
| **Sport-specific angle specs** | Each drill defines exact joint angles per phase — extensible to any sport. |

---

## 📦 Dependencies

```swift
// Package.swift
dependencies: [
    .package(url: "https://github.com/apple/swift-collections.git", from: "1.0.0"),
    .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "5.0.0")
]
```

---

## 📁 File Tree

```
Kinetic/
├── Package.swift
├── KineticApp.swift
├── MOVE_NET_SETUP.md
├── COACH_ONBOARDING.md
├── Models/
│   ├── Sport.swift              # 13 sports, 70+ drill templates
│   ├── SharedTypes.swift        # Core types
│   ├── DrillSpec.swift          # Individual drill specs
│   ├── DrillSession.swift       # Active session
│   ├── Session.swift            # SwiftData persistence
│   └── DeviationReport.swift    # Cue reports
├── Vision/
│   ├── PoseService.swift        # Vision + MoveNet fusion
│   └── AngleCalculator.swift    # Joint math
├── UI/
│   ├── ContentView.swift        # Sport/Drill picker + history
│   ├── CameraView.swift         # Camera + overlay + cues
│   └── SessionResultsView.swift # Charts + export + voting
└── Resources/
     └── MoveNet_Thunder.mlmodelc  (add manually)
```

---

## 🛠 Development Commands

```bash
# Build for device
xcodebuild -scheme Kinetic -configuration Release \
  -destination 'generic/platform=iOS' build

# Archive for TestFlight
xcodebuild -scheme Kinetic -configuration Release \
  -archivePath build/Kinetic.xcarchive archive

# Upload to TestFlight
xcrun altool --upload-app -f build/Kinetic.xcarchive \
  -t ios -u YOUR_APPLE_ID -p APP_SPECIFIC_PASSWORD
```

---

## 🎯 Monday 9am Action Items

- [ ] `xcodebuild -create-project Kinetic` → open in Xcode
- [ ] Download `MoveNet_Thunder.mlmodelc` from likedan repo → add to Resources
- [ ] Add to Copy Bundle Resources build phase
- [ ] Run on 3 iPhones at 3 courts → log results in spreadsheet
- [ ] Decision by 5pm: Vision only / MediaPipe fallback / Light required
- [ ] Text 10 coaches by noon using `COACH_ONBOARDING.md` script
- [ ] First "YES" → send TestFlight link + Loom → onboard 5 athletes per sport

---

## 📄 License

MIT — Build something great.

---

**Questions?** Text the founder: [your number]