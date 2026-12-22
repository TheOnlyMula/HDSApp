//
//  LessonStore.swift
//  HDSApp
//
//  Created by Multazim Mesbah on 26/12/2026.
//

import Foundation
import Observation
import Supabase

@Observable
final class LessonStore {
    private(set) var lessons: [Lesson]
    private(set) var lessonAddresses: [LessonAddress]
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var lastLoaded: Date?
    
    init(lessons: [Lesson] = [], lessonAddresses: [LessonAddress] = []) {
        self.lessons = lessons
        self.lessonAddresses = lessonAddresses
    }
    
    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            async let newLessons: [Lesson] = supabase
                .from(Lesson.tableName)
                .select()
                .order("starts_at", ascending: false)
                .execute()
                .value
            async let newLessonAddresses: [LessonAddress] = supabase
                .from(LessonAddress.tableName)
                .select()
                .execute()
                .value
            
            (lessons, lessonAddresses) = try await (newLessons, newLessonAddresses)
            lastLoaded = .now
            errorMessage = nil
        } catch {
            guard !Task.isCancelled else { return }
            print("Loading lessons failed:", error)
            errorMessage = "We couldn't load your lessons. Check your internet connection and try again"
        }
    }
    
    func loadIfStale() async {
        if let lastLoaded, Date.now.timeIntervalSince(lastLoaded) < 60 { return }
        await load() 
    }
}
