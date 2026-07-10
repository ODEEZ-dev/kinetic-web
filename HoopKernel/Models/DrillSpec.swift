// Models/DrillSpec.swift
import Foundation
import SwiftData

/// Handedness for mirroring joint angles
enum Handedness: String, Codable, CaseIterable {
    case right, left
}

/// Drill phase for phase-specific analysis
enum DrillPhase: String, Codable, CaseIterable {
    case setup, load, release, followThrough, recovery
    
    var displayName: String {
        switch self {
        case .setup: return "Setup"
        case .load: return "Load"
        case .release: return "Release"
        case .followThrough: return "Follow-Through"
        case .recovery: return "Recovery"
        }
    }
}

/// Joint names matching Vision framework
enum JointName: String, Codable, CaseIterable {
    case nose, leftEye, rightEye, leftEar, rightEar
    case leftShoulder, rightShoulder
    case leftElbow, rightElbow
    case leftWrist, rightWrist
    case leftHip, rightHip
    case leftKnee, rightKnee
    case leftAnkle, rightAnkle
    
    var displayName: String {
        rawValue
            .replacingOccurrences(of: "([A-Z])", with: " $1", options: .regularExpression)
            .capitalized
    }
    
    /// Mirror joint for left-handed athletes
    var mirrored: JointName {
        switch self {
        case .leftShoulder: return .rightShoulder
        case .rightShoulder: return .leftShoulder
        case .leftElbow: return .rightElbow
        case .rightElbow: return .leftElbow
        case .leftWrist: return .rightWrist
        case .rightWrist: return .leftWrist
        case .leftHip: return .rightHip
        case .rightHip: return .leftHip
        case .leftKnee: return .rightKnee
        case .rightKnee: return .leftKnee
        case .leftAnkle: return .rightAnkle
        case .rightAnkle: return .leftAnkle
        default: return self
        }
    }
}

/// Specification for a single joint angle in a drill
struct JointAngleSpec: Codable {
    let joint: JointName
    let expectedAngle: Double
    let tolerance: Double
    let phase: DrillPhase
    let cueTemplate: String  // e.g., "tuck {joint} {delta}°"
    let severityThresholds: (minor: Double, moderate: Double, major: Double)
    
    init(joint: JointName, expectedAngle: Double, tolerance: Double, phase: DrillPhase, cueTemplate: String, severityThresholds: (Double, Double, Double) = (5, 10, 20)) {
        self.joint = joint
        self.expectedAngle = expectedAngle
        self.tolerance = tolerance
        self.phase = phase
        self.cueTemplate = cueTemplate
        self.severityThresholds = severityThresholds
    }
    
    /// Generate cue text for actual angle
    func cue(for actualAngle: Double) -> String {
        let delta = actualAngle - expectedAngle
        let absDelta = Int(abs(delta).rounded())
        let direction = delta > 0 ? "more" : "less"
        let jointName = joint.displayName.lowercased()
        
        return cueTemplate
            .replacingOccurrences(of: "{joint}", with: jointName)
            .replacingOccurrences(of: "{delta}", with: "\(absDelta)")
            .replacingOccurrences(of: "{direction}", with: direction)
    }
    
    /// Check if angle is within tolerance
    func isWithinTolerance(_ angle: Double) -> Bool {
        abs(angle - expectedAngle) <= tolerance
    }
}

/// Complete drill specification
@Model
final class DrillSpec: Identifiable, Codable {
    @Attribute(.unique) var id: String
    var name: String
    var displayName: String
    var description: String
    var durationSeconds: Int
    var jointSpecs: [JointAngleSpec]
    var phases: [DrillPhase]
    var requiresTwoBalls: Bool
    var videoReferenceURL: String?  // Pro overlay reference
    var isActive: Bool
    var sortOrder: Int
    
    init(id: String, name: String, displayName: String, description: String, durationSeconds: Int, jointSpecs: [JointAngleSpec], phases: [DrillPhase], requiresTwoBalls: Bool = false, videoReferenceURL: String? = nil, isActive: Bool = true, sortOrder: Int = 0) {
        self.id = id
        self.name = name
        self.displayName = displayName
        self.description = description
        self.durationSeconds = durationSeconds
        self.jointSpecs = jointSpecs
        self.phases = phases
        self.requiresTwoBalls = requiresTwoBalls
        self.videoReferenceURL = videoReferenceURL
        self.isActive = isActive
        self.sortOrder = sortOrder
    }
    
    // MARK: - Factory Methods
    
