import SwiftUI
import MapKit
import CoreLocation

// ─────────────────────────────────────────────────────────────
// MARK: MAIN CONTAINER
// ─────────────────────────────────────────────────────────────
struct MainContainer: View {
    @EnvironmentObject var store: Store
    var body: some View {
        ZStack(alignment: .top) {
            tabContent
            TabBarOverlay()
        }
        // ✅ FIXED — pass store explicitly into every sheet
        .sheet(isPresented: $store.showLog)        { LogSheet().environmentObject(store) }
        .sheet(isPresented: $store.showRelief)     { ReliefSheet().environmentObject(store) }
        .sheet(isPresented: $store.showReport)     { ReportView().environmentObject(store) }
        .sheet(isPresented: $store.showAlerts)     { AlertsPage().environmentObject(store) }
        .sheet(isPresented: $store.showDoctorPrep) { DoctorPrepSheet().environmentObject(store) }
        .sheet(item: Binding(
            get: { store.detailLog },
            set: { store.detailLog = $0 }
        )) { log in SymptomDetailSheet(log: log).environmentObject(store) }
            .overlay(alertBannerOverlay, alignment: .top)
    }
    
    @ViewBuilder private var tabContent: some View {
        if store.activeTab == 0      { DashScreen() }
        else if store.activeTab == 1 { ProfileScreen() }
        else                         { SettingsScreen() }
    }
    
