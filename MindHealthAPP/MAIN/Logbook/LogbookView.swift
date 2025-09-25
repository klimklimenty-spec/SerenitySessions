//
//  LogbookView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//


import SwiftUI

#Preview {
    LogbookView()
}

struct LogbookView: View {
    @StateObject private var viewModel = LogbookViewModel()
    @State private var selectedSession: FocusSession?
    @State private var isLoggingDistraction = false
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            if #available(iOS 16.0, *) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text("Logbook")
                            .font(.largeTitle).bold()
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        SectionView(title: "Session History", items: viewModel.sessions) { session in
                            SessionHistoryCell(session: session)
                                .onTapGesture { selectedSession = session }
                        }
                        
                        SectionView(title: "Distraction Log", items: viewModel.distractions) { distraction in
                            DistractionLogCell(distraction: distraction)
                        }
                    }
                    .padding(.vertical)
                    .padding(.bottom, 150)
                }
                .padding(.bottom, 70)
                .scrollIndicators(.hidden)
            } else {
                // Fallback on earlier versions
            }
            VStack {
                Spacer()
                
                FloatingActionButton { isLoggingDistraction = true }
                    .padding(.bottom, 100)
            }
        }
        .background(Color.themeBackground.ignoresSafeArea())
        .onAppear(perform: viewModel.refreshData)
        .sheet(item: $selectedSession) { session in
            SessionDetailView(session: session) {
                viewModel.deleteSession(session)
            }
        }
        .sheet(isPresented: $isLoggingDistraction, onDismiss: viewModel.refreshData) {
            LogDistractionView(isPresented: $isLoggingDistraction)
        }
    }
}

// MARK: - Logbook Subviews
private struct SectionView<Item: Identifiable & Hashable, Content: View>: View {
    let title: String
    let items: [Item]
    let content: (Item) -> Content
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.title2).bold()
                .foregroundColor(.white)
                .padding(.horizontal)
            
            if items.isEmpty {
                Text("No entries yet.")
                    .foregroundColor(.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(20)
                    .padding(.horizontal)
            } else {
                ForEach(items) { item in
                    content(item)
                }
            }
        }
    }
}

private struct SessionHistoryCell: View {
    let session: FocusSession
    
    var body: some View {
        HStack {
            if #available(iOS 15.0, *) {
                VStack(alignment: .leading, spacing: 8) {
                    if #available(iOS 15.0, *) {
                        Text(session.date.formatted(date: .abbreviated, time: .shortened))
                    } else {
                        // Fallback on earlier versions
                    }
                    Text("\(Int(session.duration / 60)) minutes")
                        .font(.title3).bold()
                    Label(session.tag, systemImage: "tag.fill")
                }
                .foregroundStyle(.white)
            } else {
                // Fallback on earlier versions
            }
            Spacer()
            StatusPill(status: session.status.rawValue, color: session.status.color)
        }
        .cellStyle()
    }
}

private struct DistractionLogCell: View {
    let distraction: DistractionLog
    
    var body: some View {
        if #available(iOS 15.0, *) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(distraction.date.formatted(date: .abbreviated, time: .shortened))
                    Spacer()
                    StatusPill(status: distraction.type.rawValue, color: .gray)
                }
                Text(distraction.description)
                    .lineLimit(2)
                Label("During Focus Session", systemImage: "clock.fill")
                    .font(.caption)
                    .foregroundColor(.textSecondary)
            }
            .foregroundStyle(.white)
            .cellStyle()
        } else {
            // Fallback on earlier versions
        }
    }
}

private struct StatusPill: View {
    let status: String
    let color: Color
    
    var body: some View {
        Text(status)
            .font(.caption).bold()
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.2))
            .foregroundColor(color)
            .clipShape(Capsule())
    }
}

private struct FloatingActionButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title.bold())
                .foregroundColor(.black)
                .padding()
                .background(Color.themeAccent)
                .clipShape(Circle())
                .shadow(radius: 10)
        }
        .padding()
    }
}

// MARK: - ViewModifier
private struct CellModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            .padding(.horizontal)
    }
}

extension View {
    func cellStyle() -> some View {
        self.modifier(CellModifier())
    }
}

