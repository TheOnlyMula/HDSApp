import SwiftUI

enum CustomTab: String, CaseIterable {
    case home = "Home"
    case availability = "Availability"
    case settings = "Settings"
    
    var symbol: String {
        switch self {
        case .home: return "house"
        case .availability: return "calendar"
        case .settings: return "gear"
        }
    }
    
    var actionSymbol: String {
        switch self {
        case .home: return "plus"
        case .availability: return "square.and.pencil"
        case .settings: return "square.and.pencil"
        }
    }
    
    var index: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}

struct ContentView: View {
    @State private var activeTab: CustomTab = .home
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = LessonStore()
    @State private var settingsStore = SettingsStore()
    @State private var showingNewLesson = false

    var body: some View {
        Group {
            switch activeTab {
            case .home: LessonView(store: store)
            case .availability: AvailabilityView()
            case .settings: SettingsView(store: settingsStore)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom) {
            GlassEffectContainer(spacing: 10) {
                HStack(spacing: 10) {
                    GeometryReader {
                        CustomTabBar(size: $0.size, activeTab: $activeTab) { tab in
                            VStack(spacing: 3) {
                                Image(systemName: tab.symbol)
                                    .font(.title3)
                                
                                Text(tab.rawValue)
                                    .font(.system(size: 10))
                                    .fontWeight(.medium)
                            }
                            .symbolVariant(.fill)
                            .frame(maxWidth: .infinity)
                        }
                        .glassEffect(.regular.interactive(), in: .capsule)
                    }
                    
                    Button {
                        handleAction(for: activeTab)
                    } label: {
                        ZStack {
                            ForEach(CustomTab.allCases, id: \.rawValue) { tab in
                                Image(systemName: tab.actionSymbol)
                                    .font(.system(size: 22, weight: .medium))
                                    .blurFade(activeTab == tab)
                            }
                        }
                        .frame(width: 55, height: 55)
                        .contentShape(.capsule)
                    }
                    .buttonStyle(.plain)
                    .glassEffect(.regular.interactive(), in: .capsule)
                    .animation(.smooth(duration: 0.55, extraBounce: 0), value: activeTab)
                }
            }
            .frame(height: 55)
            .padding(.horizontal)
        }
        .task { await store.loadIfStale() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await store.loadIfStale() } }
        }
        .sheet(isPresented: $showingNewLesson) {
            NewLessonView { startsAt, duration, pickup, sameDropOff in
                // TODO: call propose_lesson, then await store.load()
            }
        }
    }

    // Performs the action for the floating button next to the tab bar, based on the active tab.
    private func handleAction(for tab: CustomTab) {
        switch tab {
        case .home: showingNewLesson = true
        case .availability, .settings: break // Not implemented yet
        }
    }
}

extension View {
    @ViewBuilder
    func blurFade(_ status: Bool) -> some View {
        self
            .compositingGroup()
            .blur(radius: status ? 0 : 10)
            .opacity(status ? 1 : 0)
    }
}

#Preview {
    ContentView()
}
