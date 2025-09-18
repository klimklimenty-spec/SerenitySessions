//
//  StorageService.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - StorageModels.swift
import Foundation
import SwiftUI
// Модель для ответа на вопрос
struct ReflectionAnswer: Codable, Identifiable {
    let id: UUID
    let question: String
    let answer: String
    let date: Date
}



struct ProgressStats {
    var totalFocusMinutes: Int = 0
    var sessionsCompleted: Int = 0
    var sessionsCompletedSuccessfully: Int = 0
    var currentStreak: Int = 0
    var bestStreak: Int = 0
    var distractionsLogged: Int = 0
    var quickResetsUsed: Int = 0 // Пока плейсхолдер
}

// MARK: - Focus Session
struct FocusSession: Codable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    let duration: TimeInterval
    var status: SessionStatus
    var tag: String
    var notes: String?
    var distractionCount: Int
    var focusScore: Double // 0.0 to 1.0
}

enum SessionStatus: String, Codable {
    case completed = "Completed"
    case endedEarly = "Ended Early"
    case relapsed = "Relapsed"
    
    var color: Color {
        switch self {
        case .completed: return .green
        case .endedEarly: return .orange
        case .relapsed: return .red
        }
    }
}

// MARK: - Distraction Log
struct DistractionLog: Codable, Identifiable, Hashable {
    let id: UUID
    let date: Date
    var description: String
    var feeling: String?
    var strategy: String?
    var type: DistractionType
}

enum DistractionType: String, Codable, CaseIterable {
    case notifications = "Notifications"
    case socialMedia = "Social Media"
    case hungerThirst = "Hunger/Thirst"
    case noise = "Noise"
    case thoughts = "Thoughts"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .notifications: return "bell.slash.fill"
        case .socialMedia: return "bubble.left.and.bubble.right.fill"
        case .hungerThirst: return "cup.and.saucer.fill"
        case .noise: return "speaker.wave.3.fill"
        case .thoughts: return "brain.head.profile"
        case .other: return "ellipsis"
        }
    }
}

// Сервис для централизованной работы с UserDefaults
class StorageService {
    
    static let shared = StorageService()
    private init() {
//        // Добавляем моковые данные, если хранилища пусты, для демонстрации
//        if loadSessions().isEmpty && loadDistractions().isEmpty {
//            saveSessions(MockData.sessions)
//            saveDistractions(MockData.distractions)
//        }
    }
    
    private let reflectionAnswersKey = "reflectionAnswersKey"
    private let sessionsKey = "focusSessionsKey"
    private let distractionsKey = "distractionsKey"
    
    // MARK: - Reflection Answers
    
    func saveAnswer(_ answer: ReflectionAnswer) {
        var allAnswers = loadAnswers()
        allAnswers.append(answer)
        
        do {
            let data = try JSONEncoder().encode(allAnswers)
            UserDefaults.standard.set(data, forKey: reflectionAnswersKey)
        } catch {
            print("Failed to save answers: \(error)")
        }
    }
    
    func loadAnswers() -> [ReflectionAnswer] {
        guard let data = UserDefaults.standard.data(forKey: reflectionAnswersKey) else { return [] }
        
        do {
            return try JSONDecoder().decode([ReflectionAnswer].self, from: data)
        } catch {
            print("Failed to load answers: \(error)")
            return []
        }
    }
    
    
    
    // MARK: - Focus Sessions
    func saveSessions(_ sessions: [FocusSession]) {
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: sessionsKey)
        }
    }
    
    func loadSessions() -> [FocusSession] {
        guard let data = UserDefaults.standard.data(forKey: sessionsKey),
              let sessions = try? JSONDecoder().decode([FocusSession].self, from: data) else {
            return []
        }
        return sessions.sorted { $0.date > $1.date }
    }
    
    func deleteSession(withId id: UUID) {
        var sessions = loadSessions()
        sessions.removeAll { $0.id == id }
        saveSessions(sessions)
    }
    
    // MARK: - Distraction Logs
    func saveDistractions(_ distractions: [DistractionLog]) {
        if let data = try? JSONEncoder().encode(distractions) {
            UserDefaults.standard.set(data, forKey: distractionsKey)
        }
    }
    
    func addDistraction(_ distraction: DistractionLog) {
        var distractions = loadDistractions()
        distractions.append(distraction)
        saveDistractions(distractions)
    }
    
    func loadDistractions() -> [DistractionLog] {
        guard let data = UserDefaults.standard.data(forKey: distractionsKey),
              let distractions = try? JSONDecoder().decode([DistractionLog].self, from: data) else {
            return []
        }
        return distractions.sorted { $0.date > $1.date }
    }
    
    func deleteDistraction(withId id: UUID) {
        var distractions = loadDistractions()
        distractions.removeAll { $0.id == id }
        saveDistractions(distractions)
    }
    
    func resetAllData() {
            // Удаляем все ключи, связанные с прогрессом
            UserDefaults.standard.removeObject(forKey: sessionsKey)
            UserDefaults.standard.removeObject(forKey: distractionsKey)
            
            // TODO: Если у вас есть другие ключи для сброса, добавьте их сюда
            // Например, ответы на вопросы рефлексии
            // UserDefaults.standard.removeObject(forKey: reflectionAnswersKey)
            
            print("All progress data has been reset.")
        }
    
}


// MARK: - MockData.swift
import Foundation

struct MockData {
    static let sessions: [FocusSession] = [
        FocusSession(id: UUID(), date: Date(), duration: 45 * 60, status: .completed, tag: "Work", notes: "Good focus session overall. The first 30 minutes were very productive. Need to turn off notifications for better concentration next time.", distractionCount: 3, focusScore: 0.93),
        FocusSession(id: UUID(), date: Date().addingTimeInterval(-4 * 3600), duration: 25 * 60, status: .endedEarly, tag: "Study", distractionCount: 5, focusScore: 0.75),
        FocusSession(id: UUID(), date: Date().addingTimeInterval(-24 * 3600), duration: 30 * 60, status: .relapsed, tag: "Creative", distractionCount: 8, focusScore: 0.50)
    ]
    
    static let distractions: [DistractionLog] = [
        DistractionLog(id: UUID(), date: Date().addingTimeInterval(-60 * 5), description: "Social media notification interrupted my work session", feeling: "Annoyed", strategy: "Put phone on silent", type: .notifications),
        DistractionLog(id: UUID(), date: Date().addingTimeInterval(-5 * 3600), description: "Got lost in thought about weekend plans", type: .thoughts),
        DistractionLog(id: UUID(), date: Date().addingTimeInterval(-25 * 3600), description: "Noise from construction outside", type: .noise)
    ]
}
