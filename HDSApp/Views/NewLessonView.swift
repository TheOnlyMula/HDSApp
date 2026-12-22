//
//  NewLessonView.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 23/12/2026.
//

import SwiftUI

struct NewLessonView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var lessonDuration = 90 // minutes
    @State private var isDurationPickerExpanded = false
    @State private var sameDropOff = false
    
    @State private var pickUpAddress1 = ""
    @State private var pickUpAddress2 = ""
    @State private var pickUpSuburb = ""
    @State private var pickUpState = ""
    @State private var pickUpPostcode = ""
    
    @State private var dropOffAddress1 = ""
    @State private var dropOffAddress2 = ""
    @State private var dropOffSuburb = ""
    @State private var dropOffAusState = ""
    @State private var dropOffPostcode = ""
    
    @State private var attemptedSubmit = false
    
    /// Called with the start time (whole minutes), duration in minutes, pick-up address,
    /// and whether the drop-off address is the same as the pick-up.
    let onSubmit: (_ startsAt: Date, _ durationMinutes: Int, _ pickup: PostalAddress, _ sameDropOff: Bool) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section("Date, Time and Duration") {
                    DatePicker("Date", selection: $date, in: Date.now..., displayedComponents: .date)
                    DatePicker("Time", selection: $date, in: Date.now..., displayedComponents: .hourAndMinute)
                    Button {
                        withAnimation {
                            isDurationPickerExpanded.toggle()
                        }
                    } label: {
                        LabeledContent("Duration") {
                            Text(Duration.seconds(lessonDuration * 60),
                                 format: .units(allowed: [.hours, .minutes], width: .wide))
                                .foregroundStyle(isDurationPickerExpanded ? Color.accentColor : .secondary)
                        }
                    }
                    .tint(.primary)

                    if isDurationPickerExpanded {
                        Picker("Select the lesson Duration", selection: $lessonDuration) {
                            // 1 to 3 hours in 15-minute steps, stored as minutes
                            ForEach(Array(stride(from: 60, through: 180, by: 15)), id: \.self) { minutes in
                                Text(Duration.seconds(minutes * 60),
                                     format: .units(allowed: [.hours, .minutes], width: .wide))
                            }
                        }
                        .pickerStyle(.wheel)
                        .labelsHidden()
                    }
                }
                Section("Pick-up Location") {
                    TextField("Address 1", text: $pickUpAddress1)
                    TextField("Address 2", text: $pickUpAddress2)
                    TextField("Suburb", text: $pickUpSuburb)
                    HStack {
                        TextField("State", text: $pickUpState)
                        TextField("Postcode", text: $pickUpPostcode)
                    }
                }
                Section("Drop-off Location") {
                    Toggle("Same as pick-up", isOn: $sameDropOff.animation())
                    
                    if !sameDropOff {
                        TextField("Address 1", text: $dropOffAddress1)
                        TextField("Address 2", text: $dropOffAddress2)
                        TextField("Suburb", text: $dropOffSuburb)
                        HStack {
                            TextField("State", text: $dropOffAusState)
                            TextField("Postcode", text: $dropOffPostcode)
                        }
                    }
                }
                Section {
                    Button("Send request") {
                        // TODO: implement send lesson request
                        dismiss()
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
            }
            .navigationTitle("Request a lesson")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    NewLessonView { _, _, _, _ in }
}
