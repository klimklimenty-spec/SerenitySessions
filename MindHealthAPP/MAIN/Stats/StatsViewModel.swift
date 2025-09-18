//
//  StatsViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - StatsViewModel.swift
import Foundation
import StoreKit
import SwiftUI

class StatsViewModel: ObservableObject {
    
    @Published var stats = ProgressStats()
    
    func refreshStats() {
        let sessions = StorageService.shared.loadSessions()
        let distractions = StorageService.shared.loadDistractions()
        
        var newStats = ProgressStats()
        
        newStats.totalFocusMinutes = Int(sessions.reduce(0) { $0 + $1.duration } / 60)
        newStats.sessionsCompleted = sessions.count
        newStats.sessionsCompletedSuccessfully = sessions.filter { $0.status == .completed }.count
        newStats.distractionsLogged = distractions.count
        
        // Расчет стрейков - самая сложная часть
        let streaks = calculateStreaks(from: sessions)
        newStats.currentStreak = streaks.current
        newStats.bestStreak = streaks.best
        
        // TODO: Когда будет реализовано сохранение Quick Resets, обновить эту логику
        newStats.quickResetsUsed = 0 // Пока плейсхолдер
        
        self.stats = newStats
    }
    
    func resetProgress() {
        StorageService.shared.resetAllData()
        refreshStats() // Обновляем UI, чтобы все стало по нулям
    }
    
    // MARK: - Actions
    func rateApp() {
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: scene)
        }
    }
    
    // MARK: - Streak Calculation Logic
    private func calculateStreaks(from sessions: [FocusSession]) -> (current: Int, best: Int) {
        guard !sessions.isEmpty else { return (0, 0) }

        // 1. Получаем уникальные дни, когда были сессии, и сортируем их
        let uniqueDates = Set(sessions.map { Calendar.current.startOfDay(for: $0.date) })
        let sortedDates = Array(uniqueDates).sorted()
        
        guard !sortedDates.isEmpty else { return (0, 0) }
        
        var bestStreak = 0
        var currentStreak = 0
        
        if sortedDates.count == 1 {
            // Если всего один день, стрейк равен 1 (если это сегодня или вчера)
            bestStreak = 1
        } else {
            for i in 0..<sortedDates.count {
                if i == 0 {
                    currentStreak = 1 // Начинаем с первого дня
                } else {
                    let dayBefore = Calendar.current.date(byAdding: .day, value: -1, to: sortedDates[i])!
                    if sortedDates[i-1] == dayBefore {
                        // Дни идут подряд
                        currentStreak += 1
                    } else {
                        // Серия прервалась
                        currentStreak = 1
                    }
                }
                if currentStreak > bestStreak {
                    bestStreak = currentStreak
                }
            }
        }
        
        // 2. Проверяем, является ли последний стрейк текущим
        guard let lastSessionDate = sortedDates.last else { return (0, bestStreak) }
        
        if Calendar.current.isDateInToday(lastSessionDate) || Calendar.current.isDateInYesterday(lastSessionDate) {
             // Текущий стрейк актуален
            return (currentStreak, bestStreak)
        } else {
            // Последняя сессия была давно, текущий стрейк равен 0
            return (0, bestStreak)
        }
    }
}
