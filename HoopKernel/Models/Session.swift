// Models/Session.swift
import Foundation
import SwiftData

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
    
    @Relationship(deleteRule: .cascade, inverse: \DeviationReport.session)
    var reports: [DeviationReport] = []
    
    init(drillId: String, drillName: String, handedness: Handedness = .right) {
        self.drillId = drillId
        self.drillName = drillName
        self.handednessRaw = handedness.rawValue
    }
    
    var handedness: Handedness {
        get { Handedness(rawValue: handednessRaw) ?? .right }
        set { handednessRaw = newValue.rawValue }
    }
    
    var duration: TimeInterval {
        (endTime ?? Date()).timeIntervalSince(startTime)
    }
    
    var averageConfidence: Float {
        guard !reports.isEmpty else { return 0 }
        return reports.map { $0.confidence }.reduce(0, +) / Float(reports.count)
    }
    
    var majorDeviations: Int {
        reports.filter { $0.severity == .major }.count
    }
    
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