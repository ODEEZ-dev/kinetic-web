// UI/CameraView.swift
import SwiftUI
import AVFoundation
import Vision
import Combine

/// Main camera view for recording drill sessions
struct CameraView: View {
    @StateObject private var cameraManager = CameraManager()
    @StateObject private var poseService = PoseService.shared
    @ObservedObject var session: DrillSession
    let drill: DrillSpec
    let handedness: Handedness
    let onComplete: (DrillSession) -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var currentPhaseIndex = 0
    @State private var phaseTimer: Timer?
    @State private var timeRemaining = 0
    @State private var lastReports: [DeviationReport] = []
    @State private var showResults = false
    @State private var isCountdown = false
    @State private var countdownValue = 3
    
    private var currentPhase: DrillPhase {
        guard currentPhaseIndex < drill.phases.count else { return drill.phases.last! }
        return drill.phases[currentPhaseIndex]
    }
    
    var body: some View {
        ZStack {
            // Camera preview
            CameraPreview(session: cameraManager.session)
                .ignoresSafeArea()
                .onAppear { cameraManager.start() }
                .onDisappear { cameraManager.stop() }
            
            // Pose skeleton overlay
            if let overlay = cameraManager.poseOverlay {
                PoseOverlayView(keypoints: overlay.keypoints, imageSize: overlay.imageSize)
                    .ignoresSafeArea()
            }
            
            // Phase guidance overlay
            if isCountdown {
                CountdownView(value: countdownValue)
            } else if session.isRecording {
                PhaseGuidanceView(phase: currentPhase, drill: drill)
            }
            
            // UI Overlay
            VStack {
                // Top bar
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(drill.displayName)
                            .font(.headline)
                            .foregroundStyle(.white)
                        if session.isRecording {
                            Text("Phase: \(currentPhase.displayName)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    Spacer()
                    if session.isRecording {
                        Text(timeString(timeRemaining))
                            .font(.system(.title, design: .monospaced))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(.black.opacity(0.5), in: Capsule())
                    }
                }
                .padding()
                
                Spacer()
                
                // Cue cards
                if !lastReports.isEmpty && session.isRecording {
                    VStack(spacing: 8) {
                        ForEach(lastReports.prefix(2)) { report in
                            CueCard(report: report)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 120)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Controls
                HStack(spacing: 24) {
                    if !session.isRecording && !isCountdown {
                        Button {
                            startCountdown()
                        } label: {
                            Label("Start", systemImage: "play.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 14)
                                .background(.green, in: Capsule())
                        }
                    } else if session.isRecording {
                        Button {
                            stopSession()
                        } label: {
                            Label("End", systemImage: "stop.fill")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 14)
                                .background(.red, in: Capsule())
                        }
                    } else {
                        Button {
                            cancelCountdown()
                        } label: {
                            Label("Cancel", systemImage: "xmark")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 28)
                                .padding(.vertical, 14)
                                .background(.gray, in: Capsule())
                        }
                    }
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
                .padding(.bottom, 40)
            }
        }
        .onReceive(cameraManager.$poseResult.compactMap { $0 }) { result in
            guard session.isRecording else { return }
            processPoseResult(result)
        }
        .fullScreenCover(isPresented: $showResults) {
            SessionResultsView(session: session, onDismiss: {
                onComplete(session)
                dismiss()
            })
        }
    }
    
    private func startCountdown() {
        isCountdown = true
        countdownValue = 3
        
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            Task { @MainActor in
                if countdownValue > 1 {
                    countdownValue -= 1
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                } else {
                    timer.invalidate()
                    isCountdown = false
                    startSession()
                }
            }
        }.fire()
    }
    
    private func cancelCountdown() {
        isCountdown = false
        countdownValue = 3
    }
    
    private func startSession() {
        session.start()
        currentPhaseIndex = 0
        timeRemaining = phaseDuration(for: drill.phases.first!)
        startPhaseTimer()
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    private func stopSession() {
        session.stop()
        phaseTimer?.invalidate()
        showResults = true
    }
    
    private func processPoseResult(_ result: PoseResult) {
        // Calculate angles for current phase
        let angles = AngleCalculator.calculateAllAngles(
            for: drill,
            keypoints: result.keypoints,
            confidences: result.jointConfidences
        )
        
        // Generate deviation reports for current phase
        let reports = AngleCalculator.generateReports(
            for: drill,
            angles: angles,
            confidences: result.jointConfidences,
            phase: currentPhase,
            handedness: handedness
        )
        
        // Update UI (top 2 most severe)
        lastReports = Array(reports.prefix(2))
        
        // Save to session
        for report in reports {
            session.addReport(report, phase: currentPhase)
        }
    }
    
    private func phaseDuration(for phase: DrillPhase) -> Int {
        let totalPhases = drill.phases.count
        return max(3, drill.durationSeconds / max(1, totalPhases))
    }
    
    private func startPhaseTimer() {
        phaseTimer?.invalidate()
        phaseTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    advancePhase()
                }
            }
        }
    }
    
    private func advancePhase() {
        guard currentPhaseIndex + 1 < drill.phases.count else {
            stopSession()
            return
        }
        
        currentPhaseIndex += 1
        timeRemaining = phaseDuration(for: currentPhase)
        
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
    }
    
    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

/// Countdown overlay
struct CountdownView: View {
    let value: Int
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            Text("\(value)")
                .font(.system(size: 120, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .scaleEffect(value == 0 ? 2 : 1)
                .animation(.easeInOut(duration: 0.5), value: value)
        }
    }
}

/// Phase guidance overlay
struct PhaseGuidanceView: View {
    let phase: DrillPhase
    let drill: DrillSpec
    
