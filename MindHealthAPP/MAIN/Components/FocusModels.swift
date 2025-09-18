//
//  FocusModels.swift
//  MindHealthAPP
//
//  Created by D K on 23.07.2025.
//

// MARK: - FocusModels.swift
import Foundation

// Состояния, в которых может находиться таймер
enum TimerState {
    case idle, running, paused
}

// Фазы сессии
enum FocusPhase: String {
    case focus = "Focus Time"
    case shortBreak = "Short Break"
    case longBreak = "Long Break"
}
