import SwiftUI

// ─────────────────────────────────────────────────────────────
// MARK: PROFILE SCREEN
// ─────────────────────────────────────────────────────────────
struct ProfileScreen: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) var cs
    @State private var on       = false
    @State private var pulse    = false
    @State private var showEdit = false
    
    var body: some View {
        ZStack {
            HomeBG()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    profileHero
                    statsRow
                    bodyMetrics
                    medicalInfo
                    goalsProgress
                    healthSummary
                    Spacer().frame(height: 90)
                }
            }
        }
        .onAppear { on = true; pulse = true }
        .sheet(isPresented: $showEdit) { EditProfileSheet() }
    }
    
    // MARK: Hero
    private var profileHero: some View {
        VStack(spacing: 14) {
            ZStack {
                ForEach(0..<2, id: \.self) { i in
                    Circle()
                        .stroke(Color.shamrock.opacity(0.15 - Double(i) * 0.06), lineWidth: 2)
                        .frame(width: 110 + CGFloat(i * 22), height: 110 + CGFloat(i * 22))
                        .scaleEffect(pulse ? 1.05 : 0.97)
                        .animation(
                            .easeInOut(duration: 2.2 + Double(i) * 0.4)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.25),
                            value: pulse
                        )
                }
                Circle()
                    .fill(LinearGradient(
                        colors: [.shamrock, Color(red: 0.00, green: 0.46, blue: 0.26)],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 100, height: 100)
                    .shadow(color: .shamrock.opacity(0.35), radius: 18)
                Text(String(store.profile?.name.prefix(1) ?? "H").uppercased())
                    .font(.system(size: 40, weight: .bold, design: .serif))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 5) {
                Text(store.profile?.name ?? "Health Hero")
                    .font(.system(size: 22, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                
                // ✅ FIX: extracted to helper to avoid complex @ViewBuilder let binding
                HStack(spacing: 12) {
                    if let p = store.profile {
                        if !p.age.isEmpty        { pill("\(p.age) yrs",  "person") }
                        if !p.gender.isEmpty     { pill(p.gender,        "figure.stand") }
                        if !p.bloodGroup.isEmpty { pill(p.bloodGroup,    "drop.fill") }
                    }
                }
                
                HStack(spacing: 6) {
                    Circle().fill(store.riskColor).frame(width: 8, height: 8)
                    Text("\(store.riskLabel) Risk")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(store.riskColor)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(store.riskColor.opacity(0.1), in: Capsule())
                .overlay(Capsule().stroke(store.riskColor.opacity(0.3), lineWidth: 1))
            }
            
            Button { showEdit = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "pencil").font(.system(size: 13, weight: .bold))
                    Text("Edit Profile")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [.shamrock, Color(red: 0.00, green: 0.46, blue: 0.26)],
                        startPoint: .leading, endPoint: .trailing
                    ),
                    in: Capsule()
                )
                .shadow(color: .shamrock.opacity(0.35), radius: 10, y: 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 56)
        .padding(.bottom, 8)
        .opacity(on ? 1 : 0)
        .offset(y: on ? 0 : -16)
        .animation(.easeOut(duration: 0.5), value: on)
    }
    
    private func pill(_ t: String, _ icon: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 10))
            Text(t).font(.system(size: 11, weight: .medium))
        }
        .foregroundColor(.secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: Capsule())
        .overlay(Capsule().stroke(Color.shamrock.opacity(0.2), lineWidth: 1))
    }
    
    // MARK: Stats Row
    private var statsRow: some View {
        HStack(spacing: 8) {
            pStat("📋", "Total\nLogs",   "\(store.logs.count)")
            pStat("📅", "Active\nDays",  "\(store.uniqueDays())")
            pStat("🎯", "Goals\nDone",   "\(store.goals.filter { $0.isCompleted }.count)")
        }
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.08), value: on)
    }
    
    private func pStat(_ e: String, _ l: String, _ v: String) -> some View {
        VStack(spacing: 6) {
            Text(e).font(.system(size: 20))
            Text(v)
                .font(.system(size: 20, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text(l)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(cs == .dark ? Color.shamrock.opacity(0.18) : Color.clear, lineWidth: 1))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.04), radius: 6)
    }
    
    // MARK: Body Metrics
    private var bodyMetrics: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardTitle("📏 BODY METRICS")
            if let p = store.profile {
                HStack(spacing: 12) {
                    metricTile("📏", "Height", p.height.isEmpty ? "—" : "\(p.height) cm")
                    metricTile("⚖️", "Weight", p.weight.isEmpty ? "—" : "\(p.weight) kg")
                    metricTile("🩸", "Blood\nGroup", p.bloodGroup.isEmpty ? "—" : p.bloodGroup)
                }
                if store.bmi != "—" {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.12), lineWidth: 5)
                                .frame(width: 58, height: 58)
                            Circle()
                                .trim(from: 0, to: min(CGFloat((Double(store.bmi) ?? 0) / 40.0), 1))
                                .stroke(bmiColor(store.bmiCategory),
                                        style: StrokeStyle(lineWidth: 5, lineCap: .round))
                                .frame(width: 58, height: 58)
                                .rotationEffect(.degrees(-90))
                            Text(store.bmi)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(bmiColor(store.bmiCategory))
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text("BMI · \(store.bmiCategory)")
                                .font(.system(size: 14, weight: .bold, design: .serif))
                                .foregroundColor(.primary)
                            Text(bmiAdvice(store.bmiCategory))
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                        }
                    }
                    .padding(14)
                    .background(bmiColor(store.bmiCategory).opacity(0.05),
                                in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(bmiColor(store.bmiCategory).opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.06), radius: 8)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.12), value: on)
    }
    
    private func metricTile(_ e: String, _ l: String, _ v: String) -> some View {
        VStack(spacing: 6) {
            Text(e).font(.system(size: 22))
            Text(v)
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
            Text(l)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.shamrock.opacity(cs == .dark ? 0.18 : 0.06), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.shamrock.opacity(0.15), lineWidth: 1)
        )
    }
    
    private func bmiColor(_ c: String) -> Color {
        switch c {
        case "Normal":     return .shamrock
        case "Overweight": return .accentYellow
        case "Obese":      return .accentRed
        default:           return Color(red: 0.35, green: 0.60, blue: 0.90)
        }
    }
    
    private func bmiAdvice(_ c: String) -> String {
        switch c {
        case "Underweight": return "Consider protein-rich and healthy fat foods."
        case "Normal":      return "BMI is in a healthy range. Keep it up!"
        case "Overweight":  return "Balanced diet and 150 mins exercise/week helps."
        default:            return "Consult a doctor for a personalised plan."
        }
    }
    
    // MARK: Medical Info
    private var medicalInfo: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardTitle("🏥 MEDICAL INFORMATION")
            if let p = store.profile {
                infoRow("Conditions",
                        p.conditions.isEmpty ? "None recorded" : p.conditions,
                        "cross.case")
                infoRow("Allergies",
                        p.allergies.isEmpty ? "None recorded" : p.allergies,
                        "exclamationmark.triangle")
                infoRow("Emergency Contact",
                        p.emergencyContact.isEmpty ? "Not set" : p.emergencyContact,
                        "phone")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.06), radius: 8)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.16), value: on)
    }
    
    private func infoRow(_ l: String, _ v: String, _ icon: String) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.shamrock.opacity(0.1)).frame(width: 36, height: 36)
                Image(systemName: icon).foregroundColor(.shamrock).font(.system(size: 14))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(l)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.secondary)
                    .tracking(0.8)
                Text(v)
                    .font(.system(size: 13))
                    .foregroundColor(.primary)
                    .lineSpacing(3)
            }
            Spacer()
        }
    }
    
    // MARK: Goals Progress
    private var goalsProgress: some View {
        // ✅ FIX: split let bindings on separate lines — avoids semicolon-chain in @ViewBuilder
        let total = store.goals.count
        let done  = store.goals.filter { $0.isCompleted }.count
        
        return VStack(alignment: .leading, spacing: 14) {
            cardTitle("🎯 GOALS PROGRESS")
            if total == 0 {
                Text("No goals yet. Add goals from the Dashboard.")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(done)/\(total) goals completed")
                            .font(.system(size: 14, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text(total > 0 ? "\(Int(Double(done) / Double(total) * 100))% done" : "")
                            .font(.system(size: 11))
                            .foregroundColor(.shamrock)
                    }
                    Spacer()
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.14), lineWidth: 6)
                            .frame(width: 52, height: 52)
                        Circle()
                            .trim(from: 0,
                                  to: total > 0 ? CGFloat(Double(done) / Double(total)) : 0)
                            .stroke(Color.shamrock,
                                    style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 52, height: 52)
                            .rotationEffect(.degrees(-90))
                        Text(total > 0 ? "\(Int(Double(done) / Double(total) * 100))%" : "0%")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.shamrock)
                    }
                }
                
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(LinearGradient(
                                colors: [.shamrock, Color(red: 0.00, green: 0.48, blue: 0.26)],
                                startPoint: .leading, endPoint: .trailing
                            ))
                            .frame(
                                width: total > 0
                                ? g.size.width * CGFloat(Double(done) / Double(total))
                                : 0,
                                height: 8
                            )
                    }
                }
                .frame(height: 8)
                
                ForEach(Array(store.goals.prefix(4).enumerated()), id: \.1.id) { _, g in
                    HStack(spacing: 10) {
                        Image(systemName: g.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(g.isCompleted ? .shamrock : .gray.opacity(0.35))
                            .font(.system(size: 18))
                        Text(g.title)
                            .font(.system(size: 13))
                            .foregroundColor(.primary)
                            .strikethrough(g.isCompleted, color: .shamrock.opacity(0.5))
                        Spacer()
                    }
                }
                if store.goals.count > 4 {
                    Text("+ \(store.goals.count - 4) more goals")
                        .font(.system(size: 11))
                        .foregroundColor(.shamrock)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.06), radius: 8)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.20), value: on)
    }
    
    // MARK: Health Summary
    private var healthSummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            cardTitle("📊 QUICK HEALTH SUMMARY")
            HStack(spacing: 8) {
                sumTile("Most Logged",  store.topSymptom)
                sumTile("Avg Severity", store.avgSev)
                sumTile("7-Day Trend",  store.overallTrend.capitalized)
            }
            HStack(spacing: 8) {
                sumTile("💧 Water", "\(store.waterCount)/8 glasses")
                sumTile("🌙 Sleep", store.sleepHours > 0
                        ? String(format: "%.1f hrs", store.sleepHours)
                        : "Not logged")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.06), radius: 8)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.24), value: on)
    }
    
    private func sumTile(_ l: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(l).font(.system(size: 10)).foregroundColor(.secondary)
            Text(v)
                .font(.system(size: 13, weight: .bold, design: .serif))
                .foregroundColor(.primary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color.shamrock.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.shamrock.opacity(0.15), lineWidth: 1)
        )
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: EDIT PROFILE SHEET
// ─────────────────────────────────────────────────────────────
struct EditProfileSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    
    @State private var name:      String = ""
    @State private var age:       String = ""
    @State private var gender:    String = ""
    @State private var cond:      String = ""
    @State private var blood:     String = ""
    @State private var height:    String = ""
    @State private var weight:    String = ""
    @State private var emergency: String = ""
    @State private var allergy:   String = ""
    
    private var isReady: Bool { !name.isEmpty && !age.isEmpty }
    
    var body: some View {
        ZStack {
            HomeBG()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // Header
                    HStack {
                        Button { dismiss() } label: { xBtn() }
                        Spacer()
                        Text("Edit Profile")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Spacer()
                        Spacer().frame(width: 36)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 8)
                    
                    // Fields
                    VStack(spacing: 12) {
                        EField(label: "YOUR NAME *",        ph: "e.g. Priya Sharma",          val: $name)
                        EField(label: "AGE *",              ph: "e.g. 24",                    val: $age, num: true)
                        HStack(spacing: 12) {
                            EField(label: "GENDER",         ph: "Female",                     val: $gender).frame(maxWidth: .infinity)
                            EField(label: "BLOOD GROUP",    ph: "O+",                         val: $blood).frame(maxWidth: .infinity)
                        }
                        HStack(spacing: 12) {
                            EField(label: "HEIGHT cm",      ph: "163",                        val: $height, num: true).frame(maxWidth: .infinity)
                            EField(label: "WEIGHT kg",      ph: "58",                         val: $weight, num: true).frame(maxWidth: .infinity)
                        }
                        EField(label: "MEDICAL CONDITIONS", ph: "e.g. Diabetes, Asthma",     val: $cond)
                        EField(label: "KNOWN ALLERGIES",    ph: "e.g. Penicillin, Dust",      val: $allergy)
                        EField(label: "EMERGENCY CONTACT",  ph: "e.g. Mom: +91 98765 43210",  val: $emergency)
                    }
                    .padding(.horizontal, 20)
                    
                    // Save Button
                    Button {
                        guard isReady else { return }
                        store.saveProfile(UserProfile(
                            name: name, age: age, gender: gender,
                            conditions: cond, bloodGroup: blood,
                            height: height, weight: weight,
                            emergencyContact: emergency, allergies: allergy
                        ))
                        dismiss()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(isReady
                                      ? LinearGradient(
                                        colors: [.shamrock, Color(red: 0.00, green: 0.46, blue: 0.26)],
                                        startPoint: .leading, endPoint: .trailing)
                                      : LinearGradient(
                                        colors: [Color.gray.opacity(0.18), Color.gray.opacity(0.18)],
                                        startPoint: .leading, endPoint: .trailing)
                                )
                                .frame(height: 56)
                                .shadow(color: isReady ? .shamrock.opacity(0.4) : .clear,
                                        radius: 12, y: 4)
                            Text("Save Changes")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(isReady ? .white : .gray.opacity(0.5))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            if let p = store.profile {
                name      = p.name
                age       = p.age
                gender    = p.gender
                cond      = p.conditions
                blood     = p.bloodGroup
                height    = p.height
                weight    = p.weight
                emergency = p.emergencyContact
                allergy   = p.allergies
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: SETTINGS SCREEN
// ─────────────────────────────────────────────────────────────
struct SettingsScreen: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) var cs
    @State private var on             = false
    @State private var showAbout      = false
    @State private var showResetAlert = false
    
    var body: some View {
        ZStack {
            HomeBG()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    settingsHeader
                    profileQuickView
                    appearanceCard
                    alertsCard
                    dataCard
                    appInfoCard
                    dangerCard
                    Spacer().frame(height: 90)
                }
            }
        }
        .onAppear { on = true }
        .sheet(isPresented: $showAbout) { AboutSheet() }
        .alert("Reset All Data?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset",  role: .destructive) { store.reset() }
        } message: {
            Text("This will permanently delete all your logs, profile, and goals. This cannot be undone.")
        }
    }
    
    // MARK: Header
    private var settingsHeader: some View {
        VStack(spacing: 6) {
            Text("Settings")
                .font(.system(size: 28, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text("Manage your Early Care experience")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 56)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5), value: on)
    }
    
    // MARK: Profile Quick View
    // ✅ FIX: moved let parts to a helper method — avoids complex let in @ViewBuilder
    private var profileQuickView: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(LinearGradient(
                    colors: [.shamrock, Color(red: 0.00, green: 0.46, blue: 0.26)],
                    startPoint: .top, endPoint: .bottom
                ))
                .frame(width: 52, height: 52)
                .overlay(
                    Text(String(store.profile?.name.prefix(1) ?? "H"))
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                )
            VStack(alignment: .leading, spacing: 3) {
                Text(store.profile?.name ?? "Health Hero")
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundColor(.primary)
                Text(profileSubtitle())
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.shamrock.opacity(0.5))
                .font(.system(size: 13))
        }
        .padding(16)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .onTapGesture { store.activeTab = 1 }
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.06), value: on)
    }
    
    /// ✅ Extracted helper — safe outside @ViewBuilder
    private func profileSubtitle() -> String {
        let parts: [String?] = [
            store.profile?.age.isEmpty == false       ? (store.profile!.age + " yrs") : nil,
            store.profile?.gender.isEmpty == false    ? store.profile!.gender          : nil,
            store.profile?.bloodGroup.isEmpty == false ? store.profile!.bloodGroup     : nil
        ]
        return parts.compactMap { $0 }.joined(separator: " · ")
    }
    
    // MARK: Appearance Card
    private var appearanceCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sSection("🎨 APPEARANCE")
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color(red: 0.20, green: 0.20, blue: 0.30).opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: store.darkMode ? "moon.fill" : "sun.max.fill")
                        .foregroundColor(store.darkMode
                                         ? Color(red: 0.5, green: 0.4, blue: 0.9)
                                         : .accentYellow)
                        .font(.system(size: 16))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Dark Mode")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    Text(store.darkMode ? "Dark theme enabled" : "Light theme active")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { store.darkMode },
                    set: { store.setDarkMode($0) }
                ))
                .labelsHidden()
                .tint(.shamrock)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.09), value: on)
    }
    
    // MARK: Alerts Card
    private var alertsCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sSection("🔔 ALERTS & NOTIFICATIONS")
            settingRow(icon: "bell.badge.fill", color: .shamrock,
                       title: "Smart Alerts", sub: "Auto alerts for serious/severe symptoms") {
                Toggle("", isOn: .constant(true))
                    .labelsHidden()
                    .tint(.shamrock)
                    .disabled(true)
            }
            Divider().padding(.leading, 52)
            settingRowTap(icon: "bell.fill", color: .accentYellow,
                          title: "Test Alert", sub: "Tap to trigger a test notification") {
                store.alertBanner = "🔔 Test alert — Early Care is monitoring your health!"
            }
        }
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.10), value: on)
    }
    
    // MARK: Data Card
    private var dataCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sSection("💾 DATA MANAGEMENT")
            settingRowTap(icon: "trash.fill", color: .accentRed,
                          title: "Clear All Logs", sub: "Remove all symptom logs only") {
                store.logs = []
                if let d = try? JSONEncoder().encode([SymptomLog]()) {
                    UserDefaults.standard.set(d, forKey: "ec_logs")
                }
                store.alertBanner = "✅ All logs cleared."
            }
            Divider().padding(.leading, 52)
            settingRow(icon: "lock.fill", color: Color(red: 0.35, green: 0.60, blue: 0.90),
                       title: "Privacy", sub: "All data stored locally on device only") {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.shamrock)
                    .font(.system(size: 18))
            }
        }
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.14), value: on)
    }
    
    // MARK: App Info Card
    private var appInfoCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sSection("ℹ️ APP INFORMATION")
            settingRow(icon: "app.badge", color: .shamrock,
                       title: "Version", sub: "Early Care v1.0") {
                Text("v1.0").font(.system(size: 12)).foregroundColor(.secondary)
            }
            Divider().padding(.leading, 52)
            settingRow(icon: "stethoscope", color: Color(red: 0.35, green: 0.60, blue: 0.90),
                       title: "Symptom Database", sub: "19 symptoms with personalised advice") {
                Text("19").font(.system(size: 12, weight: .bold)).foregroundColor(.shamrock)
            }
            Divider().padding(.leading, 52)
            settingRowTap(icon: "info.circle.fill", color: Color(red: 0.90, green: 0.55, blue: 0.10),
                          title: "About Early Care", sub: "App purpose, features & privacy") {
                showAbout = true
            }
        }
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.18), value: on)
    }
    
    // MARK: Danger Card
    private var dangerCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            sSection("⚠️ DANGER ZONE")
            settingRowTap(icon: "arrow.counterclockwise", color: .accentRed,
                          title: "Reset All Data", sub: "Delete everything and start from scratch") {
                showResetAlert = true
            }
        }
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.accentRed.opacity(0.15), lineWidth: 1)
        )
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
        .opacity(on ? 1 : 0)
        .animation(.easeOut(duration: 0.5).delay(0.22), value: on)
    }
    
    // MARK: Shared Row Builders
    private func sSection(_ t: String) -> some View {
        Text(t)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(.shamrock.opacity(0.85))
            .tracking(1.2)
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 8)
    }
    
    private func settingRow<V: View>(
        icon: String, color: Color,
        title: String, sub: String,
        @ViewBuilder trailing: () -> V
    ) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.1)).frame(width: 36, height: 36)
                Image(systemName: icon).foregroundColor(color).font(.system(size: 15))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(.primary)
                Text(sub).font(.system(size: 11)).foregroundColor(.secondary)
            }
            Spacer()
            trailing()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
    
    private func settingRowTap(
        icon: String, color: Color,
        title: String, sub: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(color.opacity(0.1)).frame(width: 36, height: 36)
                    Image(systemName: icon).foregroundColor(color).font(.system(size: 15))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 14, weight: .semibold)).foregroundColor(.primary)
                    Text(sub).font(.system(size: 11)).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.gray.opacity(0.35))
                    .font(.system(size: 13))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
    }
}

