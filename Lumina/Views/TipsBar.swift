//
//  TipsBar.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI

struct TipsBar: View {
    let tips: [String]
    @State private var isExpanded = true
    @State private var showContent = false
    
    var body: some View {
        if !tips.isEmpty {
            VStack(spacing: 0) {
                // Compact header - always visible
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isExpanded.toggle()
                    }
                }) {
                    HStack(spacing: 10) {
                        // Icon with animation
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .rotationEffect(.degrees(isExpanded ? 0 : -20))
                            .animation(.spring(response: 0.3), value: isExpanded)
                        
                        // Title
                        Text(isExpanded ? "AI Guidance" : "Tips (\(tips.count))")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Count badge (only when collapsed)
                        if !isExpanded {
                            Text("\(tips.count)")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                                .background(
                                    Circle()
                                        .fill(Color.orange.opacity(0.8))
                                )
                                .transition(.scale.combined(with: .opacity))
                        }
                        
                        // Expand/collapse chevron
                        Image(systemName: "chevron.down")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white.opacity(0.7))
                            .rotationEffect(.degrees(isExpanded ? 180 : 0))
                            .animation(.spring(response: 0.3), value: isExpanded)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
                .buttonStyle(PlainButtonStyle())
                
                // Expandable content
                if isExpanded {
                    VStack(spacing: 8) {
                        Divider()
                            .background(Color.white.opacity(0.2))
                            .padding(.horizontal, 16)
                        
                        // Tips list - vertical for better readability
                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 6) {
                                ForEach(Array(tips.enumerated()), id: \.offset) { index, tip in
                                    CompactTipItem(text: tip, number: index + 1)
                                        .transition(.asymmetric(
                                            insertion: .move(edge: .top).combined(with: .opacity),
                                            removal: .opacity
                                        ))
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                        }
                        .frame(maxHeight: 150) // Limit height
                        .opacity(showContent ? 1 : 0)
                    }
                    .transition(.opacity)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.yellow.opacity(0.3),
                                        Color.orange.opacity(0.2)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
            )
            .padding(.horizontal, 16)
            .onAppear {
                // Auto-expand on first appearance
                withAnimation(.easeOut(duration: 0.3).delay(0.2)) {
                    showContent = true
                }
                
                // Auto-collapse after 5 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    if isExpanded {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                    }
                }
            }
            .onChange(of: tips) { _ in
                // Re-expand when tips change
                withAnimation(.spring(response: 0.3)) {
                    isExpanded = true
                    showContent = true
                }
                
                // Auto-collapse again
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    if isExpanded {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            isExpanded = false
                        }
                    }
                }
            }
        }
    }
}

// Compact tip item for list view
struct CompactTipItem: View {
    let text: String
    let number: Int
    
    private var iconName: String {
        switch text.lowercased() {
        case let str where str.contains("center"):
            return "arrow.up.and.down.and.arrow.left.and.right"
        case let str where str.contains("straight"):
            return "arrow.up"
        case let str where str.contains("align"):
            return "align.vertical.center"
        case let str where str.contains("distance"):
            return "move.3d"
        case let str where str.contains("visible"):
            return "eye"
        case let str where str.contains("move"):
            return "figure.walk"
        case let str where str.contains("frame"):
            return "viewfinder"
        default:
            return "lightbulb.fill"
        }
    }
    
    var body: some View {
        HStack(spacing: 10) {
            // Icon with gradient background
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.orange.opacity(0.3), .yellow.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 28, height: 28)
                
                Image(systemName: iconName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.orange)
            }
            
            // Tip text
            Text(text)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.white)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Subtle number indicator
            Text("\(number)")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.white.opacity(0.5))
                .frame(width: 18, height: 18)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.1))
                )
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.black.opacity(0.15))
        )
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VStack {
            TipsBar(tips: [
                "Center yourself in frame", 
                "Stand straight and tall",
                "Move closer to camera",
                "Align your body with the grid"
            ])
            .padding(.top, 60)
            
            Spacer()
        }
    }
}

