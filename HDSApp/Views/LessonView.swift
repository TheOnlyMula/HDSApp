//
//  LessonView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 22/12/2026.
//

import SwiftUI

struct LessonView: View {
    let store: LessonStore
    private var lessons: [Lesson] { store.lessons }
    private var addresses: [LessonAddress] { store.lessonAddresses }
    
    @State private var statusFilter: LessonDisplayStatus?
    private var visibleLessons: [Lesson] {
        guard let statusFilter else { return
        sortList(lessons) }
        return sortList(lessons.filter { $0.displayStatus() == statusFilter })
    }
    
    var body: some View {
        NavigationStack {
            List(visibleLessons) { lesson in
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("\(Image(systemName: lesson.displayStatus().symbol)) \(lesson.displayStatus().title)")
                            Spacer()
                            Text(lesson.startsAt..<lesson.endsAt, format: .interval.hour().minute())
                        }
                        HStack {
                            Text("\(Image(systemName: "clock")) \(Duration.seconds(lesson.durationMinutes * 60), format: .units(allowed: [.hours, .minutes], width: .abbreviated))")
                        }
                        ForEach(addresses(for: lesson)) { address in
                            Text("\(Image(systemName: address.addressType.symbol)) \(address.address.formatted)")
                        }
                    }
                    .padding(.vertical, 2)
                } label: {
                    HStack {
                        Text("\(Image(systemName: lesson.displayStatus().symbol))")
                        Text(lesson.startsAt.formatted(date: .complete, time: .omitted))
                    }
                }
            }
            .navigationTitle("Lessons")
            .contentMargins(.top, 0, for: .scrollContent)
            .toolbarTitleDisplayMode(.inlineLarge)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Filter lessons", selection: $statusFilter) {
                            Text("All").tag(nil as LessonDisplayStatus?)
                            ForEach(LessonDisplayStatus.allCases, id: \.self) { status in
                                Label(status.title, systemImage: status.symbol)
                                    .tag(status as LessonDisplayStatus?)
                            }
                        }
                        .pickerStyle(.inline)
                    } label: {
                        Label(statusFilter?.title ?? "All",
                              systemImage: "line.3.horizontal.decrease")
                            .labelStyle(.titleAndIcon)
                    }
                    .accessibilityLabel("Filter lessons")
                    .accessibilityValue(statusFilter?.title ?? "All")
                }
            }
            .refreshable { await store.load() }
            .safeAreaInset(edge: .top) {
                if let message = store.errorMessage {
                    VStack {
                        Text(message)
                        Button("Try again") { Task { await store.load() } }
                            .frame(minHeight: 44)
                            .disabled(store.isLoading)
                    }
                    .padding()
                }
            }
            .overlay {
                if lessons.isEmpty {
                    if store.lastLoaded != nil {
                        ContentUnavailableView("No lessons yet", systemImage: "calendar")
                    } else if store.errorMessage == nil {
                        ProgressView("Loading lessons")
                    }
                } else if visibleLessons.isEmpty, let statusFilter {
                    ContentUnavailableView("No \(statusFilter.title.lowercased()) lessons",
                                           systemImage: statusFilter.symbol)
                }
            }
        }
    }
    
    private func sortList(_ lessons: [Lesson]) -> [Lesson] {
        lessons.sorted { $0.startsAt < $1.startsAt }
    }

    /// The lesson's addresses, pick-up first.
    private func addresses(for lesson: Lesson) -> [LessonAddress] {
        addresses
            .filter { $0.lessonID == lesson.id }
            .sorted { $0.addressType == .pickup && $1.addressType != .pickup }
    }
}


#Preview {
    LessonView(store: LessonStore(lessons: Lesson.samples, lessonAddresses: LessonAddress.samples))
}
