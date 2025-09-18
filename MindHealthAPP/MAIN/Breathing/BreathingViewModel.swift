//
//  BreathingViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - BreathingModels.swift
import Foundation

// Определяем фазы дыхания и их свойства
enum BreathingPhase: CaseIterable {
    case inhale, hold, exhale
    
    // Текст внутри круга
    var title: String {
        switch self {
        case .inhale: return "Inhale"
        case .hold: return "Hold"
        case .exhale: return "Exhale"
        }
    }
    
    // Инструкция под кругом
    var instruction: String {
        switch self {
        case .inhale: return "Inhale deeply"
        case .hold: return "Hold your breath"
        case .exhale: return "Exhale slowly"
        }
    }
    
    // Длительность каждой фазы
    var duration: TimeInterval {
        switch self {
        case .inhale: return 5.0
        case .hold: return 3.0
        case .exhale: return 5.0
        }
    }
}

// MARK: - BreathingViewModel.swift
import Foundation
import Combine

class BreathingViewModel: ObservableObject {
    
    // MARK: - Published Properties for UI
    @Published var currentPhase: BreathingPhase = .inhale
    @Published var timeRemaining: Int = 5
    @Published var currentRepetition: Int = 0
    @Published var isRunning: Bool = false
    @Published var circleScale: CGFloat = 0.5 // 0.5 - маленький, 1.0 - большой
    
    // MARK: - Constants
    let totalRepetitions = 5
    
    // MARK: - Private Properties
    private var timer: AnyCancellable?
    private var phaseIndex = 0
    
    // MARK: - Control Methods
    func startOrPause() {
        isRunning.toggle()
        if isRunning {
            startTimer()
        } else {
            pauseTimer()
        }
    }
    
    func resetExercise() {
        pauseTimer()
        isRunning = false
        phaseIndex = 0
        currentPhase = .inhale
        currentRepetition = 0
        timeRemaining = Int(currentPhase.duration)
        circleScale = 0.5
    }
    
    // MARK: - Private Timer Logic
    private func startTimer() {
        // Устанавливаем начальное состояние для анимации
        animateCircle()
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.timeRemaining > 1 {
                    self.timeRemaining -= 1
                } else {
                    self.moveToNextPhase()
                }
            }
    }
    
    private func pauseTimer() {
        timer?.cancel()
        timer = nil
    }
    
    private func moveToNextPhase() {
        // Переходим к следующей фазе в цикле
        phaseIndex = (phaseIndex + 1) % BreathingPhase.allCases.count
        currentPhase = BreathingPhase.allCases[phaseIndex]
        
        // Если это начало нового цикла (снова вдох), увеличиваем счетчик повторений
        if currentPhase == .inhale {
            currentRepetition += 1
            if currentRepetition >= totalRepetitions {
                // Упражнение завершено
                resetExercise()
                return
            }
        }
        
        // Сбрасываем таймер и запускаем анимацию для новой фазы
        timeRemaining = Int(currentPhase.duration)
        animateCircle()
    }
    
    private func animateCircle() {
        switch currentPhase {
        case .inhale:
            circleScale = 1.0 // Увеличиваем круг
        case .hold:
            // Масштаб не меняется
            break
        case .exhale:
            circleScale = 0.5 // Уменьшаем круг
        }
    }
}
