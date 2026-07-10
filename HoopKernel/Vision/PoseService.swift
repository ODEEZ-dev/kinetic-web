// Vision/PoseService.swift
import Foundation
import Vision
import CoreML
import UIKit

/// Pose detection service using Vision framework + optional CoreML MoveNet
@MainActor
final class PoseService: ObservableObject {
    static let shared = PoseService()
    
    // Vision body pose request
    private let visionRequest = VNDetectHumanBodyPoseRequest()
    private let visionRequest3D = VNDetectHumanBodyPose3DRequest()
    
    // Optional CoreML MoveNet model
    private var moveNetModel: MLModel?
    private var useMoveNet = false
    
    private init() {
        visionRequest.revision = VNDetectHumanBodyPoseRequestRevision1
        loadMoveNetModel()
    }
    
    /// Load pre-converted MoveNet Thunder .mlmodelc from bundle
    private func loadMoveNetModel() {
        guard let url = Bundle.main.url(forResource: "MoveNet_Thunder", withExtension: "mlmodelc") ??
                      Bundle.main.url(forResource: "MoveNet_Thunder", withExtension: "mlmodel") else {
            print("⚠️ MoveNet model not found in bundle — using Vision framework only")
            return
        }
        
        do {
            let config = MLModelConfiguration()
            config.computeUnits = .all  // Neural Engine + GPU + CPU
            moveNetModel = try MLModel(contentsOf: url, configuration: config)
            useMoveNet = true
            print("✅ MoveNet Thunder loaded successfully")
        } catch {
            print("❌ Failed to load MoveNet: \(error)")
            useMoveNet = false
        }
    }
    
    /// Detect pose from pixel buffer using Vision framework
    func detectPose(from pixelBuffer: CVPixelBuffer, orientation: CGImagePropertyOrientation = .right) async throws -> PoseResult {
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: orientation, options: [:])
        
        // Try Vision framework first
        let visionResult = try await detectWithVision(handler: handler)
        
        // If MoveNet available, run both and fuse
        if useMoveNet, let model = moveNetModel {
            let moveNetResult = await detectWithMoveNet(model: model, pixelBuffer: pixelBuffer)
            return fuseResults(vision: visionResult, moveNet: moveNetResult)
        }
        
