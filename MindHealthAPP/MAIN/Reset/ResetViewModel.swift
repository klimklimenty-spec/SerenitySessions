//
//  ResetViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - ResetModels.swift
import Foundation

struct ResetActivity: Identifiable {
    let id = UUID()
    let title: String
    
    // ВАЖНО: Убедитесь, что названия иконок в Assets.xcassets
    // в точности соответствуют этим строкам
    let iconName: String
}

class ResetViewModel: ObservableObject {
    @Published var activities: [ResetActivity] = [
        ResetActivity(title: "Mindful\nBreathing", iconName: "icon_breathing"),
        ResetActivity(title: "Quick\nReflection", iconName: "icon_reflection"),
        ResetActivity(title: "Body\nScan", iconName: "icon_scan")
    ]
}