    static func freeThrow(handedness: Handedness = .right) -> DrillSpec {
        let elbow = handedness == .right ? JointName.rightElbow : JointName.leftElbow
        let knee = handedness == .right ? JointName.rightKnee : JointName.leftKnee
        let wrist = handedness == .right ? JointName.rightWrist : JointName.leftWrist
        
        return DrillSpec(
            id: "free_throw_\(handedness.rawValue)",
            name: "free_throw",
            displayName: "Free Throw",
            description: "Stationary shooting form from the line — isolate elbow, knee, wrist",
            durationSeconds: 15,
            jointSpecs: [
                // Setup phase
                JointAngleSpec(joint: elbow, expectedAngle: 90, tolerance: 10, phase: .setup,
                               cueTemplate: "at setup: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 135, tolerance: 15, phase: .setup,
                               cueTemplate: "at setup: {joint} bent to 135° (was {actual}°)"),
                
                // Load phase
                JointAngleSpec(joint: elbow, expectedAngle: 80, tolerance: 10, phase: .load,
                               cueTemplate: "in load: {joint} to 80° (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 120, tolerance: 15, phase: .load,
                               cueTemplate: "in load: {joint} to 120° (was {actual}°)"),
                
                // Release phase
                JointAngleSpec(joint: elbow, expectedAngle: 170, tolerance: 10, phase: .release,
                               cueTemplate: "at release: extend {joint} to 170° (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 165, tolerance: 15, phase: .release,
                               cueTemplate: "at release: extend {joint} to 165° (was {actual}°)"),
                JointAngleSpec(joint: wrist, expectedAngle: 180, tolerance: 15, phase: .release,
                               cueTemplate: "at release: snap {joint} to 180° (was {actual}°)"),
                
                // Follow-through
                JointAngleSpec(joint: elbow, expectedAngle: 175, tolerance: 10, phase: .followThrough,
                               cueTemplate: "follow-through: hold {joint} at 175° (was {actual}°)"),
                JointAngleSpec(joint: wrist, expectedAngle: 90, tolerance: 20, phase: .followThrough,
                               cueTemplate: "follow-through: wrist down to 90° (was {actual}°)")
            ],
            phases: [.setup, .load, .release, .followThrough],
            requiresTwoBalls: false,
            videoReferenceURL: "https://hoopkernel-refs.s3.amazonaws.com/curry_ft.mp4",
            sortOrder: 0
        )
    }
    
    static func catchAndShoot3(handedness: Handedness = .right) -> DrillSpec {
        let elbow = handedness == .right ? JointName.rightElbow : JointName.leftElbow
        let shoulder = handedness == .right ? JointName.rightShoulder : JointName.leftShoulder
        let hip = handedness == .right ? JointName.rightHip : JointName.leftHip
        let knee = handedness == .right ? JointName.rightKnee : JointName.leftKnee
        
        return DrillSpec(
            id: "catch_shoot_3_\(handedness.rawValue)",
            name: "catch_shoot_3",
            displayName: "Catch-and-Shoot 3PT",
            description: "Quick release off the catch — shoulder alignment, hip-shoulder separation",
            durationSeconds: 10,
            jointSpecs: [
                // Setup (catch position)
                JointAngleSpec(joint: elbow, expectedAngle: 95, tolerance: 10, phase: .setup,
                               cueTemplate: "on catch: {joint} at 95° (was {actual}°)"),
                JointAngleSpec(joint: shoulder, expectedAngle: 160, tolerance: 15, phase: .setup,
                               cueTemplate: "on catch: {joint} open to 160° (was {actual}°)"),
                
                // Load (minimal — quick trigger)
                JointAngleSpec(joint: hip, expectedAngle: 110, tolerance: 15, phase: .load,
                               cueTemplate: "load: {joint} to 110° for separation (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 125, tolerance: 15, phase: .load,
                               cueTemplate: "load: {joint} to 125° (was {actual}°)"),
                
                // Release
                JointAngleSpec(joint: elbow, expectedAngle: 170, tolerance: 10, phase: .release,
                               cueTemplate: "release: {joint} to 170° (was {actual}°)"),
                JointAngleSpec(joint: shoulder, expectedAngle: 175, tolerance: 10, phase: .release,
                               cueTemplate: "release: {joint} to 175° (was {actual}°)"),
                
                // Follow-through
                JointAngleSpec(joint: elbow, expectedAngle: 175, tolerance: 10, phase: .followThrough,
                               cueTemplate: "follow-through: hold {joint} at 175° (was {actual}°)")
            ],
            phases: [.setup, .load, .release, .followThrough],
            requiresTwoBalls: false,
            videoReferenceURL: "https://hoopkernel-refs.s3.amazonaws.com/steph_3pt.mp4",
            sortOrder: 1
        )
    }
    
