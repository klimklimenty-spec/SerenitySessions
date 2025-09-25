//
//  FocusView.swift
//  MindHealthAPP
//
//  Created by D K on 23.07.2025.
//

// MARK: - FocusView.swift
import SwiftUI

@available(iOS 15.0, *)
struct FocusView: View {
    
    @StateObject private var viewModel = FocusViewModel()
    @State private var isEditingTime: Bool = false
    @State private var newTimeMinutes: String = "25"
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                HeaderView()
                
                TimerCircleView(
                    progress: viewModel.progress,
                    timeString: viewModel.timeString,
                    phase: viewModel.currentPhase.rawValue,
                    isEditing: $isEditingTime,
                    timeInput: $newTimeMinutes,
                    isTextFieldFocused: $isTextFieldFocused
                )
                .onTapGesture {
                    if viewModel.timerState == .idle {
                        isEditingTime = true
                        isTextFieldFocused = true
                    }
                }
                .padding(.top, 20)
                
                
                ActionButtonsView(
                    mainButtonTitle: viewModel.mainButtonTitle,
                    isIdle: viewModel.timerState == .idle,
                    onMainButtonTapped: {
                        // --- ИСПРАВЛЕНИЕ ЗДЕСЬ ---
                        // 1. Проверяем, были ли мы в режиме редактирования
                        if isEditingTime {
                            // 2. Обновляем время во ViewModel из локального состояния
                            let minutes = Int(newTimeMinutes) ?? 25
                            viewModel.setTime(minutes: minutes)
                            
                            // 3. Завершаем режим редактирования
                            isEditingTime = false
                        }
                        
                        // 4. Убираем фокус с поля ввода (скрываем клавиатуру)
                        isTextFieldFocused = false
                        
                        // 5. Запускаем таймер с уже обновленным временем
                        viewModel.handleMainButtonTap()
                        // --- КОНЕЦ ИСПРАВЛЕНИЯ ---
                    },
                    onEndSessionTapped: { viewModel.endSession() }
                )
                .padding(.top, 20)
                
                if viewModel.timerState == .running {
                    if size().height > 667 {
                        HStack {
                            Spacer()
                            Image("kan_focus")
                                .resizable()
                                .scaledToFill()
                                .frame(
                                    width: size().height > 667 ? 120 : 50,
                                    height: size().height > 667 ? 100 : 30)
                                .shadow(radius: 10)
                            Spacer()
                        }
                        .padding(.leading, 20)
                    }

                }
              
                
                Spacer()
            }
           
            .padding()
            
           
            
           
        }
        .overlay {
            VStack {
                if viewModel.timerState == .running {
                    LogDistractionButton {
                        viewModel.logDistraction()
                    }
                }
                Spacer()
            }
            
        }
        .background(Color.themeBackground.ignoresSafeArea())
        .onChange(of: isTextFieldFocused) { focused in
            if !focused && isEditingTime {
                isEditingTime = false
                let minutes = Int(newTimeMinutes) ?? 25
                viewModel.setTime(minutes: minutes)
            }
        }
        // --- ДОБАВЛЯЕМ MODAL VIEWS ---
        .sheet(isPresented: $viewModel.isLoggingDistraction) {
            // Передаем binding, чтобы это окно могло само себя закрыть
            LogDistractionView(isPresented: $viewModel.isLoggingDistraction)
        }
        .sheet(isPresented: $viewModel.isShowingSummary) {
            SessionSummaryView(viewModel: viewModel)
                // Запрещаем пользователю смахнуть это окно.
                // Он должен нажать "Done", чтобы сбросить состояние таймера.
                .interactiveDismissDisabled()
        }
        // -----------------------------
    }
}

// MARK: - Subviews

// --- ОБНОВЛЕННЫЙ HeaderView ---
private struct HeaderView: View {
    var body: some View {
        HStack {
            Text("Focus Session")
                .font(.largeTitle).bold()
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}
// ----------------------------

// --- НОВАЯ КНОПКА ---
private struct LogDistractionButton: View {
    let action: () -> Void
    
    var body: some View {
        VStack {
            HStack {
                Spacer()
                Button(action: action) {
                    if #available(iOS 15.0, *) {
                        Capsule()
                            .frame(width: 80, height: 50)
                            .foregroundStyle(.white.opacity(0.15))
                            .overlay {
                                if #available(iOS 16.0, *) {
                                    VStack {
                                        Text("Log")
                                        Text("Distraction")
                                    }
                                    .foregroundStyle(.white)
                                    .font(.system(size: 10))
                                    .bold()
                                } else {
                                    // Fallback on earlier versions
                                }
                            }
                    } else {
                        // Fallback on earlier versions
                    }
                }
                .padding()
            }
            .transition(.scale.combined(with: .opacity)) // Анимация появления
        }
        .animation(.spring(), value: true)
    }
}
// ----------------------------


@available(iOS 15.0, *)
private struct TimerCircleView: View {
    let progress: Double
    let timeString: String
    let phase: String
    
    @Binding var isEditing: Bool
    @Binding var timeInput: String
    var isTextFieldFocused: FocusState<Bool>.Binding
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(lineWidth: 20)
                .opacity(0.2)
                .foregroundColor(.white)
            
            Circle()
                .trim(from: 0.0, to: min(progress, 1.0))
                .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                .foregroundColor(.themeAccent)
                .rotationEffect(Angle(degrees: 270.0))
                .animation(.linear, value: progress)
            
            VStack {
                if isEditing {
                    TextField("", text: $timeInput, prompt: Text(timeString).foregroundColor(.gray))
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.white)
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.center)
                        .focused(isTextFieldFocused)
                        .frame(width: 200)

                } else {
                    Text(timeString)
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.white)
                }
                
                if #available(iOS 16.0, *) {
                    Text(phase)
                        .font(.title3)
                        .foregroundColor(.textSecondary)
                        .textCase(.uppercase)
                        .kerning(2.0)
                } else {
                    // Fallback on earlier versions
                }
            }
        }
        .frame(width: 300, height: 300)
    }
}

private struct ActionButtonsView: View {
    let mainButtonTitle: String
    let isIdle: Bool
    let onMainButtonTapped: () -> Void
    let onEndSessionTapped: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: onMainButtonTapped) {
                Text(mainButtonTitle)
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity)
            }
            .padding()
            .background(Color.themeAccent)
            .foregroundColor(.themeTabBackground)
            .clipShape(Capsule())
            .shadow(color: .themeAccent.opacity(0.4), radius: 10, y: 5)
            
            if !isIdle {
                Button(action: onEndSessionTapped) {
                    Text("End Session")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .padding(.vertical, 10)
                .foregroundColor(.textSecondary)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .animation(.easeInOut, value: isIdle)
    }
}


#Preview {
    ZStack {
        Color.themeBackground.ignoresSafeArea()
        if #available(iOS 15.0, *) {
            FocusView()
        } else {
            // Fallback on earlier versions
        }
    }
}
