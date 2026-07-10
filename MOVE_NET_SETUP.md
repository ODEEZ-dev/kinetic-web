# HoopKernel - MoveNet Model Setup & Gym Lighting Validation

## 📦 MoveNet Model Installation

### Option 1: Pre-converted CoreML Models (Recommended)

Download pre-converted `.mlmodelc` or `.mlmodel` files:

| Model | Size | Accuracy | Speed | Download |
|-------|------|----------|-------|----------|
| **MoveNet Thunder** | ~25 MB | **Best** | ~25-35 FPS | [likedan/Awesome-CoreML-Models](https://github.com/likedan/Awesome-CoreML-Models/tree/master/pose_estimation) |
| **MoveNet Lightning** | ~12 MB | Good | **~45-60 FPS** | [likedan/Awesome-CoreML-Models](https://github.com/likedan/Awesome-CoreML-Models/tree/master/pose_estimation) |

**Steps:**
1. Clone or download from: `https://github.com/likedan/Awesome-CoreML-Models`
2. Navigate to `pose_estimation/` folder
3. Copy `MoveNet_Thunder.mlmodelc` (or `.mlmodel`) to `HoopKernel/HoopKernel/Resources/`
4. Add to Xcode: Target → Build Phases → Copy Bundle Resources → Add `MoveNet_Thunder.mlmodelc`

### Option 2: Convert from TensorFlow Hub (If Pre-converted Fails)

```bash
# 1. Install dependencies
pip install coremltools==7.2 tensorflow==2.10 tensorflow_hub

# 2. Run conversion script
python convert_movenet.py
```

**`convert_movenet.py`:**
```python
import tensorflow as tf
import tensorflow_hub as hub
import coremltools as ct
import numpy as np

# Load MoveNet Thunder from TF Hub
model = hub.load("https://tfhub.dev/google/movenet/singlepose/thunder/4")
movenet = model.signatures['serving_default']

# Convert to CoreML
input_spec = ct.TensorType(shape=(1, 256, 256, 3), name="input")
coreml_model = ct.convert(
    movenet,
    inputs=[input_spec],
    compute_units=ct.ComputeUnit.ALL,  # Neural Engine + GPU + CPU
    minimum_deployment_target=ct.target.iOS16
)

# Save
coreml_model.save("MoveNet_Thunder.mlmodel")
print("✅ Saved MoveNet_Thunder.mlmodel")
```

---

## 🔬 Gym Lighting Validation Protocol (Run Monday 9am)

### Equipment Needed
- 3 iPhones: iPhone 13, 14, 15 (or whatever you have)
- Tripod / stable mount
- 3 courts: Varsity (bright), Practice (medium), Rec (dim)
- Athlete to perform drills

### Test Script (`GymLightingTest.swift`)

```swift
// Run this as a standalone test app or in HoopKernel debug build
import Vision
import CoreML
import AVFoundation

struct GymLightingTest {
    static func run() async {
        let courts = [
            ("Varsity", "bright_gym"),
            ("Practice", "medium_gym"), 
            ("Rec", "dim_gym")
        ]
        
        for (name, _) in courts {
            print("\n=== Testing \(name) Court ===")
            
            // 1. Capture 30s of each drill
            let drills = ["free_throw", "catch_shoot_3", "dribble_combo"]
            
            for drill in drills {
                let result = await testDrill(drill, court: name)
                print("\(drill): \(result)")
            }
        }
    }
    
    static func testDrill(_ drill: String, court: String) async -> String {
        // Record 30 seconds at 30 FPS = 900 frames
        // Process each frame with Vision + MoveNet + MediaPipe
        // Log metrics
        
        var frameCount = 0
        var totalVisibleJoints = 0
        var totalFPS = 0.0
        var totalLatency = 0.0
        var jitterSamples: [Double] = []
        
        // Simulated processing loop
        for frame in 0..<900 {
            let start = CFAbsoluteTimeGetCurrent()
            
            // ... run pose detection ...
            
            let latency = CFAbsoluteTimeGetCurrent() - start
            totalLatency += latency
            totalFPS += 1.0 / max(latency, 0.001)
            
            // Count visible joints (confidence > 0.3)
            let visibleJoints = countVisibleJoints(frame)
            totalVisibleJoints += visibleJoints
            
            // Jitter: std dev of elbow angle over 10 frames
            if frame % 10 == 0 {
                jitterSamples.append(measureElbowJitter())
            }
            
            frameCount += 1
        }
        
        let avgVisible = Double(totalVisibleJoints) / Double(frameCount * 19) * 100
        let avgFPS = totalFPS / Double(frameCount)
        let avgLatency = totalLatency / Double(frameCount) * 1000
        let jitter = jitterSamples.standardDeviation()
        
        let passed = avgVisible >= 85 && avgFPS >= 25 && avgLatency <= 80 && jitter <= 3.0
        
        return String(format: """
            Visible: %.1f%% | FPS: %.1f | Latency: %.0fms | Jitter: %.1f° | %@
            """, avgVisible, avgFPS, avgLatency, jitter, passed ? "✅ PASS" : "❌ FAIL")
    }
}
```

### Pass/Fail Criteria (All Must Pass)

| Metric | Threshold | Why |
|--------|-----------|-----|
| **Mean Joint Visibility** | ≥85% (16/19 joints) | Need elbow, wrist, knee, ankle for cues |
| **Critical Joints Visible** | ≥90% (elbow, wrist, knee, ankle) | These drive all cues |
| **Sustained FPS** | ≥25 FPS | Smooth overlay, real-time feel |
| **Latency (capture→keypoints)** | ≤80ms | Imperceptible delay |
| **Angle Jitter (static pose)** | ≤3° std dev | Stable cues, no flicker |

### Decision Matrix

| Result | Action |
|--------|--------|
| Vision passes all courts | **Ship Vision only** — zero deps, smallest binary |
| Vision fails dim court, MediaPipe passes | **Ship MediaPipe** — accept +18MB binary |
| Both fail dim court | **Require external light** — add "Brighten gym" UI + phone flash toggle |
| MoveNet conversion fails | **Use Vision + MediaPipe fallback** — skip MoveNet |

---

## 📱 Monday 9am Checklist

```bash
# 1. Create Xcode project
cd ~/HoopKernel
xcodebuild -create-project HoopKernel -target HoopKernel -platform iOS -language Swift

# 2. Add Package.swift dependencies (swift-collections, RevenueCat)
# 3. Download MoveNet_Thunder.mlmodelc from likedan repo
# 4. Drag into HoopKernel/Resources/ in Xcode
# 5. Add to Copy Bundle Resources build phase

# 6. Run gym lighting test
# Build and run GymLightingTest target on 3 phones at 3 courts
# Log results to shared spreadsheet

# 7. Decision by 5pm:
#    - Vision only? → Delete MoveNet code, ship Vision
#    - MediaPipe needed? → Add MediaPipe SPM, implement fallback
#    - Light required? → Add flashlight toggle + "Brighten gym" coach UI
```

---

## 🎯 MoveNet vs Vision vs MediaPipe Quick Comparison

| Factor | Vision (Apple) | MoveNet Thunder | MediaPipe |
|--------|---------------|-----------------|-----------|
| **Keypoints** | 19 | 17 | 33 |
| **Fingertips** | ❌ | ❌ | ✅ |
| **3D Pose (iOS 17+)** | ✅ | ❌ | ❌ |
| **Binary Size** | 0 MB | +25 MB | +18 MB |
| **Gym Lighting** | Good ≥300 lux | Good ≥200 lux | **Best ≥100 lux** |
| **Dependencies** | System | CoreML model | Google SPM |
| **Maintenance** | Apple | You (conversion) | Google |
| **Privacy** | On-device | On-device | On-device |

**Recommendation:** Start with Vision. If dim court fails, add MediaPipe. MoveNet is backup if MediaPipe rejected by App Store.