    var body: some View {
        VStack {
            Spacer()
            VStack(spacing: 8) {
                Text("\(phase.displayName)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white)
                
                Text(phaseInstruction)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 24)
            .background(.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 16))
            .padding(.bottom, 200)
        }
    }
    
    private var phaseInstruction: String {
        switch phase {
        case .setup: return "Get in your stance. Feet shoulder-width, knees bent, eyes on target."
        case .load: return "Load your body. Coil the hips, drop the hands, feel the tension."
        case .release: return "Explode! Extend through the kinetic chain — hips, torso, arm, wrist."
        case .followThrough: return "Hold the finish. Balance, extension, eyes on target."
        case .recovery: return "Reset. Breathe. Prepare for the next rep."
        }
    }
}

/// Cue card for displaying deviation feedback
struct CueCard: View {
    let report: DeviationReport
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(severityColor)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(report.cue)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                
                Text("\(report.joint.displayName): \(Int(report.actualAngle))° target \(Int(report.expectedAngle))°")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            
            Spacer()
            
            Text("\(Int(abs(report.delta)))°")
                .font(.title3.weight(.bold))
                .foregroundStyle(severityColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var severityColor: Color {
        switch report.severity {
        case .minor: return .yellow
        case .moderate: return .orange
        case .major: return .red
        }
    }
}

/// Camera manager using AVCaptureSession
@MainActor
final class CameraManager: ObservableObject {
    let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let processingQueue = DispatchQueue(label: "pose.processing", qos: .userInitiated)
    private let poseService = PoseService.shared
    
    @Published var poseOverlay: PoseOverlay?
    @Published var poseResult: PoseResult?
    
    private var lastProcessTime = Date.distantPast
    private let processInterval = 1.0 / 30.0  // 30 FPS max
    
    func start() {
        guard session.inputs.isEmpty else { return }
        
        session.beginConfiguration()
        session.sessionPreset = .high
        
        // Camera input
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device) else { return }
        
        if session.canAddInput(input) { session.addInput(input) }
        
        // Video output
        videoOutput.setSampleBufferDelegate(self, queue: processingQueue)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        
        if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
        
        // Orientation
        if let connection = videoOutput.connection(with: .video) {
            connection.videoRotationAngle = 90
        }
        
        session.commitConfiguration()
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
        }
    }
    
    func stop() {
        session.stopRunning()
    }
}

extension CameraManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        // Throttle to 30 FPS
        let now = Date()
        guard now.timeIntervalSince(lastProcessTime) >= 1.0/30.0 else { return }
        lastProcessTime = now
        
        Task { @MainActor in
            do {
                let result = try await poseService.detectPose(from: pixelBuffer, orientation: .right)
                
                let overlay = PoseOverlay(
                    keypoints: result.keypoints,
                    imageSize: result.imageSize
                )
                
                self.poseOverlay = overlay
                self.poseResult = result
            } catch {
                // Silently ignore - pose detection fails frequently
            }
        }
    }
}

/// Data for pose overlay rendering
struct PoseOverlay {
    let keypoints: [JointName: CGPoint]
    let imageSize: CGSize
}

/// Pose skeleton overlay view
struct PoseOverlayView: View {
    let keypoints: [JointName: CGPoint]
    let imageSize: CGSize
    
    private let connections: [(JointName, JointName)] = [
        (.leftShoulder, .rightShoulder),
        (.leftShoulder, .leftElbow), (.leftElbow, .leftWrist),
        (.rightShoulder, .rightElbow), (.rightElbow, .rightWrist),
        (.leftShoulder, .leftHip), (.rightShoulder, .rightHip),
        (.leftHip, .rightHip),
        (.leftHip, .leftKnee), (.leftKnee, .leftAnkle),
        (.rightHip, .rightKnee), (.rightKnee, .rightAnkle)
    ]
    
    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let scaleX = size.width / imageSize.width
                let scaleY = size.height / imageSize.height
                
                // Draw connections
                var path = Path()
                for (start, end) in connections {
                    guard let s = keypoints[start], let e = keypoints[end] else { continue }
                    let sp = CGPoint(x: s.x * scaleX * size.width, y: s.y * scaleY * size.height)
                    let ep = CGPoint(x: e.x * scaleX * size.width, y: e.y * scaleY * size.height)
                    path.move(to: sp)
                    path.addLine(to: ep)
                }
                context.stroke(path, with: .color(.green.opacity(0.8)), lineWidth: 3)
                
                // Draw keypoints
                for (_, point) in keypoints {
                    let p = CGPoint(x: point.x * scaleX * size.width, y: point.y * scaleY * size.height)
                    let rect = CGRect(x: p.x - 6, y: p.y - 6, width: 12, height: 12)
                    context.fill(Path(ellipseIn: rect), with: .color(.green))
                }
            }
        }
    }
}

/// Camera preview using AVCaptureVideoPreviewLayer
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> PreviewView {
        PreviewView(session: session)
    }
    
    func updateUIView(_ uiView: PreviewView, context: Context) {}
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    
    var videoPreviewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    
    init(session: AVCaptureSession) {
        super.init(frame: .zero)
        videoPreviewLayer.session = session
        videoPreviewLayer.videoGravity = .resizeAspectFill
    }
    
    required init?(coder: NSCoder) { fatalError() }
}