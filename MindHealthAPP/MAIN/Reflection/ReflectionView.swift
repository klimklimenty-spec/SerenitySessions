//
//  ReflectionView.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - ReflectionView.swift
import SwiftUI

#Preview {
    ReflectionView()
}

struct ReflectionView: View {
    
    @StateObject private var viewModel = ReflectionViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HeaderView { presentationMode.wrappedValue.dismiss()}
                
                if let question = viewModel.currentQuestion {
                    if #available(iOS 15.0, *) {
                        QuestionContentView(
                            question: question,
                            thoughtText: $viewModel.thoughtText,
                            onNext: viewModel.nextQuestion,
                            onDone: {
                                viewModel.nextQuestion() // Сохраняем последний ответ
                                // isPresented = false
                            }
                        )
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    } else {
                        // Fallback on earlier versions
                    }
                } else if viewModel.allQuestionsAnsweredToday {
                    CompletionView { presentationMode.wrappedValue.dismiss() }
                        .transition(.scale.combined(with: .opacity))
                }
                
                Spacer()
            }
            .padding()
            .animation(.easeInOut, value: viewModel.currentQuestion)
        }
    }
}

// MARK: - Subviews for ReflectionView

private struct HeaderView: View {
    let closeAction: () -> Void
    
    var body: some View {
        HStack {
            Text("Quick Reflection")
                .font(.title).bold()
            Spacer()
            Button(action: closeAction) {
                Image(systemName: "xmark")
                    .font(.title3)
                    .padding(8)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
        }
        .foregroundColor(.white)
    }
}

@available(iOS 15.0, *)
private struct QuestionContentView: View {
    let question: String
    @Binding var thoughtText: String
    let onNext: () -> Void
    let onDone: () -> Void
    @FocusState private var isTextFieldFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            // Карточка с вопросом
            VStack {
                Text(question)
                    .font(.title3).bold()
                    .multilineTextAlignment(.center)
                    .frame(height: 90)
                    .foregroundStyle(.white)
                
                Capsule()
                    .fill(Color.themeAccent)
                    .frame(width: 50, height: 4)
                    .padding(.top, 4)
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            
            // Поле для ввода
            ZStack(alignment: .bottomTrailing) {
                if #available(iOS 16.0, *) {
                    TextEditor(text: $thoughtText)
                        .focused($isTextFieldFocused)
                        .scrollContentBackground(.hidden) // Убирает фон в iOS 16+
                        .padding()
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(20)
                        .frame(minHeight: 100, maxHeight: 200)
                        .foregroundStyle(.white)
                } else {
                    // Fallback on earlier versions
                }
                
                if thoughtText.isEmpty {
                    VStack {
                        HStack {
                            Text("Your thought...")
                                .foregroundColor(.textSecondary)
                                .allowsHitTesting(false)
                            
                            Spacer()
                        }
                       
                        Spacer()
                    }
                    .padding(.top, 23)
                    .padding(.leading, 20)
                    .frame(minHeight: 100, maxHeight: 200)
                }
                
                Text("Not saved")
                    .font(.caption)
                    .foregroundColor(.textSecondary.opacity(0.5))
                    .padding([.bottom, .trailing], 12)
            }
            
            // Информационная плашка
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.themeAccent)
                Text("Taking a moment to reflect can help reset your attention.")
                    .foregroundStyle(.white)
                    .font(.subheadline)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            
            // Кнопки
            VStack(spacing: 12) {
                Button(action: onNext) {
                    Text("Next Question")
                }
                .buttonStyle(PrimaryButtonStyle())
                
                Button(action: onDone) {
                    Text("Done")
                }
                .buttonStyle(SecondaryButtonStyle())
            }
        }
    }
}

private struct CompletionView: View {
    let onDone: () -> Void
    
    var body: some View {
        if #available(iOS 15.0, *) {
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text("All done for today!")
                    .font(.title).bold()
                
                Text("You've completed all reflection questions. Come back tomorrow for more.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.textSecondary)
                
                Spacer()
                
                Button("Done", action: onDone)
                    .buttonStyle(PrimaryButtonStyle())
            }
            .foregroundStyle(.white)
        } else {
            // Fallback on earlier versions
        }
    }
}

// MARK: - Button Styles
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.themeAccent)
            .foregroundColor(.themeBackground)
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .foregroundColor(.textSecondary)
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}
