//
//  LogDistractionView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - LogDistractionView.swift
import SwiftUI

#Preview {
    LogDistractionView(isPresented: .constant(true))
}

struct LogDistractionView: View {
    @StateObject private var viewModel = LogDistractionViewModel()
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            VStack {
                HeaderView(title: "Log a Distraction") { isPresented = false }
                
                if #available(iOS 16.0, *) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 24) {
                            TitledTextEditor(title: "What distracted you?*", text: $viewModel.description, placeholder: "Describe what pulled your attention away...")
                            TitledTextEditor(title: "How did you feel?", text: $viewModel.feeling, placeholder: "What emotions came up?")
                            TitledTextEditor(title: "What can you do next time?", text: $viewModel.strategy, placeholder: "Ideas to handle this better in the future...")
                            
                            Text("Common distractions:").font(.headline)
                            TagCloudView(selectedType: $viewModel.selectedType)
                        }
                        .padding(.bottom, 50)
                    }
                    .scrollIndicators(.hidden)
                } else {
                    // Fallback on earlier versions
                }
                
                Button("Save Log") {
                    viewModel.saveLog()
                    isPresented = false
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(!viewModel.isFormValid)
                .opacity(viewModel.isFormValid ? 1.0 : 0.6)
            }
            .foregroundColor(.white)
            .padding()
        }
    }
}


// MARK: - Distraction Subviews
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
                    .frame(minHeight: 80)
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

private struct TagCloudView: View {
    @Binding var selectedType: DistractionType
        
        // --- ИСПРАВЛЕНИЕ ЗДЕСЬ ---
        // Указываем ровно 2 колонки с гибким размером
        let columns: [GridItem] = [
            GridItem(.flexible(), spacing: 12),
            GridItem(.flexible(), spacing: 12)
        ]
    
    var body: some View {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(DistractionType.allCases, id: \.self) { type in
                    Button(action: { selectedType = type }) {
                        // --- ДОБАВЛЯЕМ .frame(maxWidth: .infinity) ---
                        // Это заставит кнопку занять всю доступную ширину колонки
                        Label(type.rawValue, systemImage: type.icon)
                            .frame(maxWidth: .infinity)
                        // ---------------------------------------------
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10) // Немного увеличим вертикальный паддинг
                    .background(selectedType == type ? Color.themeAccent.opacity(0.3) : Color.white.opacity(0.1))
                    .foregroundColor(selectedType == type ? .themeAccent : .white)
                    .cornerRadius(50)
                    .overlay(
                        Capsule().stroke(selectedType == type ? Color.themeAccent : Color.clear, lineWidth: 1.5)
                    )
                    .animation(.easeInOut, value: selectedType) // Добавим анимацию для плавности
                }
            }
        }
}

private struct HeaderView: View {
    let title: String
    let closeAction: () -> Void
    
    var body: some View {
        HStack {
            Text(title).font(.title).bold()
            Spacer()
            Button(action: closeAction) {
                Image(systemName: "xmark").font(.title3).padding(8).background(Color.white.opacity(0.1)).clipShape(Circle())
            }
        }
    }
}
