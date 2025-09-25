//
//  SessionSummaryView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - SessionSummaryView.swift
import SwiftUI

struct SessionSummaryView: View {
    
    @ObservedObject var viewModel: FocusViewModel
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            
            VStack {
                HeaderView(title: "Session Complete!")
                
                ScrollView {
                    VStack(spacing: 24) {
                        SummaryStat(label: "Total Time", value: formatDuration(viewModel.completedSession?.duration))
                        SummaryStat(label: "Distractions", value: "\(viewModel.completedSession?.distractionCount ?? 0)")
                        
                        TitledTextEditor(
                            title: "Session Notes",
                            text: $viewModel.sessionNotes,
                            placeholder: "How did it go? Any thoughts for next time?"
                        )
                    }
                }
                
                Button("Done") {
                    viewModel.saveNotesAndDismissSummary()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .foregroundColor(.white)
            .padding()
        }
    }
    
    private func formatDuration(_ duration: TimeInterval?) -> String {
        guard let duration = duration else { return "00:00" }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return "\(minutes)m \(seconds)s"
    }
}

// MARK: - Summary Subviews
private struct HeaderView: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(.title).bold()
            .padding(.bottom)
    }
}

private struct SummaryStat: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(.themeAccent)
            Text(label)
                .font(.headline)
                .foregroundColor(.textSecondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
}

// Переиспользуем компонент из LogDistractionView
private struct TitledTextEditor: View {
    let title: String
    @Binding var text: String
    let placeholder: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title).font(.headline)
            if #available(iOS 16.0, *) {
                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(minHeight: 100)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(15)
                    .overlay(
                        text.isEmpty ? Text(placeholder).foregroundColor(.textSecondary).padding(16).allowsHitTesting(false) : nil,
                        alignment: .topLeading
                    )
            } else {
                // Fallback on earlier versions
            }
        }
    }
}
