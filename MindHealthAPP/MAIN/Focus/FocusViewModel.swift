//
//  FocusViewModel.swift
//  MindHealthAPP
//


// MARK: - FocusViewModel.swift
import Foundation
import Combine
import SwiftUI

class FocusViewModel: ObservableObject {
    
    // MARK: - Published UI State
    @Published var timeRemaining: TimeInterval = 25 * 60
    @Published var timerState: TimerState = .idle
    @Published var currentPhase: FocusPhase = .focus
    
    // MARK: - Session Data
    @Published var distractionCount: Int = 0
    @Published var sessionNotes: String = ""
    
    // MARK: - Modal Presentation State
    @Published var isLoggingDistraction: Bool = false
    @Published var isShowingSummary: Bool = false
    @Published var completedSession: FocusSession?
    
    // MARK: - Private Properties
    private var timer: AnyCancellable?
    private var initialDuration: TimeInterval = 25 * 60
    
    // MARK: - Computed Properties
    var timeString: String {
        let minutes = Int(timeRemaining) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    var progress: Double {
        guard initialDuration > 0 else { return 0 }
        return 1.0 - (timeRemaining / initialDuration)
    }
    
    var mainButtonTitle: String {
        switch timerState {
        case .idle: return "Start"
        case .running: return "Pause"
        case .paused: return "Resume"
        }
    }
    
    // MARK: - Public Control Methods
    
    func handleMainButtonTap() {
        switch timerState {
        case .idle, .paused:
            startTimer()
        case .running:
            pauseTimer()
        }
    }
    
    func endSession() {
        finishSession(status: .endedEarly)
    }
    
    func logDistraction() {
        distractionCount += 1
        isLoggingDistraction = true
    }
    
    func setTime(minutes: Int) {
        guard timerState == .idle else { return }
        let newDuration = TimeInterval(minutes * 60)
        self.initialDuration = newDuration
        self.timeRemaining = newDuration
    }
    
    func saveNotesAndDismissSummary() {
        // Обновляем заметки для последней сессии
        guard let sessionId = completedSession?.id else {
            resetForNewSession()
            return
        }
        
        var allSessions = StorageService.shared.loadSessions()
        if let index = allSessions.firstIndex(where: { $0.id == sessionId }) {
            allSessions[index].notes = sessionNotes.isEmpty ? nil : sessionNotes
            StorageService.shared.saveSessions(allSessions)
        }
        
        resetForNewSession()
    }
    
    // MARK: - Private Logic
    
    private func finishSession(status: SessionStatus) {
        pauseTimer()
        
        let actualDuration = initialDuration - timeRemaining
        
        // Создаем новую сессию
        let newSession = FocusSession(
            id: UUID(),
            date: Date(),
            duration: actualDuration,
            status: status,
            tag: "Work", // TODO: Добавить возможность выбора тега
            notes: nil,
            distractionCount: distractionCount,
            focusScore: calculateFocusScore()
        )
        
        // Сохраняем сессию
        var allSessions = StorageService.shared.loadSessions()
        allSessions.append(newSession)
        StorageService.shared.saveSessions(allSessions)
        
        // Готовимся к показу окна с результатами
        self.completedSession = newSession
        self.isShowingSummary = true
    }
    
    private func resetForNewSession() {
        timerState = .idle
        timeRemaining = initialDuration
        distractionCount = 0
        sessionNotes = ""
        isShowingSummary = false
        completedSession = nil
    }
    
    private func calculateFocusScore() -> Double {
        guard initialDuration > 0 else { return 1.0 }
        let timeRatio = (initialDuration - timeRemaining) / initialDuration
        let distractionPenalty = Double(distractionCount) * 0.05 // -5% за каждое отвлечение
        return max(0, timeRatio - distractionPenalty) // Убеждаемся, что счет не уходит в минус
    }
    
    private func startTimer() {
        timerState = .running
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                } else {
                    self.finishSession(status: .completed)
                }
            }
    }
    
    private func pauseTimer() {
        timer?.cancel()
        timer = nil
        if timerState == .running {
            timerState = .paused
        }
    }
}
