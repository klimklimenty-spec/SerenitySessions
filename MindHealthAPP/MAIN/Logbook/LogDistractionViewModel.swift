//
//  LogDistractionViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - LogDistractionViewModel.swift
import Foundation

class LogDistractionViewModel: ObservableObject {
    @Published var description: String = ""
    @Published var feeling: String = ""
    @Published var strategy: String = ""
    @Published var selectedType: DistractionType = .other
    
    var isFormValid: Bool {
        !description.isEmpty
    }
    
    func saveLog() {
        guard isFormValid else { return }
        
        let newLog = DistractionLog(
            id: UUID(),
            date: Date(),
            description: description,
            feeling: feeling.isEmpty ? nil : feeling,
            strategy: strategy.isEmpty ? nil : strategy,
            type: selectedType
        )
        StorageService.shared.addDistraction(newLog)
    }
}
