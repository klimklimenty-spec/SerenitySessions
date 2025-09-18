//
//  LogbookViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - LogbookViewModel.swift
import Foundation

class LogbookViewModel: ObservableObject {
    @Published var sessions: [FocusSession] = []
    @Published var distractions: [DistractionLog] = []
    
    func refreshData() {
        sessions = StorageService.shared.loadSessions()
        distractions = StorageService.shared.loadDistractions()
    }
    
    func deleteSession(_ session: FocusSession) {
        StorageService.shared.deleteSession(withId: session.id)
        refreshData()
    }
}
