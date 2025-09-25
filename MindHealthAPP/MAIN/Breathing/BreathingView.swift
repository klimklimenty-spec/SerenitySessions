//
//  BreathingView.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - BreathingView.swift
import SwiftUI

#Preview {
    BreathingView()
}

struct BreathingView: View {
    
    @StateObject private var viewModel = BreathingViewModel()
    @Environment(\.presentationMode) var presentationMode
   // @Binding var isPresented: Bool // Для закрытия окна
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            
            VStack {
                HeaderView {
                    viewModel.resetExercise()
                    presentationMode.wrappedValue.dismiss()
                   // isPresented = false
                }
                
                Spacer()
                
                BreathingCircleView(
                    phaseTitle: viewModel.currentPhase.title,
                    scale: viewModel.circleScale,
                    animationDuration: viewModel.currentPhase.duration
                )
                
                InstructionView(
                    instruction: viewModel.currentPhase.instruction,
                    timeRemaining: viewModel.timeRemaining
                )
                
                RepetitionIndicator(
                    total: viewModel.totalRepetitions,
                    completed: viewModel.currentRepetition
                )
                
                Text("Focus on your breath and clear your mind\nFeel the air fill your lungs")
                    .font(.subheadline)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .frame(height: 40)
                
                
                Spacer()
                
                ControlButtons(isRunning: viewModel.isRunning) {
                    viewModel.startOrPause()
                }
            }
            .padding()
        }
        .onDisappear {
            // Убеждаемся, что таймер остановлен, когда View исчезает
            viewModel.resetExercise()
        }
    }
}

// MARK: - Subviews for BreathingView

private struct HeaderView: View {
    let closeAction: () -> Void
    
    var body: some View {
        HStack {
            if #available(iOS 16.0, *) {
                Text("Mindful Breathing")
                    .font(.title).bold()
                    .foregroundStyle(.white)
            } else {
                // Fallback on earlier versions
            }
            Spacer()
            Button(action: closeAction) {
                if #available(iOS 15.0, *) {
                    Image(systemName: "xmark")
                        .font(.title3)
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                        .foregroundStyle(.white)
                } else {
                    // Fallback on earlier versions
                }
            }
        }
        .foregroundColor(.white)
    }
}

private struct BreathingCircleView: View {
    let phaseTitle: String
    let scale: CGFloat
    let animationDuration: TimeInterval
    
    var body: some View {
        ZStack {
           
            // Анимированный круг
            ZStack {
                Circle().stroke(Color.white.opacity(0.1), lineWidth: 15)
                Circle().stroke(Color.themeAccent.opacity(0.3), lineWidth: 15)
                    .frame(width: 210, height: 210)
                
                if #available(iOS 16.0, *) {
                    Text(phaseTitle)
                        .font(.largeTitle).bold()
                        .foregroundStyle(.white)
                } else {
                    // Fallback on earlier versions
                }
            }
            .scaleEffect(scale)
            .animation(.easeInOut(duration: animationDuration), value: scale)
        }
        .font(.subheadline).foregroundColor(.themeAccent)
        .frame(width: 250, height: 250)
    }
}

private struct InstructionView: View {
    let instruction: String
    let timeRemaining: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Text(instruction)
                .font(.title).bold()
                .foregroundColor(.themeAccent)
            
            if #available(iOS 16.0, *) {
                Text("\(timeRemaining)")
                    .font(.system(size: 70, weight: .bold))
                    .contentTransition(.numericText()) // Плавная смена цифр
                    .foregroundStyle(.white)
            } else {
                // Fallback on earlier versions
            }
            
            Text("seconds")
                .font(.headline)
                .foregroundColor(.textSecondary)
        }
    }
}

private struct RepetitionIndicator: View {
    let total: Int
    let completed: Int
    
    var body: some View {
        VStack {
            Text("Repeat \(total) times")
                .font(.subheadline)
                .foregroundColor(.white)
            
            HStack(spacing: 8) {
                ForEach(0..<total, id: \.self) { index in
                    Capsule()
                        .fill(index < completed ? Color.themeAccent : Color.white.opacity(0.2))
                        .frame(width: 30, height: 5)
                }
            }
        }
        .padding(.vertical)
    }
}

private struct ControlButtons: View {
    let isRunning: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: isRunning ? "pause.fill" : "play.fill")
                .font(.title)
                .foregroundColor(.black)
                .frame(width: 60, height: 60)
                .background(Color.white)
                .clipShape(Circle())
        }
        .padding(.bottom)
    }
}
