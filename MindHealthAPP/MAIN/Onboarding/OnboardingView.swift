//
//  OnboardingView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - OnboardingView.swift
import SwiftUI

#Preview {
    OnboardingView()
}

// Модель для одной страницы онбординга
private struct OnboardingPage: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
    let isDisclaimer: Bool // Флаг для страницы с дисклеймером
}

struct OnboardingView: View {
    
    // Этот @AppStorage флаг автоматически сохраняется в UserDefaults
    // и решает, показывать ли онбординг.
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.presentationMode) var presentationMode
    
    @State private var currentPageIndex = 0
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "kangaroo_wave",
            title: "Welcome to a More Focused You",
            description: "Feeling overwhelmed by digital noise, doomscrolling, or anxiety? This app is your personal space to reset and reclaim your attention.",
            isDisclaimer: false
        ),
        OnboardingPage(
            imageName: "kangaroo_meditate",
            title: "Tools for Clarity",
            description: "Use the Focus Timer for deep work, log distractions to understand your patterns, and use Quick Resets like mindful breathing to find calm anytime.",
            isDisclaimer: false
        ),
        OnboardingPage(
            imageName: "kangaroo_thumbsup",
            title: "Important Disclaimer",
            description: "This app provides tools for mindfulness and attention management. It is not a substitute for professional medical advice, diagnosis, or treatment. Always seek the advice of a qualified health provider with any questions you may have regarding a medical condition.\n\nOur information is based on established public health guidelines.",
            isDisclaimer: true
        )
    ]

    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            
            VStack {
                TabView(selection: $currentPageIndex) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                PageIndicatorView(pageCount: pages.count, currentIndex: $currentPageIndex)
                
                OnboardingButton(isLastPage: currentPageIndex == pages.count - 1) {
                    if currentPageIndex < pages.count - 1 {
                        withAnimation {
                            currentPageIndex += 1
                        }
                    } else {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .padding(.bottom)
        }
    }
}


// MARK: - Subviews for OnboardingView
private struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 0) {
            Image(page.imageName)
                .resizable()
                .scaledToFit()
                .frame(height: 200)
                .padding(.bottom, 30)
            Spacer()
            Text(page.title)
                .font(.largeTitle).bold()
                .multilineTextAlignment(.center)
            Spacer()
            if #available(iOS 16.0, *) {
                ScrollView {
                    Text(page.description)
                        .font(.title3)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                    
                    if page.isDisclaimer {
                        DisclaimerLinksView()
                    }
                }
                .scrollIndicators(.hidden)
            } else {
                // Fallback on earlier versions
            }
            
           
            
            Spacer()
        }
        .foregroundColor(.white)
        .padding(20)
    }
}

private struct DisclaimerLinksView: View {
    var body: some View {
        if #available(iOS 15.0, *) {
            VStack(alignment: .leading, spacing: 12) {
                Spacer()
                
                Link("World Health Organization (WHO) on Mental Health", destination: URL(string: "https://www.who.int/news-room/fact-sheets/detail/mental-health-strengthening-our-response")!)
                Link("U.S. CDC on Coping with Stress", destination: URL(string: "https://www.cdc.gov/mentalhealth/stress-coping/cope-with-stress/index.html")!)
                Link("U.K. NHS - 5 steps to mental wellbeing", destination: URL(string: "https://www.nhs.uk/mental-health/self-help/guides-tools-and-activities/five-steps-to-mental-wellbeing/")!)
            }
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity, alignment: .leading)
            .tint(.themeAccent)
            .font(.footnote)
        } else {
            // Fallback on earlier versions
        }
    }
}

private struct PageIndicatorView: View {
    let pageCount: Int
    @Binding var currentIndex: Int
    
    var body: some View {
        HStack {
            ForEach(0..<pageCount, id: \.self) { index in
                Circle()
                    .fill(index == currentIndex ? Color.themeAccent : Color.gray)
                    .frame(width: 10, height: 10)
                    .scaleEffect(index == currentIndex ? 1.2 : 1.0)
            }
        }
    }
}

private struct OnboardingButton: View {
    let isLastPage: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(isLastPage ? "Get Started" : "Next")
        }
        .buttonStyle(PrimaryButtonStyle())
        .padding(.horizontal, 40)
        .padding(.top, 30)
    }
}