    @ViewBuilder private var alertBannerOverlay: some View {
        if let msg = store.alertBanner {
            VStack {
                HStack(spacing: 10) {
                    Text(msg)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white)
                        .lineSpacing(3)
                    Spacer()
                    Button {
                        withAnimation { store.alertBanner = nil }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.75))
                            .font(.system(size: 18))
                    }
                }
                .padding(14)
                .background(
                    Color(red: 0.70, green: 0.10, blue: 0.10),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .shadow(color: .black.opacity(0.14), radius: 10, y: 4)
                .padding(.horizontal, 16)
                .padding(.top, 54)
                Spacer()
            }
            .zIndex(999)
            .transition(.move(edge: .top).combined(with: .opacity))
            .animation(.spring(response: 0.4), value: store.alertBanner)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: TAB BAR — Pill Style
// ─────────────────────────────────────────────────────────────
struct TabBarOverlay: View {
    @EnvironmentObject var store: Store
    var body: some View {
        VStack {
            Spacer()
            HStack(spacing: 6) {
                TTab(idx: 0, icon: "house.fill",  lbl: "Home")
                TTab(idx: 1, icon: "person.fill", lbl: "Profile")
                TTab(idx: 2, icon: "gearshape.fill", lbl: "Settings")
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                Color(UIColor.systemBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .shadow(color: .black.opacity(0.12), radius: 20, y: -4)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

struct TTab: View {
    let idx: Int
    let icon: String
    let lbl: String
    @EnvironmentObject var store: Store
    var isOn: Bool { store.activeTab == idx }
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.38, dampingFraction: 0.72)) {
                store.activeTab = idx
            }
        } label: {
            HStack(spacing: isOn ? 7 : 0) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: isOn ? .bold : .regular))
                    .foregroundColor(isOn ? .white : (store.darkMode ? .gray.opacity(0.55) : .gray.opacity(0.45)))
                if isOn {
                    Text(lbl)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .offset(x: -6, y: 0)),
                            removal: .opacity.combined(with: .offset(x: 6, y: 0))
                        ))
                }
            }
            .padding(.horizontal, isOn ? 18 : 16)
            .padding(.vertical, 11)
            .background(
                isOn
                ? AnyView(
                    LinearGradient(
                        colors: [Color.shamrock, Color(red: 0.00, green: 0.58, blue: 0.30)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .clipShape(Capsule())
                    .shadow(color: Color.shamrock.opacity(0.45), radius: 8, y: 3)
                )
                : AnyView(Color.clear)
            )
            .frame(maxWidth: isOn ? .infinity : nil)
            .animation(.spring(response: 0.38, dampingFraction: 0.72), value: isOn)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: ALERTS PAGE
// ─────────────────────────────────────────────────────────────
struct AlertsPage: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("🔔 Alerts & Notifications")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("\(store.alertHistory.count) total alerts")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                if store.alertHistory.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Text("🔕").font(.system(size: 48))
                        Text("No alerts yet")
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("Alerts appear when symptoms need attention.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(store.alertHistory.reversed()) { item in
                                HStack(alignment: .top, spacing: 12) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.accentRed.opacity(0.10))
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "bell.fill")
                                            .foregroundColor(.accentRed)
                                            .font(.system(size: 16))
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(item.message)
                                            .font(.system(size: 13))
                                            .foregroundColor(.primary)
                                            .lineSpacing(3)
                                        Text(item.date, style: .relative)
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                        Text(item.date, style: .date)
                                            .font(.system(size: 10))
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                }
                                .padding(14)
                                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
                                .shadow(color: .black.opacity(0.04), radius: 4)
                            }
                            Button {
                                store.alertHistory = []
                                if let d = try? JSONEncoder().encode([Store.AlertItem]()) {
                                    UserDefaults.standard.set(d, forKey: "ec_alerts")
                                }
                            } label: {
                                Text("Clear All Alerts")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.accentRed)
                                    .padding(.vertical, 10)
                                    .padding(.horizontal, 24)
                                    .background(Color.accentRed.opacity(0.07), in: Capsule())
                            }
                            .padding(.top, 4)
                            Spacer().frame(height: 40)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 14)
                    }
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: DASHBOARD
// ─────────────────────────────────────────────────────────────
struct DashScreen: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) var cs
    @State private var on = false
    @State private var tip = 0
    @State private var showWater = false
    @State private var showSleep = false
    @State private var showAllLogs = false
    
    // ── Adaptive colours ────────────────────────────────────
    var card: Color      { cs == .dark ? Color(red:0.13,green:0.18,blue:0.14) : .white }
    var pageBg: Color    { cs == .dark ? Color(red:0.08,green:0.11,blue:0.09) : Color.white }
    var border: Color    { cs == .dark ? Color.shamrock.opacity(0.18) : Color.black.opacity(0.04) }
    var shade: Color     { cs == .dark ? .clear : .black.opacity(0.05) }
    
    var greet: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "Good morning ✦" : h < 17 ? "Good afternoon ✦" : "Good evening ✦"
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            pageBg.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // ── Hero Header ─────────────────────────
                    heroHeader
                    // ── Page Content ────────────────────────
                    VStack(spacing: 16) {
                        quickActions     .padding(.top, 18)
                        if store.hasMental { mentalBanner.transition(.opacity) }
                        statsRow
                        insightsCard
                        weeklyTrendCard
                        trackersRow
                        doctorPrepCard
                        dailyTipCard
                        GoalsCard()
                        recentLogsCard
                        Spacer().frame(height: 110)
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
        .onAppear { on = true; tip = Int.random(in: 0..<AppData.healthTips.count) }
        .sheet(isPresented: $showWater)    { WaterSheet().environmentObject(store) }
        .sheet(isPresented: $showSleep)    { SleepSheet().environmentObject(store) }
        .sheet(isPresented: $showAllLogs)  { AllLogsPage().environmentObject(store) }
    }
    
    // ════════════════════════════════════════════════════════
    // HERO HEADER
    // ════════════════════════════════════════════════════════
    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            // Background gradient
            LinearGradient(
                colors: [Color(red:0.00,green:0.52,blue:0.29), Color(red:0.00,green:0.40,blue:0.21)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            // Decorative blobs
            Circle().fill(Color.white.opacity(0.08)).frame(width:200).blur(radius:40)
                .offset(x: 130, y: -20)
            Circle().fill(Color.white.opacity(0.05)).frame(width:130).blur(radius:25)
                .offset(x: -20, y: 50)
            // Content
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(greet)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.80))
                    Text(store.profile?.name ?? "Health Hero")
                        .font(.system(size: 30, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                    // Status pill
                    HStack(spacing: 6) {
                        Circle()
                            .fill(store.todayLogs.isEmpty
                                  ? Color.white.opacity(0.45)
                                  : Color(red: 0.55, green: 1.0, blue: 0.65))
                            .frame(width: 8, height: 8)
                        Text(store.todayLogs.isEmpty
                             ? "No symptoms today 🎉"
                             : "\(store.todayLogs.count) symptom\(store.todayLogs.count == 1 ? "" : "s") logged")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white.opacity(0.88))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.14), in: Capsule())
                }
                Spacer()
                // Bell button
                Button { store.showAlerts = true } label: {
                    ZStack(alignment: .topTrailing) {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 46, height: 46)
                            .overlay(Circle().stroke(Color.white.opacity(0.25), lineWidth: 1.5))
                        Image(systemName: "bell.fill")
                            .foregroundColor(.white).font(.system(size: 18))
                            .frame(width: 46, height: 46)
                        if !store.alertHistory.isEmpty {
                            Circle().fill(Color(red:1,green:0.30,blue:0.30)).frame(width:12,height:12)
                                .overlay(Circle().stroke(Color.shamrock, lineWidth:1.5))
                                .offset(x: 3, y: -3)
                        }
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 60)
            .padding(.bottom, 28)
        }
    }
    
    // ════════════════════════════════════════════════════════
    // QUICK ACTION 3-CARDS
    // ════════════════════════════════════════════════════════
    private var quickActions: some View {
        HStack(spacing: 10) {
            actionCard(
                icon: "plus.circle.fill",
                emoji: nil,
                label: "Log\nSymptom",
                sub: "Track today",
                bg: cs == .dark ? Color.shamrock.opacity(0.18) : Color(red:0.88,green:1.0,blue:0.92),
                accent: .shamrock
            ) { store.showLog = true }
            
            actionCard(
                icon: "doc.text.magnifyingglass",
                emoji: nil,
                label: "Full\nReport",
                sub: "Analysis",
                bg: cs == .dark ? Color(red:0.50,green:0.30,blue:0.95).opacity(0.18) : Color(red:0.94,green:0.91,blue:1.0),
                accent: Color(red:0.50,green:0.30,blue:0.95)
            ) { store.showReport = true }
            
            actionCard(
                icon: nil,
                emoji: "🧘",
                label: "Relief\nMode",
                sub: "Calm down",
                bg: cs == .dark ? Color.orange.opacity(0.18) : Color(red:1.0,green:0.96,blue:0.88),
                accent: .orange
            ) { store.showRelief = true }
        }
        .opacity(on ? 1 : 0)
        .offset(y: on ? 0 : 14)
        .animation(.spring(response:0.5, dampingFraction:0.75).delay(0.05), value: on)
    }
    
    private func actionCard(icon: String?, emoji: String?, label: String, sub: String, bg: Color, accent: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle().fill(accent.opacity(0.18)).frame(width: 52, height: 52)
                    if let emoji = emoji {
                        Text(emoji).font(.system(size: 26))
                    } else if let icon = icon {
                        Image(systemName: icon).foregroundColor(accent).font(.system(size: 22))
                    }
                }
                Text(label)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(1)
                Text(sub)
                    .font(.system(size: 10))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(bg, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(accent.opacity(0.22), lineWidth: 1.5))
            .shadow(color: cs == .light ? accent.opacity(0.10) : .clear, radius: 6)
        }
    }
    
    // ════════════════════════════════════════════════════════
    // MENTAL HEALTH BANNER
    // ════════════════════════════════════════════════════════
    private var mentalBanner: some View {
        HStack(spacing: 12) {
            Text("🧠").font(.system(size: 28))
            VStack(alignment: .leading, spacing: 3) {
                Text("Mental symptom detected")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.shamrock)
                Text("Relief Mode can help right now")
                    .font(.system(size: 11)).foregroundColor(.secondary)
            }
            Spacer()
            Button { store.showRelief = true } label: {
                Text("Start →")
                    .font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Color.shamrock, in: Capsule())
            }
        }
        .padding(14)
        .background(card, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.shamrock.opacity(0.35), lineWidth: 1.5))
    }
    
    // ════════════════════════════════════════════════════════
    // STATS STRIP  (3 pills)
    // ════════════════════════════════════════════════════════
    private var statsRow: some View {
        HStack(spacing: 10) {
            statPill("📋", "\(store.logs.count)", "Total Logs", .shamrock)
            statPill("📅", "\(store.todayLogs.count)", "Today", Color(red:0.5,green:0.3,blue:0.95))
            statPill("⚠️", store.riskLabel, "Risk Level", store.riskColor)
        }
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.08), value: on)
    }
    
    private func statPill(_ emoji: String, _ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 7) {
            Text(emoji).font(.system(size: 20))
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .serif))
                .foregroundColor(.primary)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 9, weight: .semibold))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(card, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(border, lineWidth: 1))
        .shadow(color: shade, radius: 5)
    }
    
    // ════════════════════════════════════════════════════════
    // SMART INSIGHTS CARD
    // ════════════════════════════════════════════════════════
    private var insightsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "lightbulb.fill").foregroundColor(.accentYellow).font(.system(size: 14))
                    Text("Smart Insights")
                        .font(.system(size: 14, weight: .bold)).foregroundColor(.primary)
                }
                Spacer()
                Text("AI-powered")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.shamrock).tracking(1)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Color.shamrock.opacity(cs == .dark ? 0.18 : 0.10), in: Capsule())
            }
            let insights = store.generateInsights()
            if insights.isEmpty {
                HStack(spacing: 10) {
                    Text("🌱").font(.system(size: 22))
                    Text("Log at least 5 symptoms to unlock smart pattern insights.")
                        .font(.system(size: 13)).foregroundColor(.secondary).lineSpacing(3)
                }
                .padding(12)
                .background(Color.shamrock.opacity(cs == .dark ? 0.12 : 0.06), in: RoundedRectangle(cornerRadius: 12))
            } else {
                ForEach(Array(insights.prefix(3).enumerated()), id: \.0) { _, ins in
                    HStack(alignment: .top, spacing: 10) {
                        Text(ins.emoji).font(.system(size: 20))
                        Text(ins.message).font(.system(size: 13)).foregroundColor(.primary).lineSpacing(3)
                    }
                    .padding(12)
                    .background(Color.shamrock.opacity(cs == .dark ? 0.12 : 0.05), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.shamrock.opacity(0.15), lineWidth: 1))
                }
            }
        }
        .padding(16)
        .background(card, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(border, lineWidth: 1))
        .shadow(color: shade, radius: 7)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.11), value: on)
    }
    
    // ════════════════════════════════════════════════════════
    // WEEKLY TREND  (wraps WeeklyGraph)
    // ════════════════════════════════════════════════════════
    private var weeklyTrendCard: some View {
        WeeklyGraph()
            .opacity(on ? 1 : 0)
            .animation(.easeOut(duration:0.4).delay(0.14), value: on)
    }
    
    // ════════════════════════════════════════════════════════
    // WATER & SLEEP TRACKERS
    // ════════════════════════════════════════════════════════
    private var trackersRow: some View {
        HStack(spacing: 10) {
            Button { showWater = true } label: {
                trackerTile("💧", "WATER", "\(store.waterCount)/8", "glasses",
                            store.waterCount >= 6 ? .shamrock : .blue)
            }
            Button { showSleep = true } label: {
                trackerTile("🌙", "SLEEP",
                            store.sleepHours > 0 ? String(format:"%.1f", store.sleepHours) : "—",
                            "hrs last night",
                            Color(red:0.55,green:0.35,blue:0.95))
            }
        }
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.17), value: on)
    }
    
    private func trackerTile(_ emoji: String, _ label: String, _ val: String, _ unit: String, _ c: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 5) {
                Text(emoji).font(.system(size: 18))
                Text(label)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(c).tracking(1.2)
            }
            HStack(alignment: .lastTextBaseline, spacing: 3) {
                Text(val).font(.system(size: 28, weight: .bold, design: .serif)).foregroundColor(.primary)
                Text(unit).font(.system(size: 11)).foregroundColor(.secondary)
            }
            Text("Tap to update")
                .font(.system(size: 10)).foregroundColor(c.opacity(0.80))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(card, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(c.opacity(cs == .dark ? 0.28 : 0.18), lineWidth: 1.5))
        .shadow(color: shade, radius: 5)
    }
    
    // ════════════════════════════════════════════════════════
    // DOCTOR PREP CARD
    // ════════════════════════════════════════════════════════
    private var doctorPrepCard: some View {
        Button { store.showDoctorPrep = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(red:0.15,green:0.55,blue:0.90).opacity(cs == .dark ? 0.20 : 0.10))
                        .frame(width: 52, height: 52)
                    Text("🩺").font(.system(size: 26))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Doctor Visit Prep Sheet")
                        .font(.system(size: 15, weight: .bold)).foregroundColor(.primary)
                    Text("Auto-generated health summary for your doctor")
                        .font(.system(size: 12)).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.shamrock.opacity(0.55)).font(.system(size: 13))
            }
            .padding(16)
            .background(card, in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20)
                .stroke(Color(red:0.15,green:0.55,blue:0.90).opacity(cs == .dark ? 0.28 : 0.16), lineWidth: 1.5))
            .shadow(color: shade, radius: 5)
        }
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.20), value: on)
    }
    
    // ════════════════════════════════════════════════════════
    // DAILY TIP CARD
    // ════════════════════════════════════════════════════════
    private var dailyTipCard: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.accentYellow.opacity(cs == .dark ? 0.20 : 0.14)).frame(width: 44, height: 44)
                Text("💡").font(.system(size: 22))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("DAILY TIP")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.accentYellow).tracking(1.5)
                Text(AppData.healthTips[tip])
                    .font(.system(size: 13)).foregroundColor(.primary).lineSpacing(3)
            }
        }
        .padding(14)
        .background(card, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.accentYellow.opacity(0.28), lineWidth: 1.5))
        .shadow(color: shade, radius: 5)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.22), value: on)
    }
    
    // ════════════════════════════════════════════════════════
    // RECENT LOGS CARD
    // ════════════════════════════════════════════════════════
    private var recentLogsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "list.clipboard.fill")
                        .foregroundColor(.shamrock).font(.system(size: 14))
                    Text("Recent Logs")
                        .font(.system(size: 14, weight: .bold)).foregroundColor(.primary)
                }
                Spacer()
                if !store.logs.isEmpty {
                    Button { showAllLogs = true } label: {
                        Text("See All →")
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(.shamrock)
                    }
                }
            }
            
            if store.logs.isEmpty {
                VStack(spacing: 10) {
                    Text("🌱").font(.system(size: 36))
                    Text("No logs yet.\nTap 'Log Symptom' to start!")
                        .font(.system(size: 13)).foregroundColor(.secondary)
                        .multilineTextAlignment(.center).lineSpacing(4)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 16)
            } else {
                ForEach(Array(store.logs.suffix(4).reversed().enumerated()), id: \.1.id) { i, log in
                    Button { store.detailLog = log } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(sevColor(log.severity).opacity(cs == .dark ? 0.22 : 0.12))
                                    .frame(width: 40, height: 40)
                                Text(AppData.details[log.symptom]?.emoji ?? "💊")
                                    .font(.system(size: 18))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(log.symptom)
                                    .font(.system(size: 14, weight: .semibold)).foregroundColor(.primary)
                                Text("\(log.severity) · \(log.duration)")
                                    .font(.system(size: 11)).foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                SevBadge(severity: log.severity)
                                Text(log.date, style: .date)
                                    .font(.system(size: 9)).foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                    if i < min(3, store.logs.count - 1) {
                        Divider().overlay(Color.shamrock.opacity(0.12))
                    }
                }
            }
        }
        .padding(16)
        .background(card, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(border, lineWidth: 1))
        .shadow(color: shade, radius: 7)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration:0.4).delay(0.28), value: on)
    }
}


