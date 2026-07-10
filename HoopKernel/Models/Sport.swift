// Models/Sport.swift
import Foundation

/// All supported sports
enum Sport: String, CaseIterable, Codable, Identifiable {
    case basketball
    case baseball
    case softball
    case tennis
    case golf
    case soccer
    case football
    case volleyball
    case trackField = "track_field"
    case swimming
    case weightlifting
    case yoga
    case martialArts = "martial_arts"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .basketball: return "Basketball"
        case .baseball: return "Baseball"
        case .softball: return "Softball"
        case .tennis: return "Tennis"
        case .golf: return "Golf"
        case .soccer: return "Soccer"
        case .football: return "Football"
        case .volleyball: return "Volleyball"
        case .trackField: return "Track & Field"
        case .swimming: return "Swimming"
        case .weightlifting: return "Weightlifting"
        case .yoga: return "Yoga"
        case .martialArts: return "Martial Arts"
        }
    }
    
    var icon: String {
        switch self {
        case .basketball: return "basketball.fill"
        case .baseball: return "baseball.fill"
        case .softball: return "baseball.fill"
        case .tennis: return "tennisball.fill"
        case .golf: return "figure.golf"
        case .soccer: return "soccerball"
        case .football: return "football.fill"
        case .volleyball: return "volleyball.fill"
        case .trackField: return "figure.run"
        case .swimming: return "figure.pool.swim"
        case .weightlifting: return "dumbbell.fill"
        case .yoga: return "figure.mind.and.body"
        case .martialArts: return "figure.martial.arts"
        }
    }
    
    var primaryColor: String {
        switch self {
        case .basketball: return "orange"
        case .baseball, .softball: return "red"
        case .tennis: return "green"
        case .golf: return "mint"
        case .soccer: return "green"
        case .football: return "brown"
        case .volleyball: return "yellow"
        case .trackField: return "red"
        case .swimming: return "blue"
        case .weightlifting: return "purple"
        case .yoga: return "teal"
        case .martialArts: return "red"
        }
    }
    
    /// Default drills for this sport
    var defaultDrills: [DrillTemplate] {
        switch self {
        case .basketball: return DrillTemplate.basketballDrills
        case .baseball: return DrillTemplate.baseballDrills
        case .softball: return DrillTemplate.softballDrills
        case .tennis: return DrillTemplate.tennisDrills
        case .golf: return DrillTemplate.golfDrills
        case .soccer: return DrillTemplate.soccerDrills
        case .football: return DrillTemplate.footballDrills
        case .volleyball: return DrillTemplate.volleyballDrills
        case .trackField: return DrillTemplate.trackFieldDrills
        case .swimming: return DrillTemplate.swimmingDrills
        case .weightlifting: return DrillTemplate.weightliftingDrills
        case .yoga: return DrillTemplate.yogaDrills
        case .martialArts: return DrillTemplate.martialArtsDrills
        }
    }
    
    /// Joints most relevant for this sport (for UI prioritization)
    var priorityJoints: [JointName] {
        switch self {
        case .basketball:
            return [.rightElbow, .leftElbow, .rightKnee, .leftKnee, .rightWrist, .leftWrist, .rightShoulder, .leftShoulder, .rightHip, .leftHip]
        case .baseball, .softball:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle]
        case .tennis:
            return [.rightElbow, .leftElbow, .rightWrist, .leftWrist, .rightShoulder, .leftShoulder, .rightHip, .leftHip, .rightKnee, .leftKnee]
        case .golf:
            return [.rightElbow, .leftElbow, .rightWrist, .leftWrist, .rightShoulder, .leftShoulder, .rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle]
        case .soccer:
            return [.rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle]
        case .football:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightHip, .leftHip, .rightKnee, .leftKnee]
        case .volleyball:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightWrist, .leftWrist, .rightHip, .leftHip, .rightKnee, .leftKnee]
        case .trackField:
            return [.rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle, .rightShoulder, .leftShoulder]
        case .swimming:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightHip, .leftHip, .rightKnee, .leftKnee]
        case .weightlifting:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle]
        case .yoga:
            return JointName.allCases
        case .martialArts:
            return [.rightShoulder, .leftShoulder, .rightElbow, .leftElbow, .rightHip, .leftHip, .rightKnee, .leftKnee, .rightAnkle, .leftAnkle]
        }
    }
}

