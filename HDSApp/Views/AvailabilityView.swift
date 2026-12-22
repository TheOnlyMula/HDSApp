//
//  AvailabilityView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 27/12/2026.
//

import SwiftUI

/// A fixed Monday–Sunday week grid where users will mark their recurring unavailabilities.
struct AvailabilityView: View {
    /// The unavailable slots to draw on the grid.
    var unavailabilities: [RecurringUnavailability] = []

    /// Vertical space for one hour of the day.
    private let hourHeight: CGFloat = 48
    /// Width of the time labels on the left.
    private let timeColumnWidth: CGFloat = 52
    private let today = DayOfWeek(.now)

    var body: some View {
        VStack(spacing: 0) {
            dayHeader
            Rectangle().fill(.separator).frame(height: 0.5)

            ScrollViewReader { proxy in
                ScrollView {
                    HStack(alignment: .top, spacing: 0) {
                        timeColumn
                        ZStack(alignment: .top) {
                            hourGridLines
                            dayColumns
                        }
                    }
                    // Leaves room for the first hour label, which sits on the top grid line.
                    .padding(.vertical, 8)
                }
                // Start the view around the working day rather than midnight.
                .onAppear { proxy.scrollTo(7, anchor: .top) }
            }
        }
        .navigationTitle("Availability")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header

    /// Day names across the top; stays fixed while the hours scroll.
    private var dayHeader: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: timeColumnWidth, height: 1)
            ForEach(DayOfWeek.allCases, id: \.self) { day in
                Text(String(day.title.prefix(3)))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(day == today ? Color.accentColor : .secondary)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(day.title)
            }
        }
        .padding(.vertical, 10)
        .background(.bar)
    }

    // MARK: - Grid

    /// Hour labels down the left, each centred on its grid line.
    private var timeColumn: some View {
        VStack(spacing: 0) {
            ForEach(0..<24, id: \.self) { hour in
                Text(hourLabel(hour))
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .padding(.trailing, 6)
                    .frame(width: timeColumnWidth, height: hourHeight, alignment: .topTrailing)
                    .offset(y: -6)
                    .id(hour)
            }
        }
    }

    /// A solid line on each hour and a fainter one on each half hour.
    private var hourGridLines: some View {
        VStack(spacing: 0) {
            ForEach(0..<24, id: \.self) { _ in
                VStack(spacing: 0) {
                    Rectangle().fill(.separator).frame(height: 0.5)
                    Spacer(minLength: 0)
                    Rectangle().fill(.separator.opacity(0.4)).frame(height: 0.5)
                    Spacer(minLength: 0)
                }
                .frame(height: hourHeight)
            }
            Rectangle().fill(.separator).frame(height: 0.5)
        }
    }

    /// One column per day, holding that day's unavailable blocks.
    private var dayColumns: some View {
        HStack(spacing: 0) {
            ForEach(DayOfWeek.allCases, id: \.self) { day in
                ZStack(alignment: .top) {
                    Color.clear
                    ForEach(unavailabilities.filter { $0.dayOfWeek == day }) { slot in
                        UnavailabilityBlock(slot: slot)
                            .frame(height: yPosition(of: slot.endsAt) - yPosition(of: slot.startsAt))
                            .padding(.top, yPosition(of: slot.startsAt))
                            .padding(.horizontal, 2)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: hourHeight * 24)
                .background(day == today ? Color.accentColor.opacity(0.05) : .clear)
                .overlay(alignment: .leading) {
                    Rectangle().fill(.separator).frame(width: 0.5)
                }
            }
        }
    }

    // MARK: - Helpers

    /// Vertical offset of a time from the top of the grid.
    private func yPosition(of time: TimeOfDay) -> CGFloat {
        CGFloat(time.secondsSinceMidnight) / 3600 * hourHeight
    }

    /// A locale-aware hour label, e.g. "9 AM" or "09".
    private func hourLabel(_ hour: Int) -> String {
        TimeOfDay(hour: hour, minute: 0).date(on: .now)?.formatted(.dateTime.hour()) ?? ""
    }
}

/// A shaded block marking a time the user isn't available.
private struct UnavailabilityBlock: View {
    let slot: RecurringUnavailability

    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.red.opacity(0.18))
            .overlay(alignment: .leading) {
                Rectangle().fill(.red).frame(width: 3)
            }
            .overlay(alignment: .topLeading) {
                Text(label(for: slot.startsAt))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.red)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.leading, 5)
                    .padding(.top, 3)
                    .padding(.trailing, 2)
            }
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .accessibilityElement()
            .accessibilityLabel("Unavailable \(slot.dayOfWeek.title), \(label(for: slot.startsAt)) to \(label(for: slot.endsAt))")
    }

    private func label(for time: TimeOfDay) -> String {
        time.date(on: .now)?.formatted(date: .omitted, time: .shortened) ?? ""
    }
}

// MARK: - Preview

private extension RecurringUnavailability {
    static let previewSamples: [RecurringUnavailability] = [
        .init(userID: Lesson.sampleStudentID, dayOfWeek: .monday,
              startsAt: TimeOfDay(hour: 9, minute: 0), endsAt: TimeOfDay(hour: 12, minute: 0)),
        .init(userID: Lesson.sampleStudentID, dayOfWeek: .wednesday,
              startsAt: TimeOfDay(hour: 13, minute: 30), endsAt: TimeOfDay(hour: 17, minute: 0)),
        .init(userID: Lesson.sampleStudentID, dayOfWeek: .friday,
              startsAt: TimeOfDay(hour: 8, minute: 0), endsAt: TimeOfDay(hour: 10, minute: 30)),
        .init(userID: Lesson.sampleStudentID, dayOfWeek: .saturday,
              startsAt: TimeOfDay(hour: 10, minute: 0), endsAt: TimeOfDay(hour: 14, minute: 0)),
    ]
}

#Preview {
    NavigationStack {
        AvailabilityView(unavailabilities: RecurringUnavailability.previewSamples)
    }
}
