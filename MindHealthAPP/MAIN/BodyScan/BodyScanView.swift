//
//  BodyScanView.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - BodyScanView.swift
import SwiftUI

struct BodyScanView: View {
    
    @StateObject private var viewModel = BodyScanViewModel()
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            
            VStack(spacing: 24) {
                HeaderView { presentationMode.wrappedValue.dismiss() }
                
                // Изображение тела
                BodyImageView(highlightedPartIndex: viewModel.currentStepIndex)
                
                // Карточка с инструкцией
                InstructionCardView(step: viewModel.currentStep)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .id(viewModel.currentStep.id) // Ключ для анимации
                
                Spacer()
                
                // Индикатор прогресса
                ProgressIndicator(
                    stepCount: viewModel.steps.count,
                    currentIndex: viewModel.currentStepIndex
                )
                
                // Кнопки навигации
                NavigationButtons(
                    isFirstStep: viewModel.isFirstStep,
                    isLastStep: viewModel.isLastStep,
                    onPrevious: viewModel.goToPreviousStep,
                    onNext: viewModel.goToNextStep,
                    onDone: { presentationMode.wrappedValue.dismiss() }
                )
            }
            .padding()
            .animation(.easeInOut, value: viewModel.currentStepIndex)
        }
    }
}


// MARK: - Subviews for BodyScanView

private struct HeaderView: View {
    let closeAction: () -> Void
    
    var body: some View {
        HStack {
            Text("Body Scan")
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

private struct BodyImageView: View {
    let highlightedPartIndex: Int
    
    var body: some View {
        // Здесь мы можем использовать ваше изображение.
        // Я использую SF Symbol как плейсхолдер.
        Image(systemName: "figure.stand")
            .font(.system(size: 100))
            .foregroundColor(.white.opacity(0.5))
            .overlay(
                // Этот оверлей можно будет заменить на ваше изображение с подсветкой,
                // если вы подготовите 5 разных картинок.
                // Пока это просто демонстрация.
                Circle()
                    .fill(Color.themeAccent.opacity(0.7))
                    .frame(width: 50, height: 50)
                    .blur(radius: 20)
                    .offset(y: highlightedPartOffsetY())
                    .animation(.easeInOut, value: highlightedPartIndex)
            )
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
    }
    
    // Рассчитывает смещение для "подсветки"
    private func highlightedPartOffsetY() -> CGFloat {
        switch highlightedPartIndex {
        case 0: return 60 // Feet
        case 1: return 40 // Legs
        case 2: return 20 // Abdomen
        case 3: return 0 // Arms
        case 4: return -30 // Head
        default: return 0
        }
    }
}

private struct InstructionCardView: View {
    let step: BodyScanStep
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(step.title)
                .font(.headline)
                .foregroundColor(.themeAccent)
            
            Text(step.instruction)
                .foregroundColor(.textSecondary)
                .frame(height: 150)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
}

private struct ProgressIndicator: View {
    let stepCount: Int
    let currentIndex: Int
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<stepCount, id: \.self) { index in
                Capsule()
                    .fill(index == currentIndex ? Color.themeAccent : Color.white.opacity(0.2))
                    .frame(height: 5)
            }
        }
    }
}

// В файле BodyScanView.swift

// ▼▼▼ ЗАМЕНИТЕ СТАРУЮ СТРУКТУРУ НА ЭТУ ▼▼▼
private struct NavigationButtons: View {
    let isFirstStep: Bool
    let isLastStep: Bool
    let onPrevious: () -> Void
    let onNext: () -> Void
    let onDone: () -> Void
    
    var body: some View {
        HStack {
            // Кнопка "Previous"
            Button(action: onPrevious) {
                Label("Previous", systemImage: "chevron.left")
            }
            .buttonStyle(SecondaryButtonStyle())
            .opacity(isFirstStep ? 0.5 : 1.0)
            .disabled(isFirstStep)
            
            Spacer()
            
            // Кнопка "Next" / "Done"
            Button(action: isLastStep ? onDone : onNext) {
                // Вместо кастомных модификаторов используем HStack
                if isLastStep {
                    Text("Done")
                } else {
                    HStack(spacing: 4) {
                        Text("Next")
                        Image(systemName: "chevron.right")
                    }
                }
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }
}


#Preview {
    BodyScanView()
}
