import SwiftUI

// ─────────────────────────────────────────────────────────────
// MARK: ROOT VIEW
// ─────────────────────────────────────────────────────────────
struct RootView: View {
    @StateObject var store = Store()
    var body: some View {
        Group {
            switch store.screen {
            case .splash:  SplashScreen()
            case .onboard: OnboardScreen()
            case .setup:   SetupScreen()
            case .main:    MainContainer()
            }
        }
        .environmentObject(store)
        .preferredColorScheme(store.darkMode ? .dark : .light)
    }
}

// ─────────────────────────────────────────────────────────────

struct HomeBG: View {
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        Group {
            if colorScheme == .dark {
                Color(red: 0.07, green: 0.10, blue: 0.08)
                    .ignoresSafeArea()
            } else {
                Color.white
                    .ignoresSafeArea()
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: SPLASH SCREEN
// ─────────────────────────────────────────────────────────────
struct SplashScreen: View {
    @EnvironmentObject var store: Store
    
    @State private var on         = false
    @State private var glowPulse  = false
    @State private var ballAngle: Double = 0
    @State private var ballTimer: Timer? = nil
    @State private var starVisible = false
    
    private let orbitRadius: CGFloat = 118
    private let ballSize:    CGFloat = 13
    
    private let starData: [(CGFloat, CGFloat, CGFloat)] = [
        (0.10,0.12,2),(0.85,0.08,1.5),(0.50,0.05,2.5),(0.20,0.55,2),
        (0.90,0.40,1.5),(0.75,0.70,2),(0.30,0.80,1.5),(0.60,0.90,2.5),
        (0.05,0.35,2),(0.95,0.65,1.5),(0.40,0.20,2),(0.70,0.30,1.5),
        (0.15,0.68,2.5),(0.80,0.85,2),(0.55,0.48,1.5),(0.25,0.30,2),
        (0.65,0.15,2.5),(0.45,0.75,1.5)
    ]
    
    var body: some View {
        ZStack {
            // Dark green — matches onboarding
            LinearGradient(
                colors: [
                    Color(red: 0.00, green: 0.10, blue: 0.06),
                    Color(red: 0.00, green: 0.20, blue: 0.11),
                    Color(red: 0.00, green: 0.15, blue: 0.08),
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Ambient glow at center
            RadialGradient(
                colors: [Color.shamrock.opacity(0.30), Color.clear],
                center: .center,
                startRadius: 0,
                endRadius: 280
            )
            .ignoresSafeArea()
            
            ForEach(0..<starData.count, id: \.self) { i in
                Circle()
                    .fill(Color.shamrock.opacity(0.6))
                    .frame(width: starData[i].2, height: starData[i].2)
                    .position(
                        x: starData[i].0 * UIScreen.main.bounds.width,
                        y: starData[i].1 * UIScreen.main.bounds.height
                    )
                    .opacity(starVisible ? 0.6 : 0.05)
                    .animation(
                        .easeInOut(duration: 1.8 + Double(i % 4) * 0.3)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.06),
                        value: starVisible
                    )
            }
            
            VStack(spacing: 0) {
                Spacer()
                ZStack {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .stroke(Color.white.opacity(0.07 - Double(i) * 0.02), lineWidth: 1.5)
                            .frame(
                                width:  orbitRadius * 2 + CGFloat(i * 20),
                                height: orbitRadius * 2 + CGFloat(i * 20)
                            )
                            .scaleEffect(glowPulse ? 1.05 : 0.96)
                            .animation(
                                .easeInOut(duration: 2.4 + Double(i) * 0.4)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.2),
                                value: glowPulse
                            )
                    }
                    
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.shamrock.opacity(0.9),
                                    Color.shamrockLight.opacity(0.4),
                                    Color.shamrock.opacity(0.9)
                                ],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: orbitRadius * 2, height: orbitRadius * 2)
                        .shadow(color: Color.shamrock.opacity(0.6), radius: 10)
                    
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 110, height: 110)
                            .blur(radius: 12)
                            .scaleEffect(glowPulse ? 1.14 : 0.90)
                            .animation(
                                .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                                value: glowPulse
                            )
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 78, height: 78)
                        Text("🩺")
                            .font(.system(size: 46))
                            .shadow(color: Color.white.opacity(0.8), radius: 14)
                            .scaleEffect(on ? 1.0 : 0.2)
                            .animation(
                                .spring(response: 0.7, dampingFraction: 0.55).delay(0.3),
                                value: on
                            )
                    }
                    
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.35))
                            .frame(width: ballSize + 8, height: ballSize + 8)
                            .blur(radius: 5)
                        Circle()
                            .fill(Color.white)
                            .frame(width: ballSize, height: ballSize)
                            .shadow(color: .white, radius: 8)
                            .shadow(color: Color.shamrockLight.opacity(0.8), radius: 12)
                    }
                    .offset(
                        x: orbitRadius * CGFloat(cos(ballAngle * .pi / 180)),
                        y: orbitRadius * CGFloat(sin(ballAngle * .pi / 180))
                    )
                }
                .scaleEffect(on ? 1.0 : 0.2)
                .opacity(on ? 1 : 0)
                .animation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.1), value: on)
                
                Spacer().frame(height: 36)
                
                VStack(spacing: 6) {
                    Text("Early Care")
                        .font(.system(size: 38, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .shadow(color: Color.white.opacity(0.4), radius: 10)
                    Text("Track Early · Prevent Early")
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.75))
                        .tracking(1.5)
                }
                .opacity(on ? 1 : 0)
                .offset(y: on ? 0 : 18)
                .animation(.easeOut(duration: 0.6).delay(0.4), value: on)
                
                Spacer().frame(height: 28)
                
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(0.9))
                            .frame(width: 7, height: 7)
                            .scaleEffect(glowPulse ? 1.25 : 0.75)
                            .animation(
                                .easeInOut(duration: 0.7)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.22),
                                value: glowPulse
                            )
                    }
                }
                .opacity(on ? 1 : 0)
                .animation(.easeOut(duration: 0.5).delay(0.6), value: on)
                
                Spacer()
            }
        }
        .onAppear {
            on          = true
            glowPulse   = true
            starVisible = true
            
            ballTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
                DispatchQueue.main.async {
                    ballAngle = (ballAngle + 1.2).truncatingRemainder(dividingBy: 360)
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                withAnimation(.easeInOut(duration: 0.4)) {
                    store.screen = .onboard
                }
            }
        }
        .onDisappear {
            ballTimer?.invalidate()
            ballTimer = nil
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: ONBOARD SCREEN
// ─────────────────────────────────────────────────────────────
struct OnboardScreen: View {
    @EnvironmentObject var store: Store
    
    @State private var ballAngle:   Double = 0
    @State private var glowPulse:   Bool   = false
    @State private var emojiAngle0: Double = 0
    @State private var emojiAngle1: Double = 60
    @State private var emojiAngle2: Double = 120
    @State private var emojiAngle3: Double = 180
    @State private var emojiAngle4: Double = 240
    @State private var emojiAngle5: Double = 300
    @State private var on:          Bool   = false
    @State private var orbitTimer:  Timer? = nil
    @State private var particleTimer: Timer? = nil
    @State private var particles:   [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = []
    
    private var slides: [(icon: String, title: String, subtitle: String, body: String, emojis: [String], showEmojis: Bool)] {[
        ("📈",
         "TRACK EVERY\n SYMTOMS",
         "Crack the code\nof your symtoms",
         "Log how you feel in seconds. Build a clear picture of your health journey.",
         ["💊","🧬","⚕️","🔬","💉"],
         true),
        ("🔮",
         "UNDERSTAND YOUR PATTERNS",
         "Detect Every\nPattern",
         "Your data reveals hidden connections between lifestyle and symptoms. Sleep links, hydration patterns — all detected.",
         ["📈","📋","🎯","⚕️"],
         true),
        ("🔒",
         "YOUR HEALTH, YOUR DATA",
         "Private &\nSecure",
         "All your health data stays on your device only — never uploaded, never shared. Your health belongs to you.",
         [],
         false),
    ]}
    
    private var emojiAngles: [Double] {
        [emojiAngle0, emojiAngle1, emojiAngle2, emojiAngle3, emojiAngle4, emojiAngle5]
    }
    
    var body: some View {
        ZStack {
            // Dark green background like target design
            LinearGradient(
                colors: [
                    Color(red: 0.00, green: 0.10, blue: 0.06),
                    Color(red: 0.00, green: 0.20, blue: 0.11),
                    Color(red: 0.00, green: 0.15, blue: 0.08),
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Ambient glow spot at top center
            RadialGradient(
                colors: [Color.shamrock.opacity(0.28), Color.clear],
                center: .init(x: 0.5, y: 0.25),
                startRadius: 0,
                endRadius: 260
            )
            .ignoresSafeArea()
            
            // Floating particles
            GeometryReader { g in
                ForEach(particles.indices, id: \.self) { i in
                    Circle()
                        .fill(Color.shamrock.opacity(particles[i].opacity))
                        .frame(width: particles[i].size, height: particles[i].size)
                        .position(x: particles[i].x * g.size.width, y: particles[i].y * g.size.height)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            store.screen = store.profile != nil ? .main : .setup
                        }
                    } label: {
                        Text("Skip")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white.opacity(0.70))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.10), in: Capsule())
                            .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 54)
                
                Spacer()
                
                let slide = slides[store.onboardPage]
                
                orbitView(emojis: slide.emojis, showEmojis: slide.showEmojis, icon: slide.icon)
                    .scaleEffect(on ? 1.0 : 0.2)
                    .opacity(on ? 1 : 0)
                    .animation(
                        .spring(response: 0.7, dampingFraction: 0.6).delay(0.05),
                        value: on
                    )
                
                Spacer().frame(height: 28)
                
                // Scattered floating emojis (decorative)
                if slide.showEmojis {
                    ZStack {
                        Text("🫁").font(.system(size: 22)).offset(x: 120, y: -10).opacity(0.75)
                        Text("🌱").font(.system(size: 18)).offset(x: -110, y: 8).opacity(0.70)
                        Text("💊").font(.system(size: 16)).offset(x: 90, y: 22).opacity(0.60)
                    }
                    .frame(height: 0)
                }
                
                VStack(spacing: 12) {
                    Text(slide.subtitle)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.shamrock.opacity(0.85))
                        .tracking(2)
                    Text(slide.title)
                        .font(.system(size: 34, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineSpacing(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 28)
                    Text(slide.body)
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.72))
                        .multilineTextAlignment(.leading)
                        .lineSpacing(5)
                        .padding(.horizontal, 28)
                }
                .id(store.onboardPage)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .offset(x: 0, y: 16)),
                    removal:   .opacity.combined(with: .offset(x: 0, y: -12))
                ))
                .animation(.easeInOut(duration: 0.35), value: store.onboardPage)
                
                Spacer().frame(height: 28)
                
                // Page dots
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i == store.onboardPage ? Color.shamrock : Color.white.opacity(0.25))
                            .frame(width: i == store.onboardPage ? 28 : 8, height: 8)
                            .animation(.spring(response: 0.4), value: store.onboardPage)
                    }
                }
                .padding(.horizontal, 28)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 20)
                
                // Continue button — bright green like target design
                Button {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        if store.onboardPage < 2 {
                            on = false
                            store.onboardPage += 1
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { on = true }
                        } else {
                            store.screen = store.profile != nil ? .main : .setup
                        }
                    }
                } label: {
                    HStack(spacing: 8) {
                        Text(store.onboardPage < 2 ? "Continue" : "Get Started")
                            .font(.system(size: 17, weight: .bold))
                        Image(systemName: store.onboardPage < 2 ? "arrow.right" : "sparkles")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(Color(red: 0.00, green: 0.18, blue: 0.09))
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.25, green: 1.0, blue: 0.45), Color(red: 0.10, green: 0.88, blue: 0.38)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: Color.shamrock.opacity(glowPulse ? 0.65 : 0.35), radius: glowPulse ? 20 : 10, y: 4)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 48)
                .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: glowPulse)
            }
        }
        .onAppear {
            on        = true
            glowPulse = true
            
            // Generate random particles
            particles = (0..<14).map { _ in
                (x: CGFloat.random(in: 0...1),
                 y: CGFloat.random(in: 0...0.8),
                 size: CGFloat.random(in: 2...5),
                 opacity: Double.random(in: 0.1...0.35))
            }
            
            orbitTimer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
                DispatchQueue.main.async {
                    self.ballAngle   = (self.ballAngle   + 1.1).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle0 = (self.emojiAngle0 + 0.55).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle1 = (self.emojiAngle1 - 0.45).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle2 = (self.emojiAngle2 + 0.55).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle3 = (self.emojiAngle3 - 0.45).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle4 = (self.emojiAngle4 + 0.55).truncatingRemainder(dividingBy: 360)
                    self.emojiAngle5 = (self.emojiAngle5 - 0.45).truncatingRemainder(dividingBy: 360)
                }
            }
        }
        .onDisappear {
            orbitTimer?.invalidate()
            orbitTimer = nil
        }
    }
    
    @ViewBuilder
    private func orbitView(emojis: [String], showEmojis: Bool, icon: String) -> some View {
        let orbitR: CGFloat = 118
        ZStack {
            // Outer glow rings
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(Color.shamrock.opacity(0.08 - Double(i) * 0.02), lineWidth: 1.5)
                    .frame(
                        width:  orbitR * 2 + CGFloat(i * 28),
                        height: orbitR * 2 + CGFloat(i * 28)
                    )
                    .scaleEffect(glowPulse ? 1.05 : 0.96)
                    .animation(
                        .easeInOut(duration: 2.4 + Double(i) * 0.4)
                        .repeatForever(autoreverses: true)
                        .delay(Double(i) * 0.18),
                        value: glowPulse
                    )
            }
            
            // Main orbit ring — bright green
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.shamrock.opacity(0.8),
                            Color.shamrockLight.opacity(0.3),
                            Color.shamrock.opacity(0.8)
                        ],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: orbitR * 2, height: orbitR * 2)
                .shadow(color: Color.shamrock.opacity(0.5), radius: 8)
            
            // Orbiting emojis
            if showEmojis && emojis.count >= 6 {
                Group {
                    emojiDot(emojis[0], emojiAngles[0], orbitR)
                    emojiDot(emojis[1], emojiAngles[1], orbitR)
                    emojiDot(emojis[2], emojiAngles[2], orbitR)
                    emojiDot(emojis[3], emojiAngles[3], orbitR)
                    emojiDot(emojis[4], emojiAngles[4], orbitR)
                    emojiDot(emojis[5], emojiAngles[5], orbitR)
                }
            }
            
            // Ball on orbit
            ZStack {
                Circle().fill(Color.shamrock.opacity(0.3)).frame(width: 22, height: 22).blur(radius: 6)
                Circle().fill(Color.shamrock).frame(width: 12, height: 12)
                    .shadow(color: .shamrock, radius: 8)
                    .shadow(color: Color.shamrockLight.opacity(0.9), radius: 14)
            }
            .offset(
                x: orbitR * CGFloat(cos(ballAngle * .pi / 180)),
                y: orbitR * CGFloat(sin(ballAngle * .pi / 180))
            )
            
            // Center glow + icon
            ZStack {
                Circle()
                    .fill(Color.shamrock.opacity(0.15))
                    .frame(width: 110, height: 110)
                    .blur(radius: 16)
                    .scaleEffect(glowPulse ? 1.12 : 0.90)
                    .animation(
                        .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                        value: glowPulse
                    )
                Circle()
                    .fill(Color(red: 0.00, green: 0.18, blue: 0.10).opacity(0.9))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle().stroke(Color.shamrock.opacity(0.35), lineWidth: 1.5)
                    )
                Text(icon)
                    .font(.system(size: 38))
                    .shadow(color: Color.white.opacity(0.5), radius: 8)
            }
        }
        .frame(width: orbitR * 2 + 70, height: orbitR * 2 + 70)
    }
    
    private func emojiDot(_ emoji: String, _ angle: Double, _ radius: CGFloat) -> some View {
        Text(emoji)
            .font(.system(size: 22))
            .shadow(color: Color.shamrock.opacity(0.5), radius: 6)
            .offset(
                x: radius * CGFloat(cos(angle * .pi / 180)),
                y: radius * CGFloat(sin(angle * .pi / 180))
            )
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: SETUP SCREEN
// ─────────────────────────────────────────────────────────────
struct SetupScreen: View {
    @EnvironmentObject var store: Store
    
    @State private var name       = ""
    @State private var age        = ""
    @State private var gender     = ""
    @State private var conditions = ""
    @State private var blood      = ""
    @State private var height     = ""
    @State private var weight     = ""
    @State private var emergency  = ""
    @State private var allergy    = ""
    @State private var on         = false
    
    var isReady: Bool { !name.isEmpty && !age.isEmpty }
    
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.00, green: 0.10, blue: 0.06),
                    Color(red: 0.00, green: 0.20, blue: 0.11),
                    Color(red: 0.00, green: 0.15, blue: 0.08)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
            RadialGradient(
                colors: [Color.shamrock.opacity(0.22), Color.clear],
                center: .init(x: 0.5, y: 0.1),
                startRadius: 0, endRadius: 260
            )
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    VStack(spacing: 8) {
                        Text("🩺")
                            .font(.system(size: 48))
                            .shadow(color: .white.opacity(0.5), radius: 12)
                        Text("Set Up Your Profile")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(.white)
                        Text("Your data stays private on this device.")
                            .font(.system(size: 13))
                            .foregroundColor(.white.opacity(0.80))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                    .padding(.bottom, 28)
                    .opacity(on ? 1 : 0)
                    .offset(y: on ? 0 : -14)
                    .animation(.easeOut(duration: 0.5), value: on)
                    
                    VStack(spacing: 14) {
                        EField(label: "YOUR NAME *",        ph: "e.g. Priya Sharma",          val: $name)
                        EField(label: "AGE *",              ph: "e.g. 24",                    val: $age, num: true)
                        HStack(spacing: 12) {
                            EField(label: "GENDER",         ph: "Female",  val: $gender).frame(maxWidth: .infinity)
                            EField(label: "BLOOD GROUP",    ph: "O+",      val: $blood).frame(maxWidth: .infinity)
                        }
                        HStack(spacing: 12) {
                            EField(label: "HEIGHT cm",      ph: "163",     val: $height, num: true).frame(maxWidth: .infinity)
                            EField(label: "WEIGHT kg",      ph: "58",      val: $weight, num: true).frame(maxWidth: .infinity)
                        }
                        EField(label: "MEDICAL CONDITIONS", ph: "e.g. Diabetes, Asthma",    val: $conditions)
                        EField(label: "KNOWN ALLERGIES",    ph: "e.g. Penicillin, Dust",     val: $allergy)
                        EField(label: "EMERGENCY CONTACT",  ph: "e.g. Mom: +91 98765 43210", val: $emergency)
                    }
                    .padding(20)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
                    .shadow(color: .black.opacity(0.08), radius: 14, y: 4)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                    .opacity(on ? 1 : 0)
                    .offset(y: on ? 0 : 20)
                    .animation(.easeOut(duration: 0.5).delay(0.1), value: on)
                    
                    Button {
                        guard isReady else { return }
                        store.saveProfile(UserProfile(
                            name: name, age: age, gender: gender,
                            conditions: conditions, bloodGroup: blood,
                            height: height, weight: weight,
                            emergencyContact: emergency, allergies: allergy
                        ))
                        withAnimation { store.screen = .main }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(isReady
                                      ? LinearGradient(
                                        colors: [.shamrock, Color(red: 0.00, green: 0.50, blue: 0.28)],
                                        startPoint: .leading, endPoint: .trailing)
                                      : LinearGradient(
                                        colors: [Color.gray.opacity(0.18), Color.gray.opacity(0.18)],
                                        startPoint: .leading, endPoint: .trailing)
                                )
                                .frame(height: 58)
                                .shadow(color: isReady ? .shamrock.opacity(0.45) : .clear,
                                        radius: 14, y: 4)
                            Text("Start My Health Journey →")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(isReady ? .white : .gray.opacity(0.5))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 50)
                    .opacity(on ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.18), value: on)
                }
            }
        }
        .onAppear { on = true }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: SHARED COMPONENTS