// ─────────────────────────────────────────────────────────────
// MARK: ABOUT SHEET
// ─────────────────────────────────────────────────────────────
struct AboutSheet: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var cs
    
    var body: some View {
        ZStack {
            HomeBG()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    HStack {
                        Button { dismiss() } label: { xBtn() }
                        Spacer()
                        Text("About Early Care")
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Spacer()
                        Spacer().frame(width: 36)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [.shamrock, Color(red: 0.00, green: 0.46, blue: 0.26)],
                                    startPoint: .top, endPoint: .bottom
                                ))
                                .frame(width: 80, height: 80)
                                .shadow(color: .shamrock.opacity(0.35), radius: 16)
                            Text("🩺").font(.system(size: 38))
                        }
                        Text("Early Care")
                            .font(.system(size: 26, weight: .bold, design: .serif))
                            .foregroundColor(.primary)
                        Text("Track Early · Prevent Early")
                            .font(.system(size: 12, weight: .medium, design: .monospaced))
                            .foregroundColor(.shamrock)
                            .tracking(1.5)
                    }
                    .padding(.top, 8)
                    
                    aboutSection("🎯 Purpose",
                                 "Early Care helps you track symptoms, understand your health patterns, and take informed action — right from your pocket.")
                    aboutSection("✨ Features",
                                 "19-symptom database with personalised advice · Smart Insights correlation engine · Doctor Visit Prep Sheet · Risk scoring · Relief Mode breathing exercises · Nearby hospital finder · Weekly trend analysis · Health goals tracker · Dark Mode")
                    aboutSection("🔒 Privacy",
                                 "All your data lives only on your device. We never collect, upload, or share any personal health information. Your data belongs to you.")
                    aboutSection("👩‍💻 Built With Love",
                                 "Made with SwiftUI for the Apple Swift Student Challenge. Designed to help people — especially in rural areas — understand and manage their health proactively.")
                    
                    Text("v1.0 · Apple Swift Student Challenge")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary.opacity(0.6))
                        .padding(.top, 8)
                        .padding(.bottom, 50)
                }
            }
        }
    }
    
    private func aboutSection(_ t: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t)
                .font(.system(size: 14, weight: .bold, design: .serif))
                .foregroundColor(.primary)
            Text(b)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .lineSpacing(5)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cs == .dark ? Color(red:0.12,green:0.17,blue:0.13) : Color.white, in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: cs == .dark ? .clear : .black.opacity(0.05), radius: 6)
        .padding(.horizontal, 20)
    }
}
