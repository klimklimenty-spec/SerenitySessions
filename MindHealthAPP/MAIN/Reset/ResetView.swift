//
//  ResetView.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - ResetView.swift
import SwiftUI

struct ResetView: View {
    
    @StateObject private var viewModel = ResetViewModel()
    
    @State private var isBreathingViewPresented = false
    @State private var isReflectionViewPresented = false
    @State private var isBodyScanViewPresented = false

    
    // Определяем сетку из двух колонок
    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HeaderView()
            
            Text("Choose an activity to reset your focus and clear your mind.")
                .font(.title3)
                .foregroundColor(.textSecondary)
            
            LazyVGrid(columns: columns, spacing: 16) {
                // Отображаем первые (четные) карточки
                ForEach(viewModel.activities.prefix(viewModel.activities.count / 2 * 2)) { activity in
                    ActivityCardView(activity: activity)
                        .onTapGesture {
                            handleActivityTap(activity)
                        }
                }
            }

            // Проверяем, есть ли последняя нечетная карточка
            if let lastActivity = viewModel.activities.last, viewModel.activities.count % 2 != 0 {
                WideActivityCardView(activity: lastActivity)
                    .onTapGesture {
                        handleActivityTap(lastActivity)
                    }
                    .padding(.top, 0) // Добавляем отступ сверху, если нужно
            }
            
            if size().height > 667 {
                Spacer()
            }
            
            HStack {
                Spacer()
                Image("kangaroo_meditate")
                    .resizable()
                    .scaledToFill()
                    .frame(
                        width: size().height > 667 ? 250 : 150,
                        height: size().height > 667 ? 250 : 150)
                    .shadow(radius: 10)
                Spacer()
            }
            .padding(.bottom, 50)
            
            
            Spacer() // Прижимаем все к верху
        }
        .padding()
        .background(Color.themeBackground.ignoresSafeArea())
        .fullScreenCover(isPresented: $isBreathingViewPresented) {
            BreathingView()
        }
        .fullScreenCover(isPresented: $isReflectionViewPresented) {
            ReflectionView()
        }
        .fullScreenCover(isPresented: $isBodyScanViewPresented) {
            BodyScanView()
        }
    }
    
    private func handleActivityTap(_ activity: ResetActivity) {
        if activity.title.contains("Breathing") {
            isBreathingViewPresented = true
        } else if activity.title.contains("Reflection") {
            isReflectionViewPresented = true
        } else if activity.title.contains("Scan") {
            isBodyScanViewPresented = true
        }
    }
}


// MARK: - Subviews for ResetView

private struct HeaderView: View {
    var body: some View {
        HStack {
            Text("Quick Reset")
                .font(.largeTitle).bold()
                .foregroundColor(.white)
            Spacer()
        }
    }
}

private struct ActivityCardView: View {
    let activity: ResetActivity
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.themeAccent)
                    .frame(width: 44, height: 44)
                
                Image(activity.iconName)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(.black)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            
            Text(activity.title)
                .font(.title3).bold()
                .foregroundColor(.white)
                .lineLimit(2)
        }
        .padding()
        // --- ▼▼▼ Убедитесь, что minHeight установлен, а maxWidth = .infinity ▼▼▼ ---
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(
            Color.white.opacity(0.1)
        )
        .cornerRadius(20)
    }
}

// MARK: - Helper to apply modifier conditionally
extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// В файле ResetView.swift

// ▼▼▼ ДОБАВЬТЕ ЭТУ НОВУЮ СТРУКТУРУ ▼▼▼
private struct WideActivityCardView: View {
    let activity: ResetActivity
    
    var body: some View {
        HStack(spacing: 16) {
            // Иконка в желтом круге
            ZStack {
                Circle()
                    .fill(Color.themeAccent)
                    .frame(width: 44, height: 44)
                
                Image(activity.iconName)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundColor(.black)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            
            // Заменяем \n на пробел для горизонтального отображения
            Text(activity.title.replacingOccurrences(of: "\n", with: " "))
                .font(.title3).bold()
                .foregroundColor(.white)
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 80, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
}


#Preview {
    ResetView()
}