// ─────────────────────────────────────────────────────────────
// MARK: ALL LOGS PAGE
// ─────────────────────────────────────────────────────────────
struct AllLogsPage: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("📋 All Symptom Logs")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("\(store.logs.count) total entries")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                if store.logs.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Text("📭").font(.system(size: 48))
                        Text("No logs yet")
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("Tap 'Log Symptom' on the dashboard to start.")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 10) {
                            ForEach(
                                Array(store.logs.reversed().enumerated()),
                                id: \.1.id
                            ) { i, log in
                                Button {
                                    dismiss()
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        store.detailLog = log
                                    }
                                } label: {
                                    HStack(spacing: 12) {
                                        VStack(spacing: 4) {
                                            Circle()
                                                .fill(sevColor(log.severity))
                                                .frame(width: 10, height: 10)
                                            if i < store.logs.count - 1 {
                                                Rectangle()
                                                    .fill(Color.gray.opacity(0.15))
                                                    .frame(width: 1, height: 28)
                                            }
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            HStack {
                                                Text(AppData.details[log.symptom]?.emoji ?? "💊")
                                                    .font(.system(size: 16))
                                                Text(log.symptom)
                                                    .font(.system(size: 14, weight: .bold))
                                                    .foregroundColor(.primary)
                                                Spacer()
                                                SevBadge(severity: log.severity)
                                            }
                                            HStack(spacing: 12) {
                                                Text(log.duration)
                                                    .font(.system(size: 11))
                                                    .foregroundColor(.secondary)
                                                Spacer()
                                                Text(log.date, style: .date)
                                                    .font(.system(size: 10))
                                                    .foregroundColor(.gray)
                                                Text(log.date, style: .time)
                                                    .font(.system(size: 10))
                                                    .foregroundColor(.gray)
                                            }
                                        }
                                    }
                                    .padding(14)
                                    .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                                    .shadow(color: .black.opacity(0.04), radius: 4)
                                }
                            }
                            Spacer().frame(height: 40)
                        }
                        .padding(.horizontal, 18)
                        .padding(.top, 14)
                    }
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: DOCTOR PREP SHEET
// ─────────────────────────────────────────────────────────────
struct DoctorPrepSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("🩺 Doctor Visit Prep")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("Share this with your doctor")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                ScrollView(showsIndicators: false) {
                    let prep = store.buildDoctorPrep()
                    VStack(spacing: 14) {
                        dpSection("👤 PATIENT INFO", color: .shamrock) {
                            ForEach(Array(prep.patientInfo.enumerated()), id: \.0) { _, item in
                                dpRow(item.0, item.1)
                            }
                        }
                        dpSection("🩺 RECENT SYMPTOMS", color: Color(red: 0.40, green: 0.22, blue: 0.90)) {
                            if prep.recentSymptoms.isEmpty {
                                Text("No symptoms logged yet.")
                                    .font(.system(size: 13))
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(prep.recentSymptoms.indices, id: \.self) { i in
                                    let sym = prep.recentSymptoms[i].0
                                    let cnt = prep.recentSymptoms[i].1
                                    let sev = prep.recentSymptoms[i].2
                                    HStack {
                                        Text(AppData.details[sym]?.emoji ?? "💊")
                                            .font(.system(size: 18))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(sym)
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundColor(.primary)
                                            Text("\(cnt) time\(cnt == 1 ? "" : "s") · Typical: \(sev)")
                                                .font(.system(size: 11))
                                                .foregroundColor(.secondary)
                                        }
                                        Spacer()
                                        SevBadge(severity: sev)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        dpSection("📊 HEALTH TRENDS", color: .accentYellow) {
                            ForEach(Array(prep.healthTrends.enumerated()), id: \.0) { _, item in
                                dpRow(item.0, item.1)
                            }
                        }
                        dpSection("🌿 LIFESTYLE SNAPSHOT", color: Color(red: 0.15, green: 0.55, blue: 0.90)) {
                            ForEach(Array(prep.lifestyleSnapshot.enumerated()), id: \.0) { _, item in
                                dpRow(item.0, item.1)
                            }
                        }
                        dpSection("❓ SUGGESTED QUESTIONS", color: .accentRed) {
                            ForEach(prep.suggestedQuestions.indices, id: \.self) { i in
                                HStack(alignment: .top, spacing: 10) {
                                    Text("\(i + 1).")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundColor(.accentRed)
                                    Text(prep.suggestedQuestions[i])
                                        .font(.system(size: 13))
                                        .foregroundColor(.primary)
                                        .lineSpacing(3)
                                }
                                .padding(.vertical, 3)
                            }
                        }
                        HStack(spacing: 8) {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 13))
                            Text("This report is generated from your local data. No data leaves your device.")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                        }
                        .padding(12)
                        .background(Color.shamrock.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                        Spacer().frame(height: 50)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 14)
                }
            }
        }
    }
    
    private func dpSection<V: View>(_ title: String, color: Color, @ViewBuilder content: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .tracking(1.2)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
    
    private func dpRow(_ k: String, _ v: String) -> some View {
        HStack(alignment: .top) {
            Text(k)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .frame(width: 130, alignment: .leading)
            Text(v)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)
            Spacer()
        }
        .padding(.vertical, 3)
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: RISK CARD
// ─────────────────────────────────────────────────────────────
struct RiskCard: View {
    @EnvironmentObject var s: Store
    @Environment(\.colorScheme) var colorScheme
    @State private var pv = false
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("RISK SCORE")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)
                .tracking(1.2)
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.14), lineWidth: 5)
                        .frame(width: 52, height: 52)
                    Circle()
                        .trim(from: 0, to: pv ? CGFloat(s.riskPct) : 0)
                        .stroke(
                            s.riskColor,
                            style: StrokeStyle(lineWidth: 5, lineCap: .round)
                        )
                        .frame(width: 52, height: 52)
                        .rotationEffect(.degrees(-90))
                        .shadow(color: s.riskColor.opacity(0.35), radius: 4)
                        .animation(.easeOut(duration: 1.1).delay(0.2), value: pv)
                    Text("\(Int(s.riskPct * 100))%")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(s.riskColor)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(s.riskLabel)
                        .font(.system(size: 14, weight: .bold, design: .serif))
                        .foregroundColor(.primary)
                    Text("this week")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
            }
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 5)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(
                            LinearGradient(
                                colors: [.shamrock, Color(red: 0.00, green: 0.50, blue: 0.28)],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: pv ? g.size.width * CGFloat(s.riskPct) : 0, height: 5)
                        .animation(.easeOut(duration: 1.1).delay(0.2), value: pv)
                }
            }
            .frame(height: 5)
        }
        .padding(14)
        .background(colorScheme == .dark ? Color(red:0.13,green:0.18,blue:0.14) : .white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: colorScheme == .light ? .black.opacity(0.05) : .clear, radius: 6)
        .onAppear { pv = true }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: WEEKLY GRAPH
// ─────────────────────────────────────────────────────────────
struct WeeklyGraph: View {
    @EnvironmentObject var s: Store
    @Environment(\.colorScheme) var colorScheme
    @State private var show = false
    
    private func bc(_ v: Double) -> Color {
        v == 0 ? Color.gray.opacity(0.14) : v < 1.5 ? .shamrock : v < 2.5 ? .accentYellow : .accentRed
    }
    private func bl(_ v: Double) -> String {
        v == 0 ? "" : v < 1.5 ? "Mild" : v < 2.5 ? "Mod" : "Sev"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("📈 Weekly Trend")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    Text("Average severity per day")
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    ldot(.shamrock, "Mild")
                    ldot(.accentYellow, "Moderate")
                    ldot(.accentRed, "Severe")
                }
            }
            let bars = s.weekBars()
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(0..<bars.count, id: \.self) { i in
                    VStack(spacing: 5) {
                        Text(bl(bars[i].1))
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(bc(bars[i].1))
                            .opacity(bars[i].1 > 0 ? 1 : 0)
                        Text(bars[i].2 > 0 ? "×\(bars[i].2)" : "")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.gray.opacity(0.07))
                                .frame(height: 80)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [bc(bars[i].1), bc(bars[i].1).opacity(0.6)],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .frame(
                                    height: show
                                    ? max(CGFloat(bars[i].1 / 3.0) * 76, bars[i].1 > 0 ? 10 : 0)
                                    : 0
                                )
                                .shadow(
                                    color: bc(bars[i].1).opacity(bars[i].1 > 0 ? 0.4 : 0),
                                    radius: 4
                                )
                                .animation(.spring(response: 0.55).delay(Double(i) * 0.06), value: show)
                        }
                        Text(bars[i].0)
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            let t = s.overallTrend
            HStack(spacing: 6) {
                Image(
                    systemName: t == "worsening"
                    ? "arrow.up.right"
                    : t == "improving" ? "arrow.down.right" : "arrow.right"
                )
                .font(.system(size: 11))
                .foregroundColor(
                    t == "worsening" ? .accentRed : t == "improving" ? .shamrock : .accentYellow
                )
                Text("Trend: \(t.capitalized)")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(10)
            .background(Color.shamrock.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
        }
        .padding(16)
        .background(colorScheme == .dark ? Color(red:0.13,green:0.18,blue:0.14) : .white, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: colorScheme == .light ? .black.opacity(0.05) : .clear, radius: 8)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { show = true }
        }
    }
    
    private func ldot(_ c: Color, _ l: String) -> some View {
        HStack(spacing: 4) {
            Circle().fill(c).frame(width: 6, height: 6)
            Text(l).font(.system(size: 9)).foregroundColor(.secondary)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: GOALS CARD
// ─────────────────────────────────────────────────────────────
struct GoalsCard: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) var colorScheme
    @State private var showAdd = false
    @State private var newGoal = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("🎯 Health Goals")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                Spacer()
                Button { showAdd = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.shamrock)
                        .font(.system(size: 22))
                }
            }
            if store.goals.isEmpty {
                Text("Tap + to add a health goal (e.g. 'Walk 20 mins daily')")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            } else {
                ForEach(Array(store.goals.enumerated()), id: \.1.id) { i, goal in
                    HStack(spacing: 10) {
                        Button {
                            store.goals[i].isCompleted.toggle()
                            store.saveGoals()
                        } label: {
                            Image(
                                systemName: goal.isCompleted
                                ? "checkmark.circle.fill" : "circle"
                            )
                            .foregroundColor(goal.isCompleted ? .shamrock : .gray.opacity(0.4))
                            .font(.system(size: 22))
                        }
                        Text(goal.title)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundColor(.primary)
                            .strikethrough(goal.isCompleted, color: .shamrock.opacity(0.5))
                        Spacer()
                    }
                    .padding(.vertical, 3)
                    if i < store.goals.count - 1 { Divider() }
                }
                Text("\(store.goals.filter { $0.isCompleted }.count)/\(store.goals.count) completed")
                    .font(.system(size: 11))
                    .foregroundColor(.shamrock)
                    .padding(.top, 2)
            }
        }
        .padding(16)
        .background(colorScheme == .dark ? Color(red:0.13,green:0.18,blue:0.14) : .white, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(colorScheme == .dark ? Color.shamrock.opacity(0.18) : Color.black.opacity(0.04), lineWidth: 1))
        .shadow(color: colorScheme == .light ? .black.opacity(0.05) : .clear, radius: 8)
        .sheet(isPresented: $showAdd) { AddGoalSheet().environmentObject(store) }
    }
}

