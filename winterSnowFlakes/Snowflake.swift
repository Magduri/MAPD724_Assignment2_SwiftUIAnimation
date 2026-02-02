//
//  Snowflake.swift
//  Winter
//
//  Created by Iffat Ara Magduri on 2026-01-26.
//

import SwiftUI

struct SnowflakeImage: View {
    var body: some View {
        Image(systemName: "snowflake")
            .foregroundStyle(.white)
            .font(.system(size: 30))
    }
}

struct LeafSnowflake: View {
    let screenSize: CGSize
    
    // --- RANDOMIZED CONFIGURATION ---
    
    // 1. START DELAY: This is the key fix.
    // Each snowflake waits between 0 and 20 seconds before appearing.
    // This stops them from falling in a "line" all at once.
    let animationDelay: Double = Double.random(in: 0.0...20.0)
    
    // 2. FALL SPEED: Still very slow (20-30s)
    let fallDuration: Double = Double.random(in: 20.0...30.0)
    
    // 3. SWAY SPEED: Randomize this (3-5s) so they don't sway in unison.
    let swayDuration: Double = Double.random(in: 3.0...5.0)
    
    // 4. ROTATION SPEED :Randomize between 3 seconds (fast spin) and 7 seconds (slow spin)
    let rotationSpeed: Double = Double.random(in: 3.0...7.0)
    
    // 5. POSITIONING
    let xPosition: CGFloat = Double.random(in: 0...400)
    let swayWidth: CGFloat = 150.0
    
    // --- STATE ---
    @State private var fallOffset: CGFloat = -100 // Start well above screen
    @State private var swayOffset: CGFloat = -150 // Start at Left of sway
    @State private var rotation: Double = 0
    @State private var opacity: Double = 0 // Start invisible
    
    var body: some View {
        ZStack {
            ZStack {
                SnowflakeImage()
                    .rotationEffect(.degrees(rotation))
            }
            .offset(x: swayOffset)
        }
        .position(x: xPosition, y: fallOffset)
        .opacity(opacity) // Only show the snowflake when it actually starts moving
        .onAppear {
            // WE WAIT for the random delay before starting anything.
            // This breaks up the "clump" and makes them fall one by one.
            DispatchQueue.main.asyncAfter(deadline: .now() + animationDelay) {
                
                // 1. Make visible
                opacity = 1.0
                
                // 2. Start Spinning
                withAnimation(.linear(duration: rotationSpeed).repeatForever(autoreverses: false)) {
                    rotation = 360
                }
                
                // 3. Start Swaying (Left -> Right -> Left)
                withAnimation(.easeInOut(duration: swayDuration).repeatForever(autoreverses: true)) {
                    swayOffset = swayWidth
                }
                
                // 4. Start Falling (Top -> Bottom)
                withAnimation(.linear(duration: fallDuration).repeatForever(autoreverses: false)) {
                    fallOffset = screenSize.height + 100
                }
            }
        }
    }
}

struct SnowfallView: View {
    let numberOfFlakes: Int
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea()
                
                ForEach(0..<numberOfFlakes, id: \.self) { _ in
                    LeafSnowflake(screenSize: geometry.size)
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    SnowfallView(numberOfFlakes: 50)
}

