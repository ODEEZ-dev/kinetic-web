// UI/ContentView.swift
import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Session.startTime, order: .reverse) private var pastSessions: [Session]
    @State private var selectedSport: Sport = .basketball
    @State private var selectedDrill: DrillSpec?
    @State private var showDrillPicker = true
    @State private var handedness: Handedness = .right
    @State private var showHistory = false
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            if showDrillPicker {
                SportPickerView(selectedSport: $selectedSport) { sport in
                    selectedSport = sport
                    showDrillPicker = false
                }
            } else if let drill = selectedDrill {
                CameraView(
                    session: DrillSession(drill: drill, handedness: handedness),
                    drill: drill,
                    handedness: handedness,
                    onComplete: { session in
                        // Save to SwiftData
                        let persistentSession = session.toPersistentSession()
                        modelContext.insert(persistentSession)
                        selectedDrill = nil
                        showDrillPicker = true
                    }
                )
                .ignoresSafeArea()
            } else {
                DrillPickerView(
                    sport: selectedSport,
                    selectedDrill: $selectedDrill,
                    handedness: $handedness,
                    onBack: { showDrillPicker = true }
                )
            }
        }
        .sheet(isPresented: $showHistory) {
            HistoryView(sessions: pastSessions)
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
}

/// Sport selection screen
struct SportPickerView: View {
    @Binding var selectedSport: Sport
    let onSelect: (Sport) -> Void
    
    private let sports = Sport.allCases
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 8) {
                    Text("Kinetic")
                        .font(.largeTitle.weight(.bold))
                    Text("Pick your sport")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 60)
                .padding(.bottom, 32)
                
                // Sport grid
                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(sports) { sport in
                            SportCard(sport: sport, isSelected: sport == selectedSport) {
                                selectedSport = sport
                                onSelect(sport)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                }
                
                Spacer()
            }
        }
    }
}

struct SportCard: View {
    let sport: Sport
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: sport.icon)
                    .font(.system(size: 32))
                    .foregroundStyle(isSelected ? .white : sportColor)
                    .frame(width: 72, height: 72)
                    .background(isSelected ? sportColor : sportColor.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
                
                Text(sport.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(isSelected ? 0.15 : 0.05), radius: isSelected ? 8 : 4, y: 2)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? sportColor : .clear, lineWidth: 2)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(.plain)
    }
    
    private var sportColor: Color {
        switch sport {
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
}

/// Drill picker for selected sport
struct DrillPickerView: View {
    let sport: Sport
    @Binding var selectedDrill: DrillSpec?
    @Binding var handedness: Handedness
    let onBack: () -> Void
    
    private var drills: [DrillSpec] {
        sport.defaultDrills.map { $0.spec(for: handedness) }
    }
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { onBack() } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(.primary)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 2) {
                        Text(sport.displayName)
                            .font(.headline)
                        Text("\(drills.count) drills")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    // Handedness picker
                    Picker("", selection: $handedness) {
                        ForEach(Handedness.allCases) { h in
                            Text(h.displayName).tag(h)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 140)
                }
                .padding()
                .padding(.top, 8)
                
                // Drill cards
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(drills) { drill in
                            DrillCard(drill: drill) {
                                selectedDrill = drill
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
                }
            }
        }
    }
}

struct DrillCard: View {
    let drill: DrillSpec
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: drillIcon)
                        .font(.system(size: 28))
                        .foregroundStyle(.blue)
                        .frame(width: 56, height: 56)
                        .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(drill.displayName)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text(drill.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                
                // Stats row
                HStack(spacing: 16) {
                    Label("\(drill.durationSeconds)s", systemImage: "clock")
                    Label("\(drill.jointSpecs.count) cues", systemImage: "text.bubble")
                    if drill.requiredEquipment.contains(.twoBalls) {
                        Label("2 balls", systemImage: "basketball.fill")
                            .foregroundStyle(.orange)
                    }
                    if drill.difficulty == .advanced || drill.difficulty == .elite {
                        Label(drill.difficulty.displayName, systemImage: "flame.fill")
                            .foregroundStyle(.red)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                
                // Tags
                if !drill.tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(drill.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(.blue.opacity(0.1), in: Capsule())
                            }
                        }
                    }
                }
            }
            .padding(16)
            .background(.white, in: RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
        }
        .buttonStyle(.plain)
    }
    
    private var drillIcon: String {
        switch drill.sport {
        case .basketball: return "basketball.fill"
        case .baseball, .softball: return "baseball.fill"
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
}

/// History list view
struct HistoryView: View {
    let sessions: [Session]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "No Sessions Yet",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Complete a drill to see history")
                    )
                } else {
                    ForEach(sessions) { session in
                        NavigationLink {
                            SessionResultsView(session: session, onDismiss: { dismiss() })
                        } label: {
                            SessionRow(session: session)
                        }
                    }
                    .onDelete { indexSet in
                        // Would need modelContext to delete
                    }
                }
            }
            .navigationTitle("History")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct SessionRow: View {
    let session: Session
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(session.drillName)
                    .font(.headline)
                Spacer()
                Text(session.startTime.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Text(session.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            HStack(spacing: 16) {
                Label("\(Int(session.duration))s", systemImage: "clock")
                Label("\(session.reports.count) cues", systemImage: "text.bubble")
                Label("\(session.majorDeviations) major", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(session.majorDeviations > 0 ? .red : .green)
                if let vote = session.helpfulVote {
                    Label(vote ? "👍" : "👎", systemImage: "hand.thumbsup")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

/// Settings view
struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("hapticFeedback") private var hapticFeedback = true
    @AppStorage("voiceCues") private var voiceCues = true
    @AppStorage("cameraZoom") private var cameraZoom = 1.0
    @AppStorage("preferredSport") private var preferredSportRaw = "basketball"
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Feedback") {
                    Toggle("Haptic on Cue", isOn: $hapticFeedback)
                    Toggle("Voice Cues", isOn: $voiceCues)
                }
                
                Section("Camera") {
                    Slider(value: $cameraZoom, in: 0.5...2.0, step: 0.1) {
                        Text("Zoom")
                    } minimumValueLabel: {
                        Text("0.5x")
                    } maximumValueLabel: {
                        Text("2.0x")
                    }
                }
                
                Section("Defaults") {
                    Picker("Default Sport", selection: $preferredSportRaw) {
                        ForEach(Sport.allCases) { sport in
                            Text(sport.displayName).tag(sport.rawValue)
                        }
                    }
                }
                
                Section("Data") {
                    Button("Export All Sessions (CSV)", systemImage: "square.and.arrow.up") {
                        // Export all
                    }
                    Button("Delete All Data", systemImage: "trash", role: .destructive) {
                        // Confirm delete
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0-beta")
                            .foregroundStyle(.secondary)
                    }
                    Link("Privacy Policy", destination: URL(string: "https://kinetic.app/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://kinetic.app/terms")!)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Session.self, DeviationReport.self], inMemory: true)
}