        return visionResult
    }
    
    /// Vision framework detection (19 keypoints)
    private func detectWithVision(handler: VNImageRequestHandler) async throws -> PoseResult {
        try handler.perform([visionRequest])
        
        guard let observation = visionRequest.results?.first else {
            throw PoseError.noPoseDetected
        }
        
        var keypoints: [JointName: CGPoint] = [:]
        var confidences: [JointName: Float] = [:]
        
        for joint in JointName.allCases {
            if let vnJoint = visionJointName(for: joint),
               let point = try? observation.recognizedPoint(vnJoint),
               point.confidence > 0.1 {
                // Vision: origin bottom-left, normalized → UIKit: origin top-left, normalized
                let x = point.location.x
                let y = 1.0 - point.location.y
                keypoints[joint] = CGPoint(x: x, y: y)
                confidences[joint] = point.confidence
            }
        }
        
        let imageSize = CGSize(width: CVPixelBufferGetWidth(handler.cvPixelBuffer), 
                               height: CVPixelBufferGetHeight(handler.cvPixelBuffer))
        
        return PoseResult(keypoints: keypoints, jointConfidences: confidences, imageSize: imageSize)
    }
    
    /// CoreML MoveNet detection (17 COCO keypoints)
    private func detectWithMoveNet(model: MLModel, pixelBuffer: CVPixelBuffer) async -> PoseResult? {
        // MoveNet expects 256x256 input
        let resizedBuffer = resizePixelBuffer(pixelBuffer, to: CGSize(width: 256, height: 256))
        guard let inputBuffer = resizedBuffer else { return nil }
        
        let input = MoveNetInput(input: inputBuffer)
        
        do {
            let output = try await model.prediction(from: input)
            return parseMoveNetOutput(output, originalSize: CGSize(width: CVPixelBufferGetWidth(pixelBuffer), height: CVPixelBufferGetHeight(pixelBuffer)))
        } catch {
            print("MoveNet inference error: \(error)")
            return nil
        }
    }
    
    /// Fuse Vision and MoveNet results (take highest confidence per joint)
    private func fuseResults(vision: PoseResult, moveNet: PoseResult?) -> PoseResult {
        guard let moveNet = moveNet else { return vision }
        
        var fusedKeypoints: [JointName: CGPoint] = [:]
        var fusedConfidences: [JointName: Float] = [:]
        
        let allJoints = Set(vision.keypoints.keys).union(moveNet.keypoints.keys)
        
        for joint in allJoints {
            let vPoint = vision.keypoints[joint]
            let vConf = vision.jointConfidences[joint] ?? 0
            let mPoint = moveNet.keypoints[joint]
            let mConf = moveNet.jointConfidences[joint] ?? 0
            
            if vConf >= mConf, let pt = vPoint {
                fusedKeypoints[joint] = pt
                fusedConfidences[joint] = vConf
            } else if let pt = mPoint {
                fusedKeypoints[joint] = pt
                fusedConfidences[joint] = mConf
            }
        }
        
        return PoseResult(keypoints: fusedKeypoints, jointConfidences: fusedConfidences, imageSize: vision.imageSize)
    }
    
    // MARK: - Helpers
    
    private func visionJointName(for joint: JointName) -> VNHumanBodyPoseObservation.JointName? {
        switch joint {
        case .nose: return .nose
        case .leftEye: return .leftEye
        case .rightEye: return .rightEye
        case .leftEar: return .leftEar
        case .rightEar: return .rightEar
        case .leftShoulder: return .leftShoulder
        case .rightShoulder: return .rightShoulder
        case .leftElbow: return .leftElbow
        case .rightElbow: return .rightElbow
        case .leftWrist: return .leftWrist
        case .rightWrist: return .rightWrist
        case .leftHip: return .leftHip
        case .rightHip: return .rightHip
        case .leftKnee: return .leftKnee
        case .rightKnee: return .rightKnee
        case .leftAnkle: return .leftAnkle
        case .rightAnkle: return .rightAnkle
        }
    }
    
    private func resizePixelBuffer(_ buffer: CVPixelBuffer, to size: CGSize) -> CVPixelBuffer? {
        let ciImage = CIImage(cvPixelBuffer: buffer)
        let scaleX = size.width / ciImage.extent.width
        let scaleY = size.height / ciImage.extent.height
        let scaled = ciImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        let context = CIContext()
        var outputBuffer: CVPixelBuffer?
        let attrs = [kCVPixelBufferCGImageCompatibilityKey: true, kCVPixelBufferCGBitmapContextCompatibilityKey: true] as CFDictionary
        CVPixelBufferCreate(kCFAllocatorDefault, Int(size.width), Int(size.height), kCVPixelFormatType_32BGRA, attrs, &outputBuffer)
        
        guard let outBuffer = outputBuffer else { return nil }
        context.render(scaled, to: outBuffer)
        return outBuffer
    }
    
    private func parseMoveNetOutput(_ output: MLFeatureProvider, originalSize: CGSize) -> PoseResult? {
        guard let heatmaps = output.featureValue(for: "output")?.multiArrayValue else { return nil }
        
        var keypoints: [JointName: CGPoint] = [:]
        var confidences: [JointName: Float] = [:]
        
        // COCO 17 keypoint mapping
        let cocoToJoint: [(Int, JointName)] = [
            (0, .nose), (1, .leftEye), (2, .rightEye), (3, .leftEar), (4, .rightEar),
            (5, .leftShoulder), (6, .rightShoulder), (7, .leftElbow), (8, .rightElbow),
            (9, .leftWrist), (10, .rightWrist), (11, .leftHip), (12, .rightHip),
            (13, .leftKnee), (14, .rightKnee), (15, .leftAnkle), (16, .rightAnkle)
        ]
        
        let height = heatmaps.shape[1].intValue
        let width = heatmaps.shape[2].intValue
        
        for (idx, joint) in cocoToJoint {
            var maxVal: Float = 0
            var maxX = 0, maxY = 0
            
            for y in 0..<height {
                for x in 0..<width {
                    let idxArr = [0, y, x] as [NSNumber]
                    let val = heatmaps[idxArr].floatValue
                    if val > maxVal {
                        maxVal = val
                        maxX = x
                        maxY = y
                    }
                }
            }
            
            if maxVal > 0.2 {
                // Normalize to original image size
                let x = Float(maxX) / Float(width)
                let y = Float(maxY) / Float(height)
                keypoints[joint] = CGPoint(x: Double(x), y: Double(y))
                confidences[joint] = maxVal
            }
        }
        
        return PoseResult(keypoints: keypoints, jointConfidences: confidences, imageSize: originalSize)
    }
}

// MARK: - CoreML Input/Output
struct MoveNetInput: MLFeatureProvider {
    let input: CVPixelBuffer
    
    var featureNames: Set<String> { ["input"] }
    
    func featureValue(for featureName: String) -> MLFeatureValue? {
        guard featureName == "input" else { return nil }
        return MLFeatureValue(pixelBuffer: input)
    }
}

// MARK: - Result Types
struct PoseResult {
    let keypoints: [JointName: CGPoint]
    let jointConfidences: [JointName: Float]
    let imageSize: CGSize
    let timestamp = Date()
}

/// Errors
enum PoseError: Error, LocalizedError {
    case noPoseDetected
    case modelNotLoaded
    case invalidInput
    
    var errorDescription: String? {
        switch self {
        case .noPoseDetected: return "No human pose detected in frame"
        case .modelNotLoaded: return "Pose model not loaded"
        case .invalidInput: return "Invalid input image"
        }
    }
}