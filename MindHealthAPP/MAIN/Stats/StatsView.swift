//
//  StatsView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - StatsView.swift
import SwiftUI

struct StatsView: View {
    
    @StateObject private var viewModel = StatsViewModel()
    @State private var isShowingResetAlert = false
    
    private let progressColumns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        if #available(iOS 16.0, *) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("Progress & Settings")
                        .font(.largeTitle).bold()
                        .foregroundColor(.white)
                    
                    // --- Секция "Your Progress" ---
                    SectionHeader(icon: "chart.line.uptrend.xyaxis", title: "Your Progress")
                    LazyVGrid(columns: progressColumns, spacing: 16) {
                        ProgressStatCard(title: "Total Focus Time", value: "\(viewModel.stats.totalFocusMinutes)", unit: "minutes")
                        ProgressStatCard(title: "Sessions Completed", value: "\(viewModel.stats.sessionsCompleted)", unit: "total")
                        ProgressStatCard(title: "Completed Successfully", value: "\(viewModel.stats.sessionsCompletedSuccessfully)", unit: "sessions")
                        ProgressStatCard(title: "Current Streak", value: "\(viewModel.stats.currentStreak)", unit: "days")
                        ProgressStatCard(title: "Best Streak", value: "\(viewModel.stats.bestStreak)", unit: "days")
                        ProgressStatCard(title: "Distractions Logged", value: "\(viewModel.stats.distractionsLogged)", unit: "total")
                        if #available(iOS 16.0, *) {
                            ProgressStatCard(title: "Quick Resets Used", value: "\(viewModel.stats.quickResetsUsed)", unit: "total")
                                .gridCellColumns(progressColumns.count)
                        } else {
                            // Fallback on earlier versions
                        } // Растягиваем на всю ширину
                    }
                    
                    // --- Секция "Settings" ---
                    SectionHeader(icon: "gearshape.fill", title: "Settings")
                    VStack(spacing: 0) {
                        SettingsRow(icon: "star.fill", title: "Rate This App", action: viewModel.rateApp)
                        Divider().background(Color.white.opacity(0.1))
                        SettingsRow(icon: "square.and.arrow.up.fill", title: "Share This App") {
                            shareApp()
                        }
                        Divider().background(Color.white.opacity(0.1))
                        SettingsRow(icon: "trash.fill", title: "Reset Progress", isDestructive: true) {
                            isShowingResetAlert = true
                        }
                    }
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(20)
                    
                }
                .padding()
                .padding(.bottom, 150)
            }
            .scrollIndicators(.hidden)
            .background(Color.themeBackground.ignoresSafeArea())
            .onAppear(perform: viewModel.refreshStats)
            .alert("Are you sure?", isPresented: $isShowingResetAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Reset", role: .destructive, action: viewModel.resetProgress)
            } message: {
                Text("This will permanently delete all your sessions, distractions and progress. This action cannot be undone.")
            }
        } else {
            // Fallback on earlier versions
        }
    }
    
    // Функция для вызова Share Sheet
    private func shareApp() {
        let textToShare = "Check out this focus app I'm using!"
        guard let url = URL(string: "https://www.apple.com") else { return } // Замените на реальную ссылку в App Store
        let items: [Any] = [textToShare, url]
        
        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        
        // Находим keyWindow для показа
        let allScenes = UIApplication.shared.connectedScenes
        let scene = allScenes.first { $0.activationState == .foregroundActive }
        if let windowScene = scene as? UIWindowScene {
             windowScene.windows.first?.rootViewController?.present(activityVC, animated: true, completion: nil)
        }
    }
}


// MARK: - Subviews for StatsView

private struct SectionHeader: View {
    let icon: String
    let title: String
    
    var body: some View {
        if #available(iOS 16.0, *) {
            Label(title, systemImage: icon)
                .font(.title2).bold()
                .foregroundColor(.white)
        } else {
            // Fallback on earlier versions
        }
    }
}

private struct ProgressStatCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.themeAccent)
            
            HStack(alignment: .bottom, spacing: 4) {
                Text(value)
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.white)
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.textSecondary)
                    .padding(.bottom, 4)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    var isDestructive: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Label(title, systemImage: icon)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.textSecondary)
            }
            .font(.headline)
            .foregroundColor(isDestructive ? .red : .white)
            .padding()
        }
    }
}

//// Помощник для .gridCellColumns
//extension View {
//    @ViewBuilder
//    func gridCellColumns(_ count: Int) -> some View {
//        if #available(iOS 16.0, *) {
//            self.gridCellColumns(count)
//        } else {
//            self
//        }
//    }
//}

#Preview {
    StatsView()
}
