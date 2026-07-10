// Vision/AngleCalculator.swift
import Foundation
import CoreGraphics

/// Calculates joint angles from pose keypoints and generates deviation reports
struct AngleCalculator {
    /// Joint angle triplets: (proximal, joint, distal) for angle at joint
    private static let angleTriplets: [JointName: (JointName, JointName, JointName)] = [
        .rightElbow: (.rightShoulder, .rightElbow, .rightWrist),
        .leftElbow: (.leftShoulder, .leftElbow, .leftWrist),
        .rightShoulder: (.rightHip, .rightShoulder, .rightElbow),
        .leftShoulder: (.leftHip, .leftShoulder, .leftElbow),
        .rightKnee: (.rightHip, .rightKnee, .rightAnkle),
        .leftKnee: (.leftHip, .leftKnee, .leftAnkle),
        .rightHip: (.rightShoulder, .rightHip, .rightKnee),
        .leftHip: (.leftShoulder, .leftHip, .leftKnee),
        .rightWrist: (.rightElbow, .rightWrist, .rightHand),  // Note: Vision doesn't have hand
        .leftWrist: (.leftElbow, .leftWrist, .leftHand),
        .rightAnkle: (.rightKnee, .rightAnkle, .rightFoot),
        .leftAnkle: (.leftKnee, .leftAnkle, .leftFoot),
    ]
    
    /// Calculate angle at joint B formed by A-B-C
    static func angle(at joint: JointName, keypoints: [JointName: CGPoint]) -> Double? {
        guard let (proximal, joint, distal) = angleTriplets[joint],
              let p = keypoints[proximal],
              let j = keypoints[joint],
              let d = keypoints[distal] else {
            return nil
        }
        
        return angle(between: p, j, d)
    }
    
    /// Core angle calculation using dot product
    static func angle(between a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> Double {
        let ba = CGPoint(x: a.x - b.x, y: a.y - b.y)
        let bc = CGPoint(x: c.x - b.x, y: c.y - b.y)
        
        let dot = ba.x * bc.x + ba.y * bc.y
        let magBA = hypot(ba.x, ba.y)
        let magBC = hypot(bc.x, bc.y)
        
        guard magBA > 0 && magBC > 0 else { return 0 }
        
        let cosAngle = dot / (magBA * magBC)
        let clamped = max(-1, min(1, cosAngle))
        return acos(clamped) * 180 / .pi
    }
    
    /// Calculate all angles for a drill spec from pose result
    static func calculateAllAngles(for drill: DrillSpec, keypoints: [JointName: CGPoint], confidences: [JointName: Float] = [:], minConfidence: Float = 0.2) -> [JointName: Double] {
        var angles: [JointName: Double] = [:]
        
        for spec in drill.jointSpecs {
            guard let angle = angle(at: spec.joint, keypoints: keypoints) else { continue }
            
            // Check confidence of all three points
            let triplet = angleTriplets[spec.joint]!
            let confs = [confidences[triplet.0], confidences[triplet.1], confidences[triplet.2]].compactMap { $0 }
            let minConf = confs.min() ?? 1.0
            
            if minConf >= minConfidence {
                angles[spec.joint] = angle
            }
        }
        
        return angles
    }
    
    /// Generate deviation reports for a drill
    static func generateReports(for drill: DrillSpec, angles: [JointName: Double], confidences: [JointName: Float] = [:], phase: DrillPhase, handedness: Handedness = .right) -> [DeviationReport] {
        var reports: [DeviationReport] = []
        
        for spec in drill.jointSpecs where spec.phase == phase {
            let joint = handedness == .left ? spec.joint.mirrored : spec.joint
            
            guard let actualAngle = angles[joint] else { continue }
            
            let expectedAngle = spec.expectedAngle
            let delta = actualAngle - expectedAngle
            let cue = spec.cue(for: actualAngle, handedness: handedness)
            
            // Average confidence of the three points
            let triplet = angleTriplets[joint]!
            let confs = [confidences[triplet.0], confidences[triplet.1], confidences[triplet.2]].compactMap { $0 }
            let avgConfidence = confs.average() ?? 0.5
            
            let report = DeviationReport(
                joint: joint,
                expectedAngle: expectedAngle,
                actualAngle: actualAngle,
                delta: delta,
                cue: cue,
                phase: phase,
                confidence: avgConfidence
            )
            reports.append(report)
        }
        
        return reports.sorted { abs($0.delta) > abs($1.delta) }
    }
}

/// Confidence-weighted angle smoothing for video sequences
final class AngleSmoother {
    private var history: [JointName: [Double]] = [:]
    private let maxHistory = 5
    
    func smoothedAngle(for joint: JointName, newAngle: Double, confidence: Float) -> Double {
        var angles = history[joint] ?? []
        let weight = Double(confidence)
        let weightedAngle = newAngle * weight
        
        angles.append(weightedAngle)
        if angles.count > maxHistory { angles.removeFirst() }
        history[joint] = angles
        
        return angles.average() ?? newAngle
    }
    
    func reset() { history.removeAll() }
}

extension Array where Element == Float {
    func average() -> Float? { guard !isEmpty else { return nil }; return reduce(0, +) / Float(count) }
}
extension Array where Element == Double {
    func average() -> Double? { guard !isEmpty else { return nil }; return reduce(0, +) / Double(count) }
}