/// Template for a drill (sport-agnostic structure)
struct DrillTemplate: Codable, Identifiable, Hashable {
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
    
    enum DrillCategory: String, Codable, CaseIterable {
        case shooting, throwing, hitting, serving, swinging, kicking, putting, driving, fielding, running, jumping, lifting, stretching, technique, conditioning
        var displayName: String { rawValue.capitalized }
    }
    
    enum Difficulty: String, Codable, CaseIterable {
        case beginner, intermediate, advanced, elite
        var displayName: String { rawValue.capitalized }
    }
    
    enum Equipment: String, Codable, CaseIterable {
        case ball, basketball, baseball, tennisBall, golfBall, soccerBall, football, volleyball
        case bat, racket, club, glove, helmet, pads
        case cone, marker, hurdle, agilityLadder, resistanceBand, weight
        case hoop, net, target, tee, mound, plate
        case twoBalls, wall, partner
        var displayName: String { rawValue.replacingOccurrences(of: "_", with: " ").capitalized }
    }
    
    /// Create a DrillSpec from this template for a specific handedness
    func spec(for handedness: Handedness = .right) -> DrillSpec {
        DrillSpec(
            id: "\(sport.rawValue)_\(id)_\(handedness.rawValue)",
            sport: sport,
            name: id,
            displayName: displayName,
            description: description,
            category: category,
            difficulty: difficulty,
            durationSeconds: durationSeconds,
            phases: phases,
            jointSpecs: jointSpecs.map { $0.adapted(for: handedness) },
            proReferenceName: proReferenceName,
            proReferenceVideoURL: proReferenceVideoURL,
            requiredEquipment: requiredEquipment,
            tags: tags
        )
    }
    
    // MARK: - Factory Methods
    
