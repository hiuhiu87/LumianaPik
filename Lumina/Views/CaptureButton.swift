//
//  CaptureButton.swift
//  Lumina
//
//  Created by Nguyen Minh Hieu on 16/10/25.
//

import SwiftUI

struct CaptureButton: View {
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
                action()
            }
        }) {
            ZStack {
                // Outer glow ring
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                .blue.opacity(0.3),
                                .clear
                            ],
                            center: .center,
                            startRadius: 35,
                            endRadius: 50
                        )
                    )
                    .frame(width: 100, height: 100)
                    .opacity(isPressed ? 0.5 : 1.0)
                
                // Outer ring với gradient
                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [.white, .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 5
                    )
                    .frame(width: 80, height: 80)
                
                // Inner circle
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.white, .blue.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 64, height: 64)
                    .scaleEffect(isPressed ? 0.85 : 1.0)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                    )
                
                // Camera icon
                Image(systemName: "camera.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .cyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .scaleEffect(isPressed ? 0.8 : 1.0)
            }
        }
        .shadow(color: .black.opacity(0.4), radius: 15, x: 0, y: 8)
        .shadow(color: .blue.opacity(0.3), radius: 20, x: 0, y: 5)
    }
}

#Preview {
    ZStack {
        Color.black
        CaptureButton {
            print("Captured!")
        }
    }
}

#Preview {
    ZStack {
        Color.black
        CaptureButton {
            print("Captured!")
        }
    }
}
