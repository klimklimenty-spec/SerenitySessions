//
//  Tabb.swift
//  MindHealthAPP
//
//  Created by D K on 23.07.2025.
//

// MARK: - MainView.swift

import SwiftUI

// Перечисление для всех вкладок для типобезопасности и чистоты кода
enum Tab: Int, CaseIterable {
    case focus, reset, log, stats
    
    var title: String {
        switch self {
        case .focus: return "Focus"
        case .reset: return "Reset"
        case .log:   return "Log"
        case .stats: return "Stats"
        }
    }
    
    // ВАЖНО: Убедитесь, что названия иконок в Assets.xcassets
    // в точности соответствуют этим строкам
    var iconName: String {
        switch self {
        case .focus: return "icon_focus"
        case .reset: return "icon_reset"
        case .log:   return "icon_log"
        case .stats: return "icon_stats"
        }
    }
}


struct MainView: View {
    @State private var selectedTab: Tab = .focus
    @State private var isOnboardingShown = false
    init() {
        // Скрываем стандартный TabBar, так как мы используем свой
        UITabBar.appearance().isHidden = true
    }
    
    var body: some View {
        ZStack {
            // Фон всего приложения
            Color.themeTabBackground
                .opacity(0.3) // Сделаем основной фон чуть светлее таббара
                .ignoresSafeArea()

            switch selectedTab {
            case .focus:
                if #available(iOS 15.0, *) {
                    FocusView()
                } else {
                    // Fallback on earlier versions
                }
            case .reset:
                ResetView()
            case .log:
                LogbookView()
            case .stats:
                StatsView()
            }
            
            VStack(spacing: 0) {
                Spacer()
                
                CustomTabBar(selectedTab: $selectedTab)
            }
        }
        .fullScreenCover(isPresented: $isOnboardingShown) {
            OnboardingView()
        }
        .onAppear {
            if !UserDefaults.standard.bool(forKey: "isOnboardingShown") {
                isOnboardingShown = true
                UserDefaults.standard.set(true, forKey: "isOnboardingShown")
            }
        }
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: Tab
    
    var body: some View {
        HStack {
            ForEach(Tab.allCases, id: \.self) { tab in
                TabItem(
                    tab: tab,
                    isSelected: selectedTab == tab
                )
                .onTapGesture {
                    selectedTab = tab
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.themeTabBackground)
        .cornerRadius(25)
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
}


// MARK: - Tab Item
struct TabItem: View {
    let tab: Tab
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // Желтый круг для активной вкладки
                if isSelected {
                    Circle()
                        .fill(Color.themeAccent)
                        .frame(width: 44, height: 44)
                        .matchedGeometryEffect(id: "selectedTabCircle", in: namespace)
                }
                
                Image(tab.iconName)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(isSelected ? .black : .white)
            }
            .frame(height: 44) // Задаем фиксированную высоту для ZStack

            Text(tab.title)
                .font(.caption)
                .foregroundColor(isSelected ? .themeAccent : .textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    // Namespace для плавной анимации круга
    @Namespace private var namespace
}


#Preview {
    MainView()
        .preferredColorScheme(.dark)
}
