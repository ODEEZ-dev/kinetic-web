// Models/SharedTypes.swift
import Foundation

/// All supported sports
enum Sport: String, CaseIterable, Codable, Identifiable {
    case basketball, baseball, softball, tennis, golf, soccer, football, volleyball
    case trackField = "track_field", swimming, weightlifting, yoga, martialArts = "martial_arts"
    
    var id: String { rawValue }
    var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

/// All joint names (19 from Vision framework)
enum JointName: String, CaseIterable, Codable, Hashable {
    case nose, leftEye, rightEye, leftEar, rightEar
    case leftShoulder, rightShoulder
    case leftElbow, rightElbow
    case leftWrist, rightWrist
    case leftHip, rightHip
    case leftKnee, rightKnee
    case leftAnkle, rightAnkle
    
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
    
    var displayName: String {
        rawValue.replacingOccurrences(of: "([a-z])([A-Z])", with: "$1 $2", options: .regularExpression).capitalized
    }
}

/// Handedness for mirroring joint specs
enum Handedness: String, Codable, CaseIterable, Identifiable {
    case right, left
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

/// Phase of drill when measurement occurs
enum DrillPhase: String, Codable, CaseIterable, Identifiable {
    case setup, load, release, followThrough, recovery
    var id: String { rawValue }
    var displayName: String {
        rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

/// Joint angle specification for a drill phase
struct JointAngleSpec: Codable, Hashable {
    let joint: JointName
    let expectedAngle: Double
    let tolerance: Double
    let phase: DrillPhase
    let cueTemplate: String  // e.g., "at setup: {joint} at 90° (was {actual}°)"
    
    func isWithinTolerance(_ actual: Double) -> Bool {
        abs(actual - expectedAngle) <= tolerance
    }
    
    func cue(for actual: Double, handedness: Handedness = .right) -> String {
        let delta = actual - expectedAngle
        let absDelta = Int(abs(delta).rounded())
        let direction = delta > 0 ? "more" : "less"
        let jointName = (handedness == .left ? joint.mirrored : joint).displayName.lowercased()
        
        return cueTemplate
            .replacingOccurrences(of: "{joint}", with: jointName)
            .replacingOccurrences(of: "{actual}", with: "\(Int(actual.rounded()))")
            .replacingOccurrences(of: "{expected}", with: "\(Int(expectedAngle.rounded()))")
            .replacingOccurrences(of: "{delta}", with: "\(absDelta)")
            .replacingOccurrences(of: "{direction}", with: direction)
    }
    
    /// Adapt spec for left-handed athlete (mirror joints)
    func adapted(for handedness: Handedness) -> JointAngleSpec {
        if handedness == .left {
            return JointAngleSpec(
                joint: joint.mirrored,
                expectedAngle: expectedAngle,
                tolerance: tolerance,
                phase: phase,
                cueTemplate: cueTemplate
            )
        }
        return self
    }
}

/// Complete drill specification
struct DrillSpec: Codable, Identifiable, Hashable {
    let id: String
    let sport: Sport
    let name: String
    let displayName: String
    let description: String
    let category: DrillCategory
    let difficulty: Difficulty
    let durationSeconds: Int
    let phases: [DrillPhase]
    let jointSpecs: [JointAngleSpec]
    let proReferenceName: String
    let proReferenceVideoURL: String?
    let requiredEquipment: [Equipment]
    let tags: [String]
    
    enum DrillCategory: String, Codable, CaseIterable, Identifiable {
        case shooting, throwing, hitting, serving, swinging, kicking, putting, driving, fielding, running, jumping, lifting, stretching, technique, conditioning
        var id: String { rawValue }
        var displayName: String { rawValue.capitalized }
    }
    
    enum Difficulty: String, Codable, CaseIterable, Identifiable {
        case beginner, intermediate, advanced, elite
        var id: String { rawValue }
        var displayName: String { rawValue.capitalized }
    }
    
    enum Equipment: String, Codable, CaseIterable, Identifiable {
        case ball, basketball, baseball, tennisBall, golfBall, soccerBall, football, volleyball
        case bat, racket, club, glove, helmet, pads
        case cone, marker, hurdle, agilityLadder, resistanceBand, weight
        case hoop, net, target, tee, mound, plate
        case twoBalls, wall, partner
        var id: String { rawValue }
        var displayName: String { rawValue.replacingOccurrences(of: "_", with: " ").capitalized }
    }
    
    /// Filter specs for a specific phase
    func specs(for phase: DrillPhase, handedness: Handedness = .right) -> [JointAngleSpec] {
        jointSpecs.filter { $0.phase == phase }.map { $0.adapted(for: handedness) }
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

/// Deviation report for a single joint measurement
struct DeviationReport: Codable, Identifiable {
    let id = UUID()
    let joint: JointName
    let expectedAngle: Double
    let actualAngle: Double
    let delta: Double
    let cue: String
    let timestamp: Date
    let phase: DrillPhase
    let confidence: Float
    let severity: Severity
    
    init(joint: JointName, expected: Double, actual: Double, cue: String, phase: DrillPhase, confidence: Float) {
        self.joint = joint
        self.expectedAngle = expected
        self.actualAngle = actual
        self.delta = actual - expected
        self.cue = cue
        self.phase = phase
        self.confidence = confidence
        self.severity = Self.severity(from: abs(actual - expected))
    }
    
    static func severity(from absDelta: Double) -> Severity {
        if absDelta <= 5 { return .minor }
        if absDelta <= 15 { return .moderate }
        return .major
    }
    
    var isWithinTolerance: Bool { abs(delta) <= 10 }
    
    enum Severity: String, Codable { case minor, moderate, major }
    
    var severityColor: String {
        switch severity {
        case .minor: return "yellow"
        case .moderate: return "orange"
        case .major: return "red"
        }
    }
}

/// Active drill session (in-memory, @Observable)
@Observable
final class DrillSession {
    let id = UUID()
    let drill: DrillSpec
    let handedness: Handedness
    let sport: Sport
    let startTime: Date = Date()
    var endTime: Date?
    var reports: [DeviationReport] = []
    var helpfulVote: Bool?
    var isRecording = false
    
    init(drill: DrillSpec, handedness: Handedness = .right) {
        self.drill = drill
        self.handedness = handedness
        self.sport = drill.sport
    }
    
    func start() { isRecording = true }
    func stop() { isRecording = false; endTime = Date() }
    
    func addReport(_ report: DeviationReport, phase: DrillPhase) {
        reports.append(report)
    }
    
    var duration: TimeInterval { (endTime ?? Date()).timeIntervalSince(startTime) }
    var majorDeviations: Int { reports.filter { $0.severity == .major }.count }
    var averageConfidence: Float { reports.map(\.confidence).average() ?? 0 }
    
    var summary: String {
        let top = reports
            .filter { $0.severity != .minor }
            .sorted { abs($0.delta) > abs($1.delta) }
            .prefix(3)
            .map { "\($0.joint.displayName): \($0.cue)" }
            .joined(separator: "; ")
        return top.isEmpty ? "Clean form" : top
    }
}

/// Persisted session (SwiftData)
import SwiftData

@Model
final class Session {
    var id: UUID = UUID()
    var sportRaw: String = ""
    var drillId: String = ""
    var drillName: String = ""
    var startTime: Date = Date()
    var endTime: Date?
    var handednessRaw: String = "right"
    var helpfulVote: Bool?
    var isRecording: Bool = false
    
    @Relationship(deleteRule: .cascade, inverse: \DeviationReport.session)
    var reports: [DeviationReport] = []
    
    init(sport: Sport, drillId: String, drillName: String, handedness: Handedness = .right) {
        self.sportRaw = sport.rawValue
        self.drillId = drillId
        self.drillName = drillName
        self.handednessRaw = handedness.rawValue
    }
    
    var sport: Sport { Sport(rawValue: sportRaw) ?? .basketball }
    var handedness: Handedness { Handedness(rawValue: handednessRaw) ?? .right }
    var duration: TimeInterval { (endTime ?? Date()).timeIntervalSince(startTime) }
    var averageConfidence: Float { reports.map(\.confidence).average() ?? 0 }
    var majorDeviations: Int { reports.filter { $0.severity == .major }.count }
    
    var summary: String {
        let top = reports
            .filter { $0.severity != .minor }
            .sorted { abs($0.delta) > abs($1.delta) }
            .prefix(3)
            .map { "\($0.joint.displayName): \($0.cue)" }
            .joined(separator: "; ")
        return top.isEmpty ? "Clean form" : top
    }
    
    func addReport(_ report: DeviationReport, phase: DrillPhase) {
        report.session = self
        report.phase = phase
        reports.append(report)
    }
    
    func csvRow() -> String {
        let df = ISO8601DateFormatter()
        let reportsJson = (try? JSONEncoder().encode(reports.map(\.csvDict)))
            .flatMap { String(data: $0, encoding: .utf8) } ?? "[]"
        
        return [
            id.uuidString,
            sportRaw,
            drillId,
            drillName,
            df.string(from: startTime),
            df.string(from: endTime ?? Date()),
            String(format: "%.1f", duration),
            handednessRaw,
            String(majorDeviations),
            String(format: "%.2f", averageConfidence),
            helpfulVote?.description ?? "",
            reportsJson.replacingOccurrences(of: ",", with: ";")
        ].joined(separator: ",")
    }
    
    static var csvHeader: String {
        "id,sport,drillId,drillName,startTime,endTime,duration,handedness,majorDeviations,avgConfidence,helpfulVote,reports"
    }
}

@Model
final class DeviationReport {
    var id: UUID = UUID()
    var jointRaw: String = ""
    var expectedAngle: Double = 0
    var actualAngle: Double = 0
    var delta: Double = 0
    var cue: String = ""
    var timestamp: Date = Date()
    var phaseRaw: String = ""
    var confidence: Float = 0
    var severityRaw: String = ""
    
    @Relationship(inverse: \Session.reports)
    var session: Session?
    
    init(joint: JointName, expected: Double, actual: Double, cue: String, phase: DrillPhase, confidence: Float) {
        self.jointRaw = joint.rawValue
        self.expectedAngle = expected
        self.actualAngle = actual
        self.delta = actual - expected
        self.cue = cue
        self.phaseRaw = phase.rawValue
        self.confidence = confidence
        self.severityRaw = Self.severity(from: abs(actual - expected)).rawValue
    }
    
    var joint: JointName { JointName(rawValue: jointRaw) ?? .rightElbow }
    var phase: DrillPhase { DrillPhase(rawValue: phaseRaw) ?? .release }
    var severity: Severity { Severity(rawValue: severityRaw) ?? .minor }
    
    static func severity(from absDelta: Double) -> Severity {
        if absDelta <= 5 { return .minor }
        if absDelta <= 15 { return .moderate }
        return .major
    }
    
    var csvDict: [String: Any] {
        [
            "joint": joint.rawValue,
            "expected": expectedAngle,
            "actual": actualAngle,
            "delta": delta,
            "cue": cue,
            "phase": phase.rawValue,
            "confidence": confidence,
            "severity": severity.rawValue
        ]
    }
    
    enum Severity: String, Codable { case minor, moderate, major }
}

// Extensions
extension Array where Element == Float {
    func average() -> Float? { guard !isEmpty else { return nil }; return reduce(0, +) / Float(count) }
}
extension Array where Element == Double {
    func average() -> Double? { guard !isEmpty else { return nil }; return reduce(0, +) / Double(count) }
}