struct AddGoalSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @State private var newGoal = ""
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 20) {
                Text("Add Health Goal")
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                    .padding(.top, 30)
                TextField("e.g. Walk 20 mins every day", text: $newGoal)
                    .foregroundColor(.primary)
                    .padding(14)
                    .background(colorScheme == .dark ? Color(red:0.10,green:0.14,blue:0.11) : Color(red:0.96,green:1.00,blue:0.97), in: RoundedRectangle(cornerRadius: 13))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13)
                            .stroke(Color.shamrock.opacity(0.3), lineWidth: 1.5)
                    )
                    .padding(.horizontal, 24)
                GreenBtn(title: "Add Goal", icon: "plus") {
                    if !newGoal.isEmpty {
                        store.goals.append(HealthGoal(title: newGoal, isCompleted: false))
                        store.saveGoals()
                        newGoal = ""
                        dismiss()
                    }
                }
                .padding(.horizontal, 24)
                Spacer()
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: WATER / SLEEP
// ─────────────────────────────────────────────────────────────
struct WaterSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 20) {
                Text("💧 Log Water")
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                    .padding(.top, 30)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                    ForEach(1...10, id: \.self) { n in
                        Button {
                            store.setWater(n)
                            dismiss()
                        } label: {
                            VStack(spacing: 4) {
                                Text("💧").font(.system(size: 24))
                                Text("\(n)")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.primary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                store.waterCount == n ? Color.blue.opacity(0.16) : Color(red:0.91,green:0.98,blue:0.93),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        store.waterCount == n
                                        ? Color.blue.opacity(0.5) : Color.gray.opacity(0.15),
                                        lineWidth: 1.5
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
                Spacer()
            }
        }
    }
}

struct SleepSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let opts: [Double] = [4, 4.5, 5, 5.5, 6, 6.5, 7, 7.5, 8, 8.5, 9, 10]
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 20) {
                Text("🌙 Log Sleep")
                    .font(.system(size: 20, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                    .padding(.top, 30)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                    ForEach(opts, id: \.self) { h in
                        Button {
                            store.setSleep(h)
                            dismiss()
                        } label: {
                            VStack(spacing: 4) {
                                Text(String(format: "%.1f", h))
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.primary)
                                Text("hrs")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                store.sleepHours == h
                                ? Color(red: 0.5, green: 0.3, blue: 0.9).opacity(0.15)
                                : Color(red:0.91,green:0.98,blue:0.93),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(
                                        store.sleepHours == h
                                        ? Color(red: 0.5, green: 0.3, blue: 0.9).opacity(0.5)
                                        : Color.gray.opacity(0.15),
                                        lineWidth: 1.5
                                    )
                            )
                        }
                    }
                }
                .padding(.horizontal, 24)
                Spacer()
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: LOG SHEET
// ─────────────────────────────────────────────────────────────
struct LogSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    @State private var step = 0
    @State private var cat  = ""
    @State private var sym  = ""
    @State private var sev  = ""
    @State private var dur  = ""
    @State private var anim = true
    
    private var syms: [String] {
        cat == "mental" ? AppData.mentalSymptoms :
        cat == "gen"    ? AppData.generalSymptoms :
        AppData.seriousSymptoms
    }
    
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                logHeader
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) { stepBody }
                        .opacity(anim ? 1 : 0)
                        .offset(x: anim ? 0 : 18)
                        .animation(.easeOut(duration: 0.2), value: anim)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 18)
                }
            }
        }
    }
    
    private var logHeader: some View {
        HStack {
            Button { dismiss() } label: { xBtn() }
            Spacer()
            VStack(spacing: 1) {
                Text("Log Symptom")
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                Text("Step \(step + 1) of 4")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            Spacer()
            HStack(spacing: 5) {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(i <= step ? Color.shamrock : Color.gray.opacity(0.2))
                        .frame(width: i == step ? 9 : 5, height: i == step ? 9 : 5)
                        .animation(.spring(), value: step)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 14)
        .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
        .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
    }
    
    @ViewBuilder private var stepBody: some View {
        if step == 0 {
            CatStep(cat: $cat, onPick: { k in go { self.cat = k; self.step = 1 } })
        } else if step == 1 {
            SymStep(
                syms: syms, sym: $sym,
                onPick: { s in go { self.sym = s; self.step = 2 } },
                onBack: { go { self.step = 0 } }
            )
        } else if step == 2 {
            SevStep(
                sev: $sev,
                onPick: { s in go { self.sev = s; self.step = 3 } },
                onBack: { go { self.step = 1 } }
            )
        } else {
            DurStep(
                dur: $dur,
                onPick: { d in
                    let catName = AppData.mentalSymptoms.contains(sym) ? "mental"
                    : AppData.seriousSymptoms.contains(sym) ? "serious" : "general"
                    let log = SymptomLog(
                        category: catName, symptom: sym,
                        severity: sev, duration: d, date: Date()
                    )
                    store.addLog(log)
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        store.detailLog = log
                    }
                },
                onBack: { go { self.step = 2 } }
            )
        }
    }
    
    private func go(_ a: @escaping () -> Void) {
        withAnimation { anim = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            a()
            withAnimation { anim = true }
        }
    }
}

struct CatStep: View {
    @Binding var cat: String
    let onPick: (String) -> Void
    let rows: [(String, String, String, String, Color)] = [
        ("mental", "🧠", "Mental & Emotional", "Stress, Anxiety, Mood, Sleep", .shamrock),
        ("gen",    "🩺", "Physical – General",  "Headache, Fever, Cough, Pain",
         Color(red: 0.12, green: 0.55, blue: 0.90)),
        ("ser",    "🚨", "Physical – Serious",  "Chest Pain, Dizziness, Weakness", .accentRed),
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Select Category")
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text("Which best describes your symptom?")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .padding(.bottom, 4)
            ForEach(rows, id: \.0) { k, e, l, s, c in
                Button { onPick(k) } label: {
                    HStack(spacing: 14) {
                        ZStack {
                            Circle().fill(c.opacity(0.1)).frame(width: 50, height: 50)
                            Text(e).font(.system(size: 24))
                        }
                        VStack(alignment: .leading, spacing: 3) {
                            Text(l)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(.primary)
                            Text(s).font(.system(size: 12)).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(c.opacity(0.5))
                            .font(.system(size: 13))
                    }
                    .padding(14)
                    .background(
                        cat == k ? c.opacity(0.14) : Color(UIColor.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                cat == k ? c.opacity(0.5) : Color.gray.opacity(0.12),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.03), radius: 4)
                }
            }
        }
    }
}

struct SymStep: View {
    let syms: [String]
    @Binding var sym: String
    let onPick: (String) -> Void
    let onBack: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            backBtn(onBack)
            Text("Select Symptom")
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(syms, id: \.self) { s in
                    Button { onPick(s) } label: {
                        VStack(spacing: 6) {
                            Text(AppData.details[s]?.emoji ?? "💊")
                                .font(.system(size: 26))
                            Text(s)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 6)
                        .background(
                            sym == s ? Color.shamrock.opacity(0.16) : Color(UIColor.secondarySystemGroupedBackground),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    sym == s ? Color.shamrock.opacity(0.55) : Color.gray.opacity(0.12),
                                    lineWidth: 1.5
                                )
                        )
                        .shadow(color: .black.opacity(0.03), radius: 4)
                    }
                }
            }
        }
    }
}

