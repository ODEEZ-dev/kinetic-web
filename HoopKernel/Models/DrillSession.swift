// Models/DrillSession.swift
import Foundation
import Observation
import SwiftData

/// Active drill session with real-time tracking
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
        report.session = nil  // Will be set by SwiftData version
        report.phase = phase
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
    
    /// Convert to SwiftData Session for persistence
    func toPersistentSession() -> Session {
        let session = Session(drillId: drill.id, drillName: drill.displayName, handedness: handedness)
        session.startTime = startTime
        session.endTime = endTime
        session.helpfulVote = helpfulVote
        session.isRecording = isRecording
        
        for report in reports {
            session.addReport(report, phase: report.phase)
        }
        return session
    }
}

extension Array where Element == Float {
    func average() -> Float? {
        guard !isEmpty else { return nil }
        return reduce(0, +) / Float(count)
    }
}

/// SwiftData persistent session
@Model
final class Session {
    var id: UUID = UUID()
    var drillId: String = ""
    var drillName: String = ""
    var startTime: Date = Date()
    var endTime: Date?
    var handednessRaw: String = "right"
    var helpfulVote: Bool?
    var isRecording: Bool = false
    var sportRaw: String = "basketball"
    
    @Relationship(deleteRule: .cascade, inverse: \DeviationReport.session)
    var reports: [DeviationReport] = []
    
    init(drillId: String, drillName: String, handedness: Handedness = .right, sport: Sport = .basketball) {
        self.drillId = drillId
        self.drillName = drillName
        self.handednessRaw = handedness.rawValue
        self.sportRaw = sport.rawValue
    }
    
    var handedness: Handedness {
        get { Handedness(rawValue: handednessRaw) ?? .right }
        set { handednessRaw = newValue.rawValue }
    }
    
    var sport: Sport {
        get { Sport(rawValue: sportRaw) ?? .basketball }
        set { sportRaw = newValue.rawValue }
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
        "id,drillId,drillName,startTime,endTime,duration,handedness,majorDeviations,avgConfidence,helpfulVote,reports"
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
    
    var severityColor: Color {
        switch severity {
        case .minor: return .yellow
        case .moderate: return .orange
        case .major: return .red
        }
    }
}