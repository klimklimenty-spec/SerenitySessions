//
//  SessionDetailView.swift
//  MindHealthAPP
//
//  Created by D K on 28.07.2025.
//

// MARK: - SessionDetailView.swift
import SwiftUI

struct SessionDetailView: View {
    @Environment(\.presentationMode) var presentationMode
    let session: FocusSession
    let onDelete: () -> Void
    
    var body: some View {
        ZStack {
            Color.themeBackground.ignoresSafeArea()
            VStack {
                HeaderView(title: "Details") { presentationMode.wrappedValue.dismiss() }
                
                if #available(iOS 16.0, *) {
                    ScrollView {
                        VStack(spacing: 24) {
                            DetailHeaderCard(session: session)
                            StatCards(distractions: session.distractionCount, focusScore: session.focusScore)
                            NotesCard(notes: session.notes)
                            DeleteButton(onDelete: {
                                onDelete()
                                presentationMode.wrappedValue.dismiss()
                            })
                        }
                    }
                    .scrollIndicators(.hidden)
                } else {
                    // Fallback on earlier versions
                }
            }
            .foregroundColor(.white)
            .padding()
        }
    }
}

// MARK: - Detail Subviews
private struct DetailHeaderCard: View {
    let session: FocusSession
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "timer")
                .font(.title).padding().background(Color.white.opacity(0.1)).clipShape(Circle())
            VStack(alignment: .leading) {
                Text("Focus Session").font(.headline)
                if #available(iOS 15.0, *) {
                    Text(session.date.formatted(date: .abbreviated, time: .shortened)).foregroundColor(.textSecondary)
                } else {
                    // Fallback on earlier versions
                }
            }
            
            StatusPill(status: session.status.rawValue, color: session.status.color)
        }
        .cellStyle()
    }
}

private struct StatCards: View {
    let distractions: Int
    let focusScore: Double
    
    var body: some View {
        VStack {
            Text("\(Int(focusScore * 100))%")
                .font(.system(size: 60, weight: .bold)).foregroundColor(.themeAccent)
            Text("Focus Score").font(.headline)
            HStack(spacing: 16) {
                StatCard(value: "\(distractions)", label: "Distractions")
            }
        }
        .cellStyle()
    }
}


private struct StatCard: View {
    let value: String
    let label: String
    
    var body: some View {
        VStack {
            Text(value).font(.title.bold())
            Text(label).font(.caption).foregroundColor(.textSecondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.black.opacity(0.2))
        .cornerRadius(15)
    }
}

private struct NotesCard: View {
    let notes: String?
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Session Notes").font(.headline)
            Text(notes ?? "No notes for this session.")
                .foregroundColor(notes == nil ? .textSecondary : .white)
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .cellStyle()
    }
}

private struct DeleteButton: View {
    let onDelete: () -> Void
    
    var body: some View {
        if #available(iOS 15.0, *) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.2))
                    .cornerRadius(15)
            }
        } else {
            // Fallback on earlier versions
        }
    }
}

// ▼▼▼ ДОБАВЬТЕ ЭТОТ КОД В КОНЕЦ ФАЙЛА SessionDetailView.swift ▼▼▼

// MARK: - Reusable Components (Shared with other views)

private struct HeaderView: View {
    let title: String
    let closeAction: () -> Void
    
    var body: some View {
        HStack {
            Text(title)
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

// Помощник для стилизации ячеек, который используется в DetailHeaderCard
private struct CellModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            .padding(.horizontal)
    }
}