    static let basketballDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "free_throw",
            sport: .basketball,
            name: "free_throw",
            displayName: "Free Throw",
            description: "Stationary shooting form from the line — isolate elbow, knee, wrist",
            category: .shooting,
            difficulty: .beginner,
            durationSeconds: 120,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 8, phase: .setup, cueTemplate: "at setup: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 135, tolerance: 15, phase: .setup, cueTemplate: "at setup: {joint} bent to 135° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 80, tolerance: 10, phase: .load, cueTemplate: "in load: {joint} to 80° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .load, cueTemplate: "in load: {joint} to 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "at release: extend {joint} to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 165, tolerance: 15, phase: .release, cueTemplate: "at release: extend {joint} to 165° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 180, tolerance: 15, phase: .release, cueTemplate: "at release: snap {joint} to 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 175, tolerance: 10, phase: .followThrough, cueTemplate: "follow-through: hold {joint} at 175° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 90, tolerance: 20, phase: .followThrough, cueTemplate: "follow-through: wrist down to 90° (was {actual}°)")
            ],
            proReferenceName: "Stephen Curry",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/basketball/curry_ft.mp4",
            requiredEquipment: [.basketball, .hoop],
            tags: ["form", "consistency", "free_throw_line"]
        ),
        DrillTemplate(
            id: "catch_shoot_3",
            sport: .basketball,
            name: "catch_shoot_3",
            displayName: "Catch-and-Shoot 3PT",
            description: "Quick release off the catch — shoulder alignment, hip-shoulder separation",
            category: .shooting,
            difficulty: .intermediate,
            durationSeconds: 120,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightElbow, expectedAngle: 95, tolerance: 10, phase: .setup, cueTemplate: "on catch: {joint} at 95° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 160, tolerance: 15, phase: .setup, cueTemplate: "on catch: {joint} open to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 110, tolerance: 15, phase: .load, cueTemplate: "load: {joint} to 110° for separation (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 125, tolerance: 15, phase: .load, cueTemplate: "load: {joint} to 125° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "release: {joint} to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 175, tolerance: 10, phase: .release, cueTemplate: "release: {joint} to 175° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 175, tolerance: 10, phase: .followThrough, cueTemplate: "follow-through: hold {joint} at 175° (was {actual}°)")
            ],
            proReferenceName: "Klay Thompson",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/basketball/klay_3pt.mp4",
            requiredEquipment: [.basketball, .hoop],
            tags: ["quick_release", "catch_shoot", "three_point"]
        ),
        DrillTemplate(
            id: "dribble_combo",
            sport: .basketball,
            name: "dribble_combo",
            displayName: "2-Ball Dribble Combo",
            description: "Stationary pound + crossover — hip height, shoulder control, ankle stiffness",
            category: .technique,
            difficulty: .intermediate,
            durationSeconds: 30,
            phases: [.setup, .load, .recovery],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 100, tolerance: 15, phase: .setup, cueTemplate: "pound: {joint} at 100° athletic stance (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "pound: {joint} bent to 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 150, tolerance: 20, phase: .setup, cueTemplate: "pound: {joint} relaxed at 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "crossover: {joint} drop to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 110, tolerance: 15, phase: .load, cueTemplate: "crossover: {joint} to 110° (was {actual}°)"),
                JointAngleSpec(joint: .rightAnkle, expectedAngle: 80, tolerance: 15, phase: .load, cueTemplate: "crossover: {joint} stiff at 80° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 100, tolerance: 15, phase: .recovery, cueTemplate: "recovery: {joint} back to 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 20, phase: .recovery, cueTemplate: "recovery: {joint} tight at 90° (was {actual}°)")
            ],
            proReferenceName: "Kyrie Irving",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/basketball/kyrie_combo.mp4",
            requiredEquipment: [.twoBalls],
            tags: ["ball_handling", "crossover", "stationary"]
        )
    ]
    
    static let baseballDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "pitching_fastball",
            sport: .baseball,
            name: "pitching_fastball",
            displayName: "Fastball Mechanics",
            description: "Pitching delivery — hip-shoulder separation, arm slot, release point",
            category: .throwing,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 15, phase: .setup, cueTemplate: "setup: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "setup: {joint} bent to 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 180, tolerance: 20, phase: .load, cueTemplate: "load: {joint} fully rotated 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .load, cueTemplate: "load: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 45, tolerance: 15, phase: .release, cueTemplate: "release: {joint} open to 45° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 150, tolerance: 15, phase: .release, cueTemplate: "release: {joint} extended to 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 120, tolerance: 15, phase: .followThrough, cueTemplate: "follow-through: {joint} to 120° (was {actual}°)")
            ],
            proReferenceName: "Justin Verlander",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/baseball/verlander_fb.mp4",
            requiredEquipment: [.baseball, .mound],
            tags: ["pitching", "fastball", "mechanics"]
        ),
        DrillTemplate(
            id: "hitting_swing",
            sport: .baseball,
            name: "hitting_swing",
            displayName: "Batting Swing",
            description: "Load, stride, rotate — hip-shoulder separation, bat path, contact point",
            category: .hitting,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 100, tolerance: 15, phase: .setup, cueTemplate: "stance: {joint} at 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "stance: {joint} bent to 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 150, tolerance: 20, phase: .load, cueTemplate: "load: {joint} turned to 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "load: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 30, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} open to 30° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 160, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} extended to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 180, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} flat at 180° (was {actual}°)")
            ],
            proReferenceName: "Mike Trout",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/baseball/trout_swing.mp4",
            requiredEquipment: [.bat, .baseball, .tee],
            tags: ["hitting", "swing", "power"]
        )
    ]
    
    static let softballDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "pitching_riseball",
            sport: .softball,
            name: "pitching_riseball",
            displayName: "Riseball Pitching",
            description: "Underhand delivery — hip drive, finger pressure, backspin",
            category: .throwing,
            difficulty: .advanced,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 100, tolerance: 15, phase: .setup, cueTemplate: "setup: {joint} at 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 110, tolerance: 15, phase: .setup, cueTemplate: "setup: {joint} at 110° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 170, tolerance: 20, phase: .load, cueTemplate: "load: {joint} at 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 180, tolerance: 10, phase: .load, cueTemplate: "load: {joint} straight at 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 60, tolerance: 15, phase: .release, cueTemplate: "release: {joint} drive to 60° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 180, tolerance: 10, phase: .release, cueTemplate: "release: {joint} locked at 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 90, tolerance: 15, phase: .release, cueTemplate: "release: {joint} snap to 90° (was {actual}°)")
            ],
            proReferenceName: "Monica Abbott",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/softball/abbott_rise.mp4",
            requiredEquipment: [.baseball, .mound],
            tags: ["pitching", "riseball", "underhand"]
        )
    ]
    
    static let tennisDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "serve_flat",
            sport: .tennis,
            name: "serve_flat",
            displayName: "Flat Serve",
            description: "Trophy position, knee bend, upward drive, pronation",
            category: .serving,
            difficulty: .intermediate,
            durationSeconds: 90,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "trophy: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 110, tolerance: 15, phase: .setup, cueTemplate: "trophy: {joint} bent to 110° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 160, tolerance: 15, phase: .load, cueTemplate: "load: {joint} turned to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 100, tolerance: 10, phase: .load, cueTemplate: "load: {joint} at 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "drive: {joint} extend to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "contact: {joint} extend to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 180, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} pronate to 180° (was {actual}°)")
            ],
            proReferenceName: "Novak Djokovic",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/tennis/djokovic_serve.mp4",
            requiredEquipment: [.tennisBall, .racket],
            tags: ["serve", "flat", "power"]
        ),
        DrillTemplate(
            id: "forehand_topspin",
            sport: .tennis,
            name: "forehand_topspin",
            displayName: "Forehand Topspin",
            description: "Unit turn, drop racket, brush up — hip rotation, wrist lag",
            category: .hitting,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 110, tolerance: 15, phase: .setup, cueTemplate: "ready: {joint} at 110° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "ready: {joint} at 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 140, tolerance: 15, phase: .load, cueTemplate: "turn: {joint} to 140° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 100, tolerance: 15, phase: .load, cueTemplate: "turn: {joint} at 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 60, tolerance: 15, phase: .release, cueTemplate: "swing: {joint} open to 60° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 150, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} extend to 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 30, tolerance: 20, phase: .release, cueTemplate: "brush: {joint} lag to 30° (was {actual}°)")
            ],
            proReferenceName: "Rafael Nadal",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/tennis/nadal_fh.mp4",
            requiredEquipment: [.racket, .tennisBall],
            tags: ["forehand", "topspin", "baseline"]
        )
    ]
    
    static let golfDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "driver_swing",
            sport: .golf,
            name: "driver_swing",
            displayName: "Driver Swing",
            description: "Full turn, width, lag, release — spine angle, hip rotation, wrist hinge",
            category: .swinging,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 100, tolerance: 10, phase: .setup, cueTemplate: "address: {joint} at 100° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 125, tolerance: 10, phase: .setup, cueTemplate: "address: {joint} at 125° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 160, tolerance: 15, phase: .setup, cueTemplate: "address: {joint} extended to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "backswing: {joint} turned to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .load, cueTemplate: "top: {joint} hinged to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "top: {joint} cocked to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 40, tolerance: 15, phase: .release, cueTemplate: "impact: {joint} open to 40° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "impact: {joint} extended to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 180, tolerance: 15, phase: .release, cueTemplate: "release: {joint} unhinged to 180° (was {actual}°)")
            ],
            proReferenceName: "Rory McIlroy",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/golf/rory_driver.mp4",
            requiredEquipment: [.club, .golfBall, .tee],
            tags: ["driver", "full_swing", "distance"]
        )
    ]
    
    static let soccerDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "penalty_kick",
            sport: .soccer,
            name: "penalty_kick",
            displayName: "Penalty Kick",
            description: "Approach angle, plant foot, hip rotation, follow-through",
            category: .kicking,
            difficulty: .beginner,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 110, tolerance: 15, phase: .setup, cueTemplate: "approach: {joint} at 110° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "approach: {joint} at 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 45, tolerance: 15, phase: .release, cueTemplate: "strike: {joint} rotate to 45° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 160, tolerance: 10, phase: .release, cueTemplate: "strike: {joint} extend to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightAnkle, expectedAngle: 90, tolerance: 15, phase: .release, cueTemplate: "contact: {joint} locked at 90° (was {actual}°)")
            ],
            proReferenceName: "Harry Kane",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/soccer/kane_pk.mp4",
            requiredEquipment: [.soccerBall, .goal],
            tags: ["penalty", "kicking", "accuracy"]
        )
    ]
    
    static let footballDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "qb_throw",
            sport: .football,
            name: "qb_throw",
            displayName: "QB Throwing Motion",
            description: "Drop, load, rotate, release — elbow height, wrist snap, follow-through",
            category: .throwing,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "ready: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 170, tolerance: 15, phase: .load, cueTemplate: "load: {joint} turned to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 150, tolerance: 15, phase: .release, cueTemplate: "release: {joint} to 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 180, tolerance: 15, phase: .release, cueTemplate: "snap: {joint} to 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 60, tolerance: 15, phase: .release, cueTemplate: "drive: {joint} open to 60° (was {actual}°)")
            ],
            proReferenceName: "Patrick Mahomes",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/football/mahomes_throw.mp4",
            requiredEquipment: [.football],
            tags: ["quarterback", "throwing", "mechanics"]
        )
    ]
    
    static let volleyballDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "spike_approach",
            sport: .volleyball,
            name: "spike_approach",
            displayName: "Spike Approach & Swing",
            description: "3-step approach, vertical jump, arm swing, wrist snap",
            category: .hitting,
            difficulty: .intermediate,
            durationSeconds: 30,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightKnee, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "load: {joint} to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "load: {joint} to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .load, cueTemplate: "draw: {joint} to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 170, tolerance: 15, phase: .release, cueTemplate: "swing: {joint} at 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 160, tolerance: 10, phase: .release, cueTemplate: "contact: {joint} extend to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightWrist, expectedAngle: 90, tolerance: 20, phase: .release, cueTemplate: "snap: {joint} to 90° (was {actual}°)")
            ],
            proReferenceName: "Karch Kiraly",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/volleyball/kiraly_spike.mp4",
            requiredEquipment: [.volleyball, .net],
            tags: ["spike", "approach", "vertical"]
        )
    ]
    
    static let trackFieldDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "sprint_start",
            sport: .trackField,
            name: "sprint_start",
            displayName: "Block Start",
            description: "Block clearance, first 10m — shin angles, hip height, arm drive",
            category: .running,
            difficulty: .advanced,
            durationSeconds: 20,
            phases: [.setup, .load, .release],
            jointSpecs: [
                JointAngleSpec(joint: .rightKnee, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "blocks: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .leftKnee, expectedAngle: 120, tolerance: 15, phase: .setup, cueTemplate: "blocks: {joint} at 120° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 45, tolerance: 15, phase: .release, cueTemplate: "clearance: {joint} at 45° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 160, tolerance: 15, phase: .release, cueTemplate: "drive: {joint} extend to 160° (was {actual}°)")
            ],
            proReferenceName: "Usain Bolt",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/track/bolt_start.mp4",
            requiredEquipment: [.cone],
            tags: ["sprint", "blocks", "acceleration"]
        )
    ]
    
    static let swimmingDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "freestyle_stroke",
            sport: .swimming,
            name: "freestyle_stroke",
            displayName: "Freestyle Stroke",
            description: "Catch, pull, recovery — high elbow, body rotation, hand entry",
            category: .technique,
            difficulty: .intermediate,
            durationSeconds: 60,
            phases: [.setup, .load, .release, .recovery],
            jointSpecs: [
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 150, tolerance: 15, phase: .setup, cueTemplate: "entry: {joint} at 150° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 90, tolerance: 10, phase: .load, cueTemplate: "catch: {joint} high at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "pull: {joint} extend to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 180, tolerance: 15, phase: .recovery, cueTemplate: "recovery: {joint} to 180° (was {actual}°)")
            ],
            proReferenceName: "Caeleb Dressel",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/swimming/dressel_free.mp4",
            requiredEquipment: [],
            tags: ["freestyle", "stroke", "technique"]
        )
    ]
    
    static let weightliftingDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "snatch",
            sport: .weightlifting,
            name: "snatch",
            displayName: "Snatch",
            description: "First pull, second pull, turnover, catch — hip extension, speed under",
            category: .lifting,
            difficulty: .elite,
            durationSeconds: 30,
            phases: [.setup, .load, .release, .followThrough],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 15, phase: .setup, cueTemplate: "start: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 90, tolerance: 15, phase: .setup, cueTemplate: "start: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 180, tolerance: 10, phase: .setup, cueTemplate: "start: {joint} back at 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "extension: {joint} to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightElbow, expectedAngle: 180, tolerance: 10, phase: .followThrough, cueTemplate: "catch: {joint} locked at 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 100, tolerance: 15, phase: .followThrough, cueTemplate: "receive: {joint} at 100° (was {actual}°)")
            ],
            proReferenceName: "Lasha Talakhadze",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/weightlifting/lasha_snatch.mp4",
            requiredEquipment: [.weight],
            tags: ["snatch", "olympic", "power"]
        )
    ]
    
    static let yogaDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "warrior_2",
            sport: .yoga,
            name: "warrior_2",
            displayName: "Warrior II",
            description: "Hip opening, knee alignment, arm extension, gaze",
            category: .stretching,
            difficulty: .beginner,
            durationSeconds: 60,
            phases: [.setup, .recovery],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "front hip: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "front knee: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .leftHip, expectedAngle: 180, tolerance: 15, phase: .setup, cueTemplate: "back hip: {joint} open to 180° (was {actual}°)"),
                JointAngleSpec(joint: .rightShoulder, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "arms: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .leftShoulder, expectedAngle: 90, tolerance: 10, phase: .setup, cueTemplate: "arms: {joint} at 90° (was {actual}°)")
            ],
            proReferenceName: "Adriene Mishler",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/yoga/adriene_warrior2.mp4",
            requiredEquipment: [],
            tags: ["yoga", "warrior", "hip_opener"]
        )
    ]
    
    static let martialArtsDrills: [DrillTemplate] = [
        DrillTemplate(
            id: "roundhouse_kick",
            sport: .martialArts,
            name: "roundhouse_kick",
            displayName: "Roundhouse Kick",
            description: "Pivot, chamber, extend, retract — hip rotation, knee alignment, ankle lock",
            category: .technique,
            difficulty: .intermediate,
            durationSeconds: 30,
            phases: [.setup, .load, .release, .recovery],
            jointSpecs: [
                JointAngleSpec(joint: .rightHip, expectedAngle: 90, tolerance: 15, phase: .setup, cueTemplate: "stance: {joint} at 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 90, tolerance: 15, phase: .load, cueTemplate: "chamber: {joint} to 90° (was {actual}°)"),
                JointAngleSpec(joint: .rightHip, expectedAngle: 160, tolerance: 15, phase: .release, cueTemplate: "extend: {joint} rotate to 160° (was {actual}°)"),
                JointAngleSpec(joint: .rightKnee, expectedAngle: 170, tolerance: 10, phase: .release, cueTemplate: "impact: {joint} extend to 170° (was {actual}°)"),
                JointAngleSpec(joint: .rightAnkle, expectedAngle: 90, tolerance: 15, phase: .release, cueTemplate: "lock: {joint} at 90° (was {actual}°)")
            ],
            proReferenceName: "Anderson Silva",
            proReferenceVideoURL: "https://kinetic-refs.s3.amazonaws.com/martialarts/silva_roundhouse.mp4",
            requiredEquipment: [],
            tags: ["kick", "muay_thai", "striking"]
        )
    ]
    
    // Combined all drills
    static let allDrills: [DrillTemplate] = [
        basketballDrills, baseballDrills, softballDrills, tennisDrills, golfDrills,
        soccerDrills, footballDrills, volleyballDrills, trackFieldDrills,
        swimmingDrills, weightliftingDrills, yogaDrills, martialArtsDrills
    ].flatMap { $0 }
}