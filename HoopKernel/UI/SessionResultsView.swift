// UI/SessionResultsView.swift
import SwiftUI
import Charts

struct SessionResultsView: View {
    let session: DrillSession
    let onDismiss: () -> Void
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedPhase: DrillPhase?
    @State private var showExportSheet = false
    @State private var csvText: String = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerCard
                    
                    // Key metrics
                    metricsGrid
                    
                    // Deviation chart
                    if !session.reports.isEmpty {
                        deviationChart
                    }
                    
                    // Reports by phase
                    reportsByPhase
                    
                    // Helpful vote
                    helpfulVoteSection
                    
                    // Actions
                    actionsSection
                }
                .padding()
            }
            .navigationTitle("Session Results")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { onDismiss() }
                }
            }
        }
    }
    
    private var headerCard: some View {
        VStack(spacing: 8) {
            Image(systemName: sportIcon)
                .font(.system(size: 48))
                .foregroundStyle(sportColor)
            
            Text(drill.displayName)
                .font(.title2.weight(.semibold))
            
            Text(session.startTime.formatted(date: .abbreviated, time: .shortened))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            HStack(spacing: 16) {
                Label("\(Int(session.duration))s", systemImage: "clock")
                Label("\(session.reports.count) cues", systemImage: "text.bubble")
                Label("\(session.majorDeviations) major", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(session.majorDeviations > 0 ? .red : .green)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(sportColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var metricsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            MetricCard(title: "Avg Confidence", value: "\(Int(session.averageConfidence * 100))%", icon: "target", color: .green)
            MetricCard(title: "Session Time", value: "\(Int(session.duration))s", icon: "stopwatch", color: .blue)
            MetricCard(title: "Helpful?", value: session.helpfulVote == true ? "👍 Yes" : session.helpfulVote == false ? "👎 No" : "Not voted", icon: "hand.thumbsup", color: .orange)
            MetricCard(title: "Handedness", value: session.handedness.displayName, icon: "hand.raised", color: .purple)
        }
    }
    
    private var deviationChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Joint Deviations")
                    .font(.headline)
                Spacer()
                if !drill.phases.isEmpty {
                    Picker("Phase", selection: $selectedPhase) {
                        Text("All").tag(nil as DrillPhase?)
                        ForEach(drill.phases, id: \.self) { phase in
                            Text(phase.displayName).tag(phase as DrillPhase?)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            
            Chart {
                ForEach(filteredReports) { report in
                    BarMark(
                        x: .value("Joint", report.joint.displayName),
                        y: .value("Deviation (°)", abs(report.delta))
                    )
                    .foregroundStyle(by: .value("Severity", report.severity.rawValue))
                    .annotation(position: .top) {
                        Text("\(Int(abs(report.delta)))°")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 200)
            .chartForegroundStyleScale([
                "minor": Color.yellow,
                "moderate": Color.orange,
                "major": Color.red
            ])
        }
        .padding()
        .background(.gray.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var filteredReports: [DeviationReport] {
        if let phase = selectedPhase {
            return session.reports.filter { $0.phase == phase }
        }
        return session.reports
    }
    
    private var reportsByPhase: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cue History")
                .font(.headline)
            
            ForEach(drill.phases, id: \.self) { phase in
                let phaseReports = session.reports.filter { $0.phase == phase }
                if !phaseReports.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(phase.displayName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                        
                        ForEach(phaseReports.sorted { abs($0.delta) > abs($1.delta) }) { report in
                            DeviationRow(report: report)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }
    
    private var helpfulVoteSection: some View {
        VStack(spacing: 12) {
            Text("Was this session helpful?")
                .font(.headline)
            
            HStack(spacing: 20) {
                Button {
                    session.helpfulVote = true
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "hand.thumbsup.fill")
                            .font(.system(size: 32))
                        Text("Helpful")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(session.helpfulVote == true ? .green : .gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                
                Button {
                    session.helpfulVote = false
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "hand.thumbsdown.fill")
                            .font(.system(size: 32))
                        Text("Not Helpful")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
                    .background(session.helpfulVote == false ? .red : .gray.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(.gray.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
    }
    
    private var actionsSection: some View {
        HStack(spacing: 16) {
            Button {
                exportCSV()
            } label: {
                Label("Export CSV", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            
            Button {
                // Share with coach (future)
            } label: {
                Label("Share with Coach", systemImage: "person.2")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
    }
    
    private var sportIcon: String {
        session.sport.icon
    }
    
    private var sportColor: Color {
        switch session.sport {
        case .basketball: return .orange
        case .baseball, .softball: return .red
        case .tennis: return .green
        case .golf: return .mint
        case .soccer: return .green
        case .football: return .brown
        case .volleyball: return .yellow
        case .trackField: return .red
        case .swimming: return .blue
        case .weightlifting: return .purple
        case .yoga: return .teal
        case .martialArts: return .red
        }
    }
    
    private var drill: DrillSpec {
        DrillSpec.allDefaultDrills.first { $0.id == session.drillId } ?? DrillSpec(
            id: "free_throw",
            sport: .basketball,
            name: "free_throw",
            displayName: "Free Throw",
            description: "",
            category: .shooting,
            difficulty: .beginner,
            durationSeconds: 120,
            phases: [.setup, .release],
            jointSpecs: [],
            proReferenceName: "",
            proReferenceVideoURL: nil,
            requiredEquipment: [],
            tags: []
        )
    }
    
    private func exportCSV() {
        var csv = DrillSession.csvHeader + "\n"
        csv += session.csvRow() + "\n"
        csvText = csv
        showExportSheet = true
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.weight(.bold))
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.gray.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct DeviationRow: View {
    let report: DeviationReport
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(severityColor)
                .frame(width: 10, height: 10)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(report.cue)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                Text("\(report.joint.displayName): \(Int(report.actualAngle))° target \(Int(report.expectedAngle))°")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text("\(Int(abs(report.delta)))°")
                .font(.title3.weight(.bold))
                .foregroundStyle(severityColor)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(.gray.opacity(0.05), in: RoundedRectangle(cornerRadius: 10))
    }
    
    private var severityColor: Color {
        switch report.severity {
        case .minor: return .yellow
        case .moderate: return .orange
        case .major: return .red
        }
    }
}

#Preview {
    SessionResultsView(
        session: {
            let s = DrillSession(drill: DrillSpec.freeThrow, handedness: .right)
            s.reports = [
                DeviationReport(joint: .rightElbow, expected: 90, actual: 102, cue: "Your right elbow flared 12° — tuck it", phase: .release, confidence: 0.9),
                DeviationReport(joint: .rightKnee, expected: 135, actual: 120, cue: "Your right knee collapsed 15° — bend more", phase: .release, confidence: 0.85),
                DeviationReport(joint: .rightShoulder, expected: 90, actual: 88, cue: "Your right shoulder minor 2°", phase: .release, confidence: 0.95),
                DeviationReport(joint: .rightElbow, expected: 90, actual: 95, cue: "Your right elbow flared 5° at setup — tuck", phase: .setup, confidence: 0.9),
            ]
            return s
        }(),
        onDismiss: {}
    )
}