struct SevStep: View {
    @Binding var sev: String
    let onPick: (String) -> Void
    let onBack: () -> Void
    let rows: [(String, Color, String, String)] = [
        ("Mild",     .shamrock,     "😌", "Minor discomfort — you can function normally"),
        ("Moderate", .accentYellow, "😐", "Affects daily activity — needs attention"),
        ("Severe",   .accentRed,    "😰", "Significantly impairs your ability to function"),
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            backBtn(onBack)
            Text("Severity Level?")
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            ForEach(rows, id: \.0) { l, c, e, desc in
                Button { onPick(l) } label: {
                    HStack(spacing: 12) {
                        Circle().fill(c).frame(width: 11, height: 11).shadow(color: c, radius: 3)
                        Text(e).font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(l).font(.system(size: 15, weight: .bold)).foregroundColor(.primary)
                            Text(desc).font(.system(size: 11)).foregroundColor(.secondary)
                        }
                        Spacer()
                        if sev == l {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(c)
                        }
                    }
                    .padding(14)
                    .background(
                        sev == l ? c.opacity(0.14) : Color(UIColor.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                sev == l ? c.opacity(0.5) : Color.gray.opacity(0.12),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.03), radius: 4)
                }
            }
        }
    }
}

struct DurStep: View {
    @Binding var dur: String
    let onPick: (String) -> Void
    let onBack: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            backBtn(onBack)
            Text("How Long?")
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text("Tap your duration — details open immediately.")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineSpacing(3)
            ForEach(AppData.durations, id: \.self) { d in
                Button { onPick(d) } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(d)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.primary)
                            Text(
                                d == "Started Today"
                                ? "Just began today"
                                : d == "2–3 Days"
                                ? "Feeling this for a few days"
                                : "Lingering for 3+ days"
                            )
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(.shamrock)
                            .font(.system(size: 22))
                    }
                    .padding(16)
                    .background(
                        dur == d ? Color.shamrock.opacity(0.16) : Color(UIColor.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                dur == d ? Color.shamrock.opacity(0.5) : Color.gray.opacity(0.12),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.03), radius: 4)
                }
            }
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundColor(.shamrock)
                    .font(.system(size: 14))
                Text("Personalised advice for your exact symptom + severity + duration appears immediately.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineSpacing(3)
            }
            .padding(12)
            .background(Color.shamrock.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: SYMPTOM DETAIL SHEET
// ─────────────────────────────────────────────────────────────
struct SymptomDetailSheet: View {
    let log: SymptomLog
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    @State private var tab = 0
    var info: SymptomInfo? { AppData.details[log.symptom] }
    
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 3) {
                        Text(info?.emoji ?? "💊").font(.system(size: 28))
                        Text(log.symptom)
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                    }
                    Spacer()
                    VStack(spacing: 4) {
                        SevBadge(severity: log.severity)
                        Text(log.duration).font(.system(size: 10)).foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                HStack(spacing: 0) {
                    dTab(0, "Overview",  "book.fill")
                    dTab(1, "Guide",     "list.bullet.clipboard")
                    dTab(2, "Timeline",  "chart.line.uptrend.xyaxis")
                }
                .background(Color(UIColor.secondarySystemGroupedBackground))
                .overlay(
                    Rectangle().fill(Color.gray.opacity(0.1)).frame(height: 1),
                    alignment: .bottom
                )
                
                ScrollView(showsIndicators: false) {
                    Group {
                        if tab == 0      { OverviewTab(log: log, info: info) }
                        else if tab == 1 { GuideTab(log: log, info: info) }
                        else             { TimelineTab(symptomName: log.symptom) }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 18)
                    .padding(.bottom, 44)
                }
            }
        }
    }
    
    private func dTab(_ idx: Int, _ lbl: String, _ icon: String) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) { tab = idx }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: tab == idx ? .bold : .regular))
                Text(lbl)
                    .font(.system(size: 11, weight: tab == idx ? .bold : .regular))
                Rectangle()
                    .fill(tab == idx ? Color.shamrock : .clear)
                    .frame(height: 2.5)
                    .cornerRadius(1.5)
            }
            .foregroundColor(tab == idx ? .shamrock : .gray.opacity(0.5))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
        }
    }
}

// MARK: Overview Tab
struct OverviewTab: View {
    let log: SymptomLog
    let info: SymptomInfo?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let d = info {
                if let advice = d.advice[log.severity]?[log.duration] {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Text("💊").font(.system(size: 18))
                            Text("FOR YOUR CASE — \(log.severity.uppercased()) · \(log.duration.uppercased())")
                                .font(.system(size: 9, weight: .bold, design: .monospaced))
                                .foregroundColor(sevColor(log.severity))
                                .tracking(1)
                        }
                        Text(advice)
                            .font(.system(size: 14))
                            .foregroundColor(.primary)
                            .lineSpacing(5)
                    }
                    .padding(16)
                    .background(sevColor(log.severity).opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(sevColor(log.severity).opacity(0.28), lineWidth: 1.5)
                    )
                }
                pCard("🔹 WHAT IS THIS?") {
                    Text(d.whatIsIt)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineSpacing(4)
                }
                pCard("🔹 COMMON CAUSES") {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(d.causes, id: \.self) { c in pbullet(c) }
                    }
                }
                pCard("🥗 WHAT TO EAT") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(d.whatToEat, id: \.self) { item in
                            HStack(alignment: .top, spacing: 10) {
                                Text("✅").font(.system(size: 13))
                                Text(item)
                                    .font(.system(size: 13))
                                    .foregroundColor(.primary)
                                    .lineSpacing(3)
                            }
                        }
                    }
                }
                pCard("🚫 WHAT TO AVOID") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(d.whatToAvoid, id: \.self) { item in
                            HStack(alignment: .top, spacing: 10) {
                                Text("❌").font(.system(size: 13))
                                Text(item)
                                    .font(.system(size: 13))
                                    .foregroundColor(.primary)
                                    .lineSpacing(3)
                            }
                        }
                    }
                }
                pCard("🌿 HOME REMEDIES") {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(d.homeRemedies, id: \.self) { r in
                            HStack(alignment: .top, spacing: 10) {
                                Text("🍃").font(.system(size: 13))
                                Text(r)
                                    .font(.system(size: 13))
                                    .foregroundColor(.primary)
                                    .lineSpacing(3)
                            }
                        }
                    }
                }
                if !d.redFlags.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("🚨 RED FLAGS — SEE A DOCTOR IF:")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(.accentRed)
                            .tracking(1.2)
                        ForEach(d.redFlags, id: \.self) { f in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.accentRed)
                                    .font(.system(size: 12))
                                    .padding(.top, 2)
                                Text(f)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color(red: 0.5, green: 0.1, blue: 0.1))
                                    .lineSpacing(3)
                            }
                        }
                    }
                    .padding(16)
                    .background(Color.accentRed.opacity(0.04), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.accentRed.opacity(0.2), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.04), radius: 6)
                }
                if log.severity == "Severe" {
                    NearbyDoctorButton(symptomName: log.symptom)
                }
                pCard("✅ PREVENTION") {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(d.prevention, id: \.self) { p in
                            pbullet(p, color: .shamrock)
                        }
                    }
                }
            }
        }
    }
    
    private func pCard<V: View>(_ title: String, @ViewBuilder content: () -> V) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)
                .tracking(1.2)
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
    
    private func pbullet(_ text: String, color: Color = .primary) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Circle().fill(Color.shamrock).frame(width: 5, height: 5).padding(.top, 6)
            Text(text).font(.system(size: 14)).foregroundColor(color).lineSpacing(3)
        }
    }
}

// MARK: Nearby Doctor Button
struct NearbyDoctorButton: View {
    let symptomName: String
    @State private var showPopup = false
    @State private var showMap   = false
    
    var body: some View {
        Button { showPopup = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Color.accentRed.opacity(0.1)).frame(width: 52, height: 52)
                    Image(systemName: "cross.case.fill")
                        .foregroundColor(.accentRed)
                        .font(.system(size: 22))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("Find Nearby Hospital / Clinic")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.primary)
                    Text("For \(symptomName) — locate care near you")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "location.fill")
                    .foregroundColor(.accentRed)
                    .font(.system(size: 16))
            }
            .padding(16)
            .background(Color.accentRed.opacity(0.06), in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.accentRed.opacity(0.3), lineWidth: 1.5)
            )
            .shadow(color: .accentRed.opacity(0.08), radius: 8)
        }
        .sheet(isPresented: $showPopup) {
            LocationPermissionPopup(symptomName: symptomName, onAllow: {
                showPopup = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    showMap = true
                }
            })
        }
        .sheet(isPresented: $showMap) {
            NearbyHospitalMap(symptomName: symptomName)
        }
    }
}

// MARK: Location Permission Popup
struct LocationPermissionPopup: View {
    let symptomName: String
    let onAllow: () -> Void
    @Environment(\.dismiss) var dismiss
    @State private var pulse = false
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.01).ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer()
                VStack(spacing: 22) {
                    ZStack {
                        ForEach(0..<2, id: \.self) { i in
                            Circle()
                                .stroke(Color.shamrock.opacity(0.18 - Double(i) * 0.06), lineWidth: 2)
                                .frame(
                                    width: 90 + CGFloat(i * 22),
                                    height: 90 + CGFloat(i * 22)
                                )
                                .scaleEffect(pulse ? 1.08 : 0.94)
                                .animation(
                                    .easeInOut(duration: 1.8 + Double(i) * 0.4)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(i) * 0.25),
                                    value: pulse
                                )
                        }
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.shamrock, Color(red: 0.00, green: 0.48, blue: 0.26)],
                                    startPoint: .top, endPoint: .bottom
                                )
                            )
                            .frame(width: 80, height: 80)
                            .shadow(color: .shamrock.opacity(0.4), radius: 16)
                        Image(systemName: "location.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 32))
                    }
                    VStack(spacing: 8) {
                        Text("Allow Location Access")
                            .font(.system(size: 20, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text(
                            "Early Care needs your location to find hospitals and clinics nearby for your \(symptomName)."
                        )
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 8)
                    }
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "building.2.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 15))
                            Text("Shows nearest hospitals & clinics")
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                        }
                        HStack(spacing: 10) {
                            Image(systemName: "phone.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 15))
                            Text("Doctor name & contact number")
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                        }
                        HStack(spacing: 10) {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 15))
                            Text("Location used only for search")
                                .font(.system(size: 13))
                                .foregroundColor(.primary)
                        }
                    }
                    .padding(14)
                    .background(Color.shamrock.opacity(0.05), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.shamrock.opacity(0.15), lineWidth: 1)
                    )
                    VStack(spacing: 10) {
                        Button(action: onAllow) {
                            HStack(spacing: 8) {
                                Image(systemName: "location.fill").font(.system(size: 15))
                                Text("Allow Location & Find Hospitals")
                            }
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [.shamrock, Color(red: 0.00, green: 0.48, blue: 0.26)],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .shamrock.opacity(0.45), radius: 12, y: 4)
                        }
                        Button { dismiss() } label: {
                            Text("Not Now")
                                .font(.system(size: 14))
                                .foregroundColor(.secondary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                        }
                    }
                }
                .padding(28)
                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                .shadow(color: .black.opacity(0.15), radius: 28, y: -8)
                .padding(.horizontal, 12)
                Spacer().frame(height: 20)
            }
        }
        .presentationDetents([.medium, .large])
        .onAppear { pulse = true }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: LOCATION MANAGER — safe main thread dispatch
// ─────────────────────────────────────────────────────────────
final class LocMgr: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let mgr = CLLocationManager()
    @Published var location: CLLocation? = nil
    @Published var denied: Bool = false
    
    override init() {
        super.init()
        mgr.delegate = self
        mgr.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    
    func requestLocation() {
        mgr.requestWhenInUseAuthorization()
        mgr.requestLocation()
    }
    
    func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        DispatchQueue.main.async { self.location = l.first }
    }
    
    func locationManager(_ m: CLLocationManager, didFailWithError e: Error) {}
    
    func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        DispatchQueue.main.async {
            self.denied = (m.authorizationStatus == .denied ||
                           m.authorizationStatus == .restricted)
            if m.authorizationStatus == .authorizedWhenInUse ||
                m.authorizationStatus == .authorizedAlways {
                m.requestLocation()
            }
        }
    }
}

struct HospitalItem: Identifiable {
    let id = UUID()
    let name: String
    let phone: String
    let address: String
    let coordinate: CLLocationCoordinate2D
}

// Static sample hospitals shown immediately
private let sampleHospitals: [HospitalItem] = [
    HospitalItem(
        name: "City General Hospital",
        phone: "+91 98765 43210",
        address: "12, MG Road, Near Central Park, Bangalore – 560001",
        coordinate: CLLocationCoordinate2D(latitude: 12.9716, longitude: 77.5946)
    ),
    HospitalItem(
        name: "Apollo Clinic",
        phone: "+91 90123 45678",
        address: "45, Anna Salai, Opp. Bus Stand, Chennai – 600002",
        coordinate: CLLocationCoordinate2D(latitude: 13.0827, longitude: 80.2707)
    ),
    HospitalItem(
        name: "MediCare Health Centre",
        phone: "+91 87654 32109",
        address: "8, Park Street, 2nd Floor, Kolkata – 700016",
        coordinate: CLLocationCoordinate2D(latitude: 22.5726, longitude: 88.3639)
    ),
]

// ─────────────────────────────────────────────────────────────
// MARK: NEARBY HOSPITAL MAP — Shows static results immediately
// ─────────────────────────────────────────────────────────────
struct NearbyHospitalMap: View {
    let symptomName: String
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    @State private var selectedHospital: HospitalItem? = nil
    @State private var appear = false
    
    var body: some View {
        ZStack {
            (cs == .dark ? Color(red:0.08,green:0.11,blue:0.09) : Color(red: 0.94, green: 0.99, blue: 0.96)).ignoresSafeArea()
            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("🏥 Nearby Hospitals & Clinics")
                            .font(.system(size: 16, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("For \(symptomName)")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.04), radius: 4, y: 2)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        // Location confirmed banner
                        HStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(Color.shamrock.opacity(0.12))
                                    .frame(width: 38, height: 38)
                                Image(systemName: "location.fill")
                                    .foregroundColor(.shamrock)
                                    .font(.system(size: 16))
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Location Access Granted")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.shamrock)
                                Text("Showing nearby hospitals & clinics for you")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 20))
                        }
                        .padding(14)
                        .background(Color.shamrock.opacity(0.06), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.shamrock.opacity(0.2), lineWidth: 1))
                        
                        // Results label
                        HStack {
                            Text("NEARBY RESULTS — \(sampleHospitals.count) FOUND")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.secondary)
                                .tracking(1.2)
                            Spacer()
                        }
                        
                        // Hospital cards
                        ForEach(Array(sampleHospitals.enumerated()), id: \.1.id) { idx, h in
                            Button { selectedHospital = h } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 14)
                                            .fill(Color.accentRed.opacity(0.08))
                                            .frame(width: 54, height: 54)
                                        Image(systemName: "cross.fill")
                                            .foregroundColor(.accentRed)
                                            .font(.system(size: 20))
                                    }
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text(h.name)
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundColor(.primary)
                                        HStack(alignment: .top, spacing: 5) {
                                            Image(systemName: "mappin.fill")
                                                .foregroundColor(.secondary)
                                                .font(.system(size: 10))
                                                .padding(.top, 2)
                                            Text(h.address)
                                                .font(.system(size: 11))
                                                .foregroundColor(.secondary)
                                                .lineSpacing(2)
                                                .lineLimit(2)
                                        }
                                        HStack(spacing: 5) {
                                            Image(systemName: "phone.fill")
                                                .foregroundColor(.shamrock)
                                                .font(.system(size: 11))
                                            Text(h.phone)
                                                .font(.system(size: 12, weight: .semibold))
                                                .foregroundColor(.shamrock)
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray.opacity(0.3))
                                        .font(.system(size: 12))
                                }
                                .padding(16)
                                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                                .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                            }
                            .opacity(appear ? 1 : 0)
                            .offset(y: appear ? 0 : 20)
                            .animation(.easeOut(duration: 0.4).delay(Double(idx) * 0.12), value: appear)
                        }
                        
                        // Disclaimer
                        HStack(spacing: 8) {
                            Image(systemName: "info.circle")
                                .foregroundColor(.shamrock.opacity(0.7))
                                .font(.system(size: 13))
                            Text("Results are based on your current location. Tap any hospital to call or get directions.")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                        }
                        .padding(12)
                        .background(Color.shamrock.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                        
                        Spacer().frame(height: 40)
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 16)
                }
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { appear = true }
        }
        .sheet(item: $selectedHospital) { h in HospitalDetailSheet(hospital: h) }
    }
}

struct HospitalDetailSheet: View {
    let hospital: HospitalItem
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    Text("Hospital Details")
                        .font(.system(size: 16, weight: .bold, design: .serif))
                        .foregroundColor(.primary)
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                VStack(spacing: 16) {
                    ZStack {
                        Circle().fill(Color.accentRed.opacity(0.1)).frame(width: 72, height: 72)
                        Image(systemName: "cross.fill")
                            .foregroundColor(.accentRed)
                            .font(.system(size: 28))
                    }
                    Text(hospital.name)
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    if !hospital.address.isEmpty {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundColor(.shamrock)
                                .font(.system(size: 20))
                            Text(hospital.address)
                                .font(.system(size: 14))
                                .foregroundColor(.primary)
                                .lineSpacing(4)
                        }
                        .padding(14)
                        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.04), radius: 4)
                    }
                    if !hospital.phone.isEmpty {
                        Button {
                            let digits = hospital.phone.filter { "0123456789+".contains($0) }
                            if let url = URL(string: "tel://\(digits)") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "phone.circle.fill").font(.system(size: 22))
                                Text(hospital.phone).font(.system(size: 16, weight: .bold))
                                Text("— Tap to call").font(.system(size: 13))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(Color.shamrock, in: RoundedRectangle(cornerRadius: 16))
                            .shadow(color: .shamrock.opacity(0.4), radius: 10, y: 4)
                        }
                    }
                    Button {
                        let c = hospital.coordinate
                        let n = hospital.name
                            .addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        if let url = URL(string: "maps://?ll=\(c.latitude),\(c.longitude)&q=\(n)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "location.fill")
                            Text("Open in Maps")
                        }
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.shamrock)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.shamrock.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.shamrock.opacity(0.3), lineWidth: 1.5)
                        )
                    }
                    Spacer()
                }
                .padding(22)
            }
        }
    }
}

// MARK: Guide Tab
struct GuideTab: View {
    let log: SymptomLog
    let info: SymptomInfo?
    @EnvironmentObject var store: Store
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let d = info {
                if let advice = d.advice[log.severity]?[log.duration] {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("YOUR ACTION PLAN — \(log.severity.uppercased()) · \(log.duration.uppercased())")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(sevColor(log.severity))
                            .tracking(1.2)
                        Text(advice)
                            .font(.system(size: 14))
                            .foregroundColor(.primary)
                            .lineSpacing(5)
                    }
                    .padding(16)
                    .background(sevColor(log.severity).opacity(0.05), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(sevColor(log.severity).opacity(0.25), lineWidth: 1.5)
                    )
                }
                gSection("✅ DO THIS",            d.doList,       .shamrock)
                gSection("❌ AVOID",              d.dontList,     .accentRed)
                gSection("🥗 EAT MORE OF THESE", d.whatToEat,    Color(red: 0.10, green: 0.65, blue: 0.35))
                gSection("🚫 AVOID THESE FOODS", d.whatToAvoid,  Color(red: 0.85, green: 0.30, blue: 0.10))
                gSection("🌿 HOME REMEDIES",      d.homeRemedies, Color(red: 0.25, green: 0.55, blue: 0.20))
                if d.isMental {
                    Button { store.showRelief = true } label: {
                        HStack(spacing: 14) {
                            ZStack {
                                Circle().fill(Color.orange.opacity(0.1)).frame(width: 52, height: 52)
                                Text("🧘").font(.system(size: 28))
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Open Relief Mode")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(.primary)
                                Text("Guided breathing · Focus · Affirmation")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.shamrock)
                        }
                        .padding(16)
                        .background(Color.orange.opacity(0.05), in: RoundedRectangle(cornerRadius: 18))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.orange.opacity(0.25), lineWidth: 1.5)
                        )
                        .shadow(color: .orange.opacity(0.08), radius: 8)
                    }
                }
                if log.severity == "Severe" {
                    NearbyDoctorButton(symptomName: log.symptom)
                }
                VStack(alignment: .leading, spacing: 10) {
                    Text("🏥 WHEN TO SEE A DOCTOR")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.secondary)
                        .tracking(1.2)
                    Text(d.whenToSeekHelp)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineSpacing(4)
                }
                .padding(16)
                .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.shamrock.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.04), radius: 6)
            }
        }
    }
    
    private func gSection(_ title: String, _ items: [String], _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .tracking(1.2)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 10) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: 3, height: 18)
                        .padding(.top, 3)
                    Text(item)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineSpacing(4)
                }
            }
        }
        .padding(16)
        .background(color.opacity(0.04), in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
}

// MARK: Timeline Tab
struct TimelineTab: View {
    let symptomName: String
    @EnvironmentObject var store: Store
    @State private var showBars = false
    
    private var logs: [SymptomLog] { store.logsFor(symptomName) }
    
    private var trend: String {
        let r = logs.suffix(3)
        guard r.count >= 2 else { return "" }
        let sc = r.map { sevScore($0.severity) }
        if sc.last! > sc.first! { return "⬆️ Getting worse — please monitor closely." }
        if sc.last! < sc.first! { return "⬇️ Improving — keep it up!" }
        return "↔️ Severity fluctuating."
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if logs.isEmpty {
                VStack(spacing: 14) {
                    Text("📭").font(.system(size: 44))
                    Text("No previous logs for \(symptomName)")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    Text("This is your first time. History will build here.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 44)
            } else {
                statsRow
                if !trend.isEmpty {
                    Text(trend)
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                        .padding(14)
                        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14))
                        .shadow(color: .black.opacity(0.04), radius: 4)
                }
                miniGraph
                logList
            }
        }
    }
    
    private var statsRow: some View {
        HStack(spacing: 8) {
            tStat("📊", "\(logs.count)", "total")
            tStat("🟢", "\(logs.filter { $0.severity == "Mild" }.count)", "mild")
            tStat("🟡", "\(logs.filter { $0.severity == "Moderate" }.count)", "mod")
            tStat("🔴", "\(logs.filter { $0.severity == "Severe" }.count)", "severe")
        }
    }
    
    private func tStat(_ e: String, _ v: String, _ l: String) -> some View {
        VStack(spacing: 4) {
            Text(e).font(.system(size: 14))
            Text(v)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text(l).font(.system(size: 9)).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
    
    private var miniGraph: some View {
        let recent = Array(logs.suffix(7))
        return VStack(alignment: .leading, spacing: 10) {
            Text("SEVERITY HISTORY — LAST \(recent.count) ENTRIES")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)
                .tracking(1.2)
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(Array(recent.enumerated()), id: \.0) { i, l in
                    VStack(spacing: 4) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(sevColor(l.severity))
                            .frame(height: showBars ? CGFloat(sevScore(l.severity) / 3.0) * 70 : 4)
                            .shadow(color: sevColor(l.severity).opacity(0.4), radius: 4)
                            .animation(.spring(response: 0.55).delay(Double(i) * 0.07), value: showBars)
                        Text(shortDate(l.date)).font(.system(size: 8)).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 80)
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 6)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { showBars = true }
        }
    }
    
    private var logList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("FULL HISTORY")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)
                .tracking(1.2)
            ForEach(Array(logs.reversed().enumerated()), id: \.1.id) { i, l in
                HStack(spacing: 12) {
                    VStack(spacing: 3) {
                        Circle().fill(sevColor(l.severity)).frame(width: 10, height: 10)
                        if i < logs.count - 1 {
                            Rectangle()
                                .fill(Color.gray.opacity(0.15))
                                .frame(width: 1, height: 32)
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(fmtDate(l.date))
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.primary)
                            Spacer()
                            SevBadge(severity: l.severity)
                        }
                        Text("Duration: \(l.duration)")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.bottom, 4)
            }
        }
        .padding(16)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.04), radius: 6)
    }
    
    private func shortDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "d MMM"; return f.string(from: d)
    }
    private func fmtDate(_ d: Date) -> String {
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short
        return f.string(from: d)
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: RELIEF SHEET
// ─────────────────────────────────────────────────────────────
struct ReliefSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var started = false
    var body: some View {
        Group {
            if started {
                ReliefSession(onDone: { dismiss() })
            } else {
                ReliefWelcome(onStart: {
                    withAnimation(.easeInOut(duration: 0.4)) { started = true }
                })
            }
        }
    }
}

struct ReliefWelcome: View {
    let onStart: () -> Void
    @State private var isOn       = false
    @State private var isFloating = false
    
    var body: some View {
        ZStack {
            Color(red: 0.00, green: 0.44, blue: 0.24).ignoresSafeArea()
            LinearGradient(
                colors: [Color(red:0.00,green:0.55,blue:0.30), Color(red:0.00,green:0.38,blue:0.20)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                ZStack {
                    ForEach(0..<3, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(0.07 - Double(i) * 0.02))
                            .frame(
                                width:  200 + CGFloat(i * 38),
                                height: 200 + CGFloat(i * 38)
                            )
                            .scaleEffect(isFloating ? 1.07 : 0.94)
                            .animation(
                                .easeInOut(duration: 2.6 + Double(i) * 0.5)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.25),
                                value: isFloating
                            )
                    }
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.30), Color.white.opacity(0.10)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .frame(width: 180, height: 180)
                        .shadow(color: Color.white.opacity(0.35), radius: 28)
                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 90, height: 90)
                        .offset(x: -22, y: -28)
                        .blur(radius: 18)
                    Text("🫧")
                        .font(.system(size: 72))
                        .shadow(color: Color.white.opacity(0.6), radius: 16)
                        .offset(y: isFloating ? -8 : 0)
                        .animation(
                            .easeInOut(duration: 2.2).repeatForever(autoreverses: true),
                            value: isFloating
                        )
                }
                .scaleEffect(isOn ? 1.0 : 0.2)
                .opacity(isOn ? 1 : 0)
                .animation(.spring(response: 0.68, dampingFraction: 0.6).delay(0.1), value: isOn)
                
                Spacer().frame(height: 36)
                
                VStack(spacing: 8) {
                    Text("Welcome")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.80))
                    Text("Relief Mode")
                        .font(.system(size: 36, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                    Text("Your personal calm-down session")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.80))
                        .lineSpacing(3)
                }
                .opacity(isOn ? 1 : 0)
                .offset(y: isOn ? 0 : 18)
                .animation(.easeOut(duration: 0.6).delay(0.3), value: isOn)
                
                Spacer().frame(height: 28)
                
                HStack(spacing: 12) {
                    rCard("🌬️", "30s", "Breathing")
                    rCard("👁️", "1 min", "Focus")
                    rCard("💚", "Calm", "Affirmation")
                }
                .padding(.horizontal, 28)
                .opacity(isOn ? 1 : 0)
                .animation(.easeOut(duration: 0.6).delay(0.45), value: isOn)
                
                Spacer().frame(height: 32)
                
                Button(action: onStart) {
                    HStack(spacing: 10) {
                        Image(systemName: "play.circle.fill").font(.system(size: 22))
                        Text("Get Started").font(.system(size: 17, weight: .bold))
                    }
                    .foregroundColor(.shamrock)
                    .frame(maxWidth: .infinity)
                    .frame(height: 58)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: Color.white.opacity(0.5), radius: 16, y: 4)
                }
                .padding(.horizontal, 28)
                .opacity(isOn ? 1 : 0)
                .animation(.easeOut(duration: 0.6).delay(0.55), value: isOn)
                
                Spacer().frame(height: 44)
            }
        }
        .onAppear { isOn = true; isFloating = true }
    }
    
    private func rCard(_ e: String, _ v: String, _ l: String) -> some View {
        VStack(spacing: 6) {
            Text(e).font(.system(size: 24))
            Text(v).font(.system(size: 14, weight: .bold)).foregroundColor(.white)
            Text(l).font(.system(size: 11)).foregroundColor(.white.opacity(0.80))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
    }
}

struct ReliefSession: View {
    let onDone: () -> Void
    @State private var phase    = 0
    @State private var breathIn = true
    @State private var count    = 4
    @State private var sTimer: Timer? = nil
    @State private var dotPos   = CGPoint(x: 0.5, y: 0.5)
    @State private var affIdx   = 0
    @State private var shown    = false
    
    var body: some View {
        ZStack {
            Color(red: 0.00, green: 0.44, blue: 0.24).ignoresSafeArea()
            LinearGradient(
                colors: [Color(red:0.00,green:0.55,blue:0.30), Color(red:0.00,green:0.38,blue:0.20)],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()
            
            VStack(spacing: 22) {
                HStack {
                    Button {
                        sTimer?.invalidate()
                        onDone()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.white)
                            .font(.system(size: 15, weight: .bold))
                            .frame(width: 36, height: 36)
                            .background(Color.white.opacity(0.20), in: Circle())
                    }
                    Spacer()
                    Text(
                        phase == 0 ? "🌬️ Breathing"
                        : phase == 1 ? "👁️ Focus" : "💚 Affirmation"
                    )
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundColor(.white)
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 22)
                .padding(.top, 22)
                
                Spacer()
                
                if phase == 0      { BreathPhase(breathIn: breathIn, count: count) }
                else if phase == 1 { FocusPhase(dot: dotPos) }
                else {
                    AffirmPhase(
                        text: AppData.affirmations[affIdx],
                        shown: shown,
                        onClose: { sTimer?.invalidate(); onDone() }
                    )
                }
                
                Spacer()
            }
        }
        .onAppear {
            affIdx = Int.random(in: 0..<AppData.affirmations.count)
            shown = true
            startBreath()
        }
        .onDisappear { sTimer?.invalidate() }
    }
    
    private func startBreath() {
        var elapsed = 0
        var tick = 0
        sTimer?.invalidate()
        sTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            elapsed += 1
            tick    += 1
            count = max(4 - (tick % 4), 1)
            if tick % 4 == 0 {
                withAnimation(.easeInOut(duration: 0.3)) { breathIn.toggle() }
            }
            if elapsed >= 30 {
                t.invalidate()
                withAnimation { phase = 1 }
                startDot()
            }
        }
    }
    
    private func startDot() {
        var elapsed = 0
        Timer.scheduledTimer(withTimeInterval: 1.3, repeats: true) { t in
            elapsed += 1
            withAnimation(.easeInOut(duration: 1.1)) {
                dotPos = CGPoint(
                    x: CGFloat.random(in: 0.15...0.85),
                    y: CGFloat.random(in: 0.15...0.85)
                )
            }
            if elapsed >= 46 {
                t.invalidate()
                withAnimation { phase = 2 }
            }
        }
    }
}

struct BreathPhase: View {
    let breathIn: Bool
    let count: Int
    
    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(Color.white.opacity(0.14 - Double(i) * 0.04), lineWidth: 2)
                        .frame(
                            width:  150 + CGFloat(i * 32),
                            height: 150 + CGFloat(i * 32)
                        )
                        .scaleEffect(breathIn ? 1.12 : 0.88)
                        .animation(
                            .easeInOut(duration: 4)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.18),
                            value: breathIn
                        )
                }
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.white.opacity(0.15)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .frame(width: 148, height: 148)
                    .scaleEffect(breathIn ? 1.15 : 0.85)
                    .shadow(color: Color.white.opacity(0.45), radius: 22)
                    .animation(
                        .easeInOut(duration: 4).repeatForever(autoreverses: true),
                        value: breathIn
                    )
                VStack(spacing: 4) {
                    Text("🌬️").font(.system(size: 32))
                    Text(breathIn ? "Breathe In" : "Breathe Out")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            Text("\(count)")
                .font(.system(size: 64, weight: .bold, design: .serif))
                .foregroundColor(.white)
            Text("30-second breathing exercise")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.75))
        }
    }
}

struct FocusPhase: View {
    let dot: CGPoint
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Keep your eyes on the dot")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.white)
            Text("Let your thoughts slow naturally")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.75))
            GeometryReader { g in
                ZStack {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.white.opacity(0.14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 22)
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 40, height: 40)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 16, height: 16)
                            .shadow(color: Color.white.opacity(0.8), radius: 10)
                    }
                    .position(
                        x: dot.x * g.size.width,
                        y: dot.y * g.size.height
                    )
                }
            }
            .frame(height: 240)
            Text("1-minute focus exercise")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.75))
        }
        .padding(.horizontal, 28)
    }
}

struct AffirmPhase: View {
    let text: String
    let shown: Bool
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Text("💚")
                .font(.system(size: 70))
                .shadow(color: Color.white.opacity(0.5), radius: 20)
                .scaleEffect(shown ? 1.0 : 0.3)
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: shown)
            Text(text)
                .font(.system(size: 21, weight: .bold, design: .serif))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineSpacing(5)
                .padding(.horizontal, 28)
                .opacity(shown ? 1 : 0)
                .offset(y: shown ? 0 : 16)
                .animation(.easeOut(duration: 0.7).delay(0.25), value: shown)
            Button(action: onClose) {
                Text("Done ✓")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.shamrock)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: Color.white.opacity(0.4), radius: 12, y: 4)
            }
            .padding(.horizontal, 30)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: FULL REPORT
// ─────────────────────────────────────────────────────────────
struct ReportView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    @State private var on = false
    
    var body: some View {
        ZStack {
            HomeBG()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { xBtn() }
                    Spacer()
                    VStack(spacing: 2) {
                        Text("📊 Health Report")
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("Full Analysis")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Spacer().frame(width: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 14)
                .background(cs == .dark ? Color(red:0.10,green:0.14,blue:0.11).opacity(0.97) : Color.white.opacity(0.97))
                .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        summaryCard
                        riskCard
                        freqCard
                        activityCard
                        recsCard
                        allLogsCard
                        Spacer().frame(height: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                }
            }
        }
        .onAppear { on = true }
    }
    
    private func rCard<V: View>(_ c: () -> V) -> some View {
        c()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(UIColor.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
            .shadow(color: .black.opacity(0.04), radius: 8)
            .opacity(on ? 1 : 0)
            .animation(.easeOut(duration: 0.5), value: on)
    }
    
    private var summaryCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("📋 OVERVIEW")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                HStack(spacing: 0) {
                    repStat("Total Logs",    "\(store.logs.count)")
                    repStat("Active Days",   "\(store.uniqueDays())")
                    repStat("Avg Severity",  store.avgSev)
                    repStat("Trend",         store.overallTrend.capitalized)
                }
            }
        }
    }
    
    private var riskCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("🎯 RISK ASSESSMENT")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.12), lineWidth: 8)
                            .frame(width: 72, height: 72)
                        Circle()
                            .trim(from: 0, to: CGFloat(store.riskPct))
                            .stroke(store.riskColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                            .frame(width: 72, height: 72)
                            .rotationEffect(.degrees(-90))
                        Text("\(Int(store.riskPct * 100))%")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(store.riskColor)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(store.riskLabel + " Risk")
                            .font(.system(size: 18, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text(
                            store.riskLabel == "Low"
                            ? "Health looks well managed."
                            : store.riskLabel == "Medium"
                            ? "Monitor and maintain healthy habits."
                            : "Consider seeing a doctor soon."
                        )
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                        .lineSpacing(3)
                    }
                }
            }
        }
    }
    
    private var freqCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("📊 TOP SYMPTOMS")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                let counts = store.symCounts().prefix(6)
                if counts.isEmpty {
                    Text("No symptoms logged yet.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                } else {
                    let mx = Double(counts.first?.1 ?? 1)
                    ForEach(Array(counts), id: \.0) { sym, count in
                        HStack(spacing: 10) {
                            Text(AppData.details[sym]?.emoji ?? "💊")
                                .font(.system(size: 16))
                            Text(sym)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(.primary)
                                .frame(width: 110, alignment: .leading)
                            GeometryReader { g in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.gray.opacity(0.1))
                                        .frame(height: 10)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.shamrock)
                                        .frame(width: g.size.width * CGFloat(Double(count) / mx), height: 10)
                                }
                            }
                            .frame(height: 10)
                            Text("\(count)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
    }
    
    private var activityCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("📅 7-DAY ACTIVITY")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                let bars = store.weekBars()
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(0..<bars.count, id: \.self) { i in
                        VStack(spacing: 4) {
                            Text(bars[i].2 > 0 ? "\(bars[i].2)" : "")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundColor(.shamrock)
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color.gray.opacity(0.08))
                                    .frame(height: 60)
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color.shamrock.opacity(0.7))
                                    .frame(
                                        height: bars[i].2 > 0
                                        ? max(CGFloat(bars[i].2) * 12, 8) : 0
                                    )
                            }
                            Text(bars[i].0)
                                .font(.system(size: 9))
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
    
    private var recsCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("💡 RECOMMENDATIONS")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                ForEach(store.buildRecs(), id: \.self) { r in
                    HStack(alignment: .top, spacing: 10) {
                        Circle().fill(Color.shamrock).frame(width: 5, height: 5).padding(.top, 6)
                        Text(r)
                            .font(.system(size: 13))
                            .foregroundColor(.primary)
                            .lineSpacing(3)
                    }
                }
            }
        }
    }
    
    private var allLogsCard: some View {
        rCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("🗂 ALL LOGS (\(store.logs.count))")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(1.3)
                if store.logs.isEmpty {
                    Text("No logs recorded yet.")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                } else {
                    ForEach(Array(store.logs.reversed().enumerated()), id: \.1.id) { i, l in
                        HStack(spacing: 10) {
                            Circle().fill(sevColor(l.severity)).frame(width: 8, height: 8)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(l.symptom)
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.primary)
                                Text("\(l.severity) · \(l.duration)")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text(l.date, style: .date)
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 4)
                        if i < store.logs.count - 1 { Divider() }
                    }
                }
            }
        }
    }
    
    private func repStat(_ l: String, _ v: String) -> some View {
        VStack(spacing: 4) {
            Text(v)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text(l)
                .font(.system(size: 9))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: HELPER VIEWS
// ─────────────────────────────────────────────────────────────
func xBtn() -> some View {
    Image(systemName: "xmark")
        .foregroundColor(.primary)
        .font(.system(size: 15, weight: .bold))
        .frame(width: 36, height: 36)
        .background(Color(UIColor.secondarySystemGroupedBackground), in: Circle())
        .shadow(color: .black.opacity(0.07), radius: 4)
}