// ─────────────────────────────────────────────────────────────

struct EField: View {
    let label: String
    let ph:    String
    @Binding var val: String
    var num: Bool = false
    @Environment(\.colorScheme) var scheme
    
    private var isDark: Bool { scheme == .dark }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(isDark ? Color.shamrockLight : Color.shamrock.opacity(0.70))
                .tracking(1.2)
            TextField(ph, text: $val)
                .keyboardType(num ? .numberPad : .default)
                .foregroundColor(.primary)
                .padding(13)
                .background(
                    isDark ? Color.white.opacity(0.12) : Color.white,
                    in: RoundedRectangle(cornerRadius: 12)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.shamrock.opacity(0.3), lineWidth: 1.5)
                )
        }
    }
}

struct GreenBtn: View {
    let title:  String
    var icon:   String = ""
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if !icon.isEmpty {
                    Image(systemName: icon).font(.system(size: 15, weight: .bold))
                }
                Text(title).font(.system(size: 16, weight: .bold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [.shamrock, Color(red: 0.00, green: 0.50, blue: 0.28)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .shamrock.opacity(0.45), radius: 12, y: 4)
        }
    }
}

struct SevBadge: View {
    let severity: String
    var body: some View {
        Text(severity)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(sevColor(severity))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(sevColor(severity).opacity(0.12), in: Capsule())
            .overlay(Capsule().stroke(sevColor(severity).opacity(0.3), lineWidth: 1))
    }
}

func backBtn(_ action: @escaping () -> Void) -> some View {
    Button(action: action) {
        HStack(spacing: 6) {
            Image(systemName: "chevron.left").font(.system(size: 13, weight: .bold))
            Text("Back")
        }
        .font(.system(size: 13, weight: .semibold))
        .foregroundColor(.shamrock)
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.shamrock.opacity(0.08), in: Capsule())
    }
}

func cardTitle(_ t: String) -> some View {
    Text(t)
        .font(.system(size: 10, weight: .bold, design: .monospaced))
        .foregroundColor(.secondary)
        .tracking(1.2)
}
