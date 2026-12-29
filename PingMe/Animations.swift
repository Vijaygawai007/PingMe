//
//  Animations.swift
//  PingMe
//
//  Created by Vijay on 11/12/26.
//

import SwiftUI

// MARK: - 1. Splash Screen Entrance Animation
struct SplashEntranceModifier: ViewModifier {
    @State private var isVisible = false
    var response: Double = 1.0
    var dampingFraction: Double = 0.8

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1.0 : 0.0)
            .scaleEffect(isVisible ? 1.0 : 0.6)
            .onAppear {
                withAnimation(.spring(response: response, dampingFraction: dampingFraction)) {
                    isVisible = true
                }
            }
    }
}

// MARK: - 2. Dashboard Pocket Card Animation
@Observable
final class PocketCardAnimator {
    var isCardOut = false
    var isCardInFront = false
    
    func toggle() {
        if !isCardOut {
            // Pulling OUT: Slide out slowly from behind the pocket first
            isCardInFront = false
            withAnimation(.easeOut(duration: 0.65)) {
                isCardOut = true
            }
            // Lift card in front of the pocket once it clears the curved lip
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    self.isCardInFront = true
                }
            }
        } else {
            // Tucking IN: Drop behind the pocket lip first, then slide smoothly inside
            isCardInFront = false
            withAnimation(.easeInOut(duration: 0.6)) {
                isCardOut = false
            }
        }
    }
}

struct PocketCardModifier: ViewModifier {
    var animator: PocketCardAnimator
    var tuckedOffsetY: CGFloat = 40
    var revealedOffsetY: CGFloat = 155
    
    func body(content: Content) -> some View {
        content
            .offset(y: animator.isCardOut ? revealedOffsetY : tuckedOffsetY)
            .scaleEffect(animator.isCardOut ? 1.0 : 0.92)
            .zIndex(animator.isCardInFront ? 3 : 1)
            .onTapGesture {
                animator.toggle()
            }
    }
}

// MARK: - View Extensions
extension View {
    func splashEntrance(response: Double = 1.0, dampingFraction: Double = 0.8) -> some View {
        modifier(SplashEntranceModifier(response: response, dampingFraction: dampingFraction))
    }
    
    func pocketCardAnimation(
        animator: PocketCardAnimator,
        tuckedOffsetY: CGFloat = 40,
        revealedOffsetY: CGFloat = 155
    ) -> some View {
        modifier(
            PocketCardModifier(
                animator: animator,
                tuckedOffsetY: tuckedOffsetY,
                revealedOffsetY: revealedOffsetY
            )
        )
    }
}