    static func dribbleCombo(handedness: Handedness = .right) -> DrillSpec {
        let hip = handedness == .right ? JointName.rightHip : JointName.leftHip
        let knee = handedness == .right ? JointName.rightKnee : JointName.leftKnee
        let ankle = handedness == .right ? JointName.rightAnkle : JointName.leftAnkle
        let shoulder = handedness == .right ? JointName.rightShoulder : JointName.leftShoulder
        let elbow = handedness == .right ? JointName.rightElbow : JointName.leftElbow
        
        return DrillSpec(
            id: "dribble_combo_\(handedness.rawValue)",
            name: "dribble_combo",
            displayName: "2-Ball Dribble Combo",
            description: "Stationary pound + crossover — hip height, shoulder control, ankle stiffness",
            durationSeconds: 30,
            jointSpecs: [
                // Pound dribble (repeated)
                JointAngleSpec(joint: hip, expectedAngle: 100, tolerance: 15, phase: .setup,
                               cueTemplate: "pound: {joint} at 100° athletic stance (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 120, tolerance: 15, phase: .setup,
                               cueTemplate: "pound: {joint} bent to 120° (was {actual}°)"),
                JointAngleSpec(joint: shoulder, expectedAngle: 150, tolerance: 20, phase: .setup,
                               cueTemplate: "pound: {joint} relaxed at 150° (was {actual}°)"),
                
                // Crossover transition
                JointAngleSpec(joint: hip, expectedAngle: 90, tolerance: 15, phase: .load,
                               cueTemplate: "crossover: {joint} drop to 90° (was {actual}°)"),
                JointAngleSpec(joint: knee, expectedAngle: 110, tolerance: 15, phase: .load,
                               cueTemplate: "crossover: {joint} to 110° (was {actual}°)"),
                JointAngleSpec(joint: ankle, expectedAngle: 80, tolerance: 15, phase: .load,
                               cueTemplate: "crossover: {joint} stiff at 80° (was {actual}°)"),
                
                // Recovery
                JointAngleSpec(joint: hip, expectedAngle: 100, tolerance: 15, phase: .recovery,
                               cueTemplate: "recovery: {joint} back to 100° (was {actual}°)"),
                JointAngleSpec(joint: elbow, expectedAngle: 90, tolerance: 20, phase: .recovery,
                               cueTemplate: "recovery: {joint} tight at 90° (was {actual}°)")
            ],
            phases: [.setup, .load, .recovery],
            requiresTwoBalls: true,
            videoReferenceURL: "https://hoopkernel-refs.s3.amazonaws.com/kyrie_combo.mp4",
            sortOrder: 2
        )
    }
    
    /// All default drills
    static var allDefaultDrills: [DrillSpec] {
        [freeThrow(), catchAndShoot3(), dribbleCombo()]
    }
    
    /// Get specs for a specific phase
    func specs(for phase: DrillPhase, handedness: Handedness = .right) -> [JointAngleSpec] {
        jointSpecs.filter { $0.phase == phase }
    }
    
    /// Expected angles dict for quick lookup
    func expectedAngles(handedness: Handedness = .right) -> [JointName: Double] {
        var result: [JointName: Double] = [:]
        for spec in jointSpecs {
            let joint = handedness == .left ? spec.joint.mirrored : spec.joint
            result[joint] = spec.expectedAngle
        }
        return result
    }
}

/// Codable conformance for DrillSpec (SwiftData handles persistence)
extension DrillSpec {
    enum CodingKeys: String, CodingKey {
        case id, name, displayName, description, durationSeconds, jointSpecs, phases, requiresTwoBalls, videoReferenceURL, isActive, sortOrder
    }
    
    convenience init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let name = try container.decode(String.self, forKey: .name)
        let displayName = try container.decode(String.self, forKey: .displayName)
        let description = try container.decode(String.self, forKey: .description)
        let durationSeconds = try container.decode(Int.self, forKey: .durationSeconds)
        let jointSpecs = try container.decode([JointAngleSpec].self, forKey: .jointSpecs)
        let phases = try container.decode([DrillPhase].self, forKey: .phases)
        let requiresTwoBalls = try container.decode(Bool.self, forKey: .requiresTwoBalls)
        let videoReferenceURL = try container.decodeIfPresent(String.self, forKey: .videoReferenceURL)
        let isActive = try container.decode(Bool.self, forKey: .isActive)
        let sortOrder = try container.decode(Int.self, forKey: .sortOrder)
        
        self.init(id: id, name: name, displayName: displayName, description: description, durationSeconds: durationSeconds, jointSpecs: jointSpecs, phases: phases, requiresTwoBalls: requiresTwoBalls, videoReferenceURL: videoReferenceURL, isActive: isActive, sortOrder: sortOrder)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(description, forKey: .description)
        try container.encode(durationSeconds, forKey: .durationSeconds)
        try container.encode(jointSpecs, forKey: .jointSpecs)
        try container.encode(phases, forKey: .phases)
        try container.encode(requiresTwoBalls, forKey: .requiresTwoBalls)
        try container.encodeIfPresent(videoReferenceURL, forKey: .videoReferenceURL)
        try container.encode(isActive, forKey: .isActive)
        try container.encode(sortOrder, forKey: .sortOrder)
    }
}