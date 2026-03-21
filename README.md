# 🩺 EarlyCare

**EarlyCare** is an iOS health companion app built with SwiftUI that helps users track symptoms, understand their health, find nearby hospitals, and prepare for doctor visits — all from a beautifully designed, offline-first interface.

---

## 📱 Screenshots

> _Add your app screenshots here_

---

## ✨ Features

### 🏠 Dashboard
- Personalized greeting with daily health tips and affirmations
- Quick-access cards for logging, relief mode, and reports
- Weekly symptom graph for visual trend tracking
- Risk assessment card based on logged symptoms
- Water intake and sleep tracking

### 📋 Symptom Logger
- Log symptoms across three categories:
  - 🧠 **Mental** — Stress, Anxiety, Low Mood, Overthinking, Insomnia, Mental Fatigue
  - 🤒 **General** — Headache, Fever, Cough, Cold, Stomach Pain, Nausea, Body Pain, Physical Fatigue
  - 🚨 **Serious** — Chest Pain, Shortness of Breath, Severe Dizziness, Sudden Weakness, High Fever
- Select severity (Mild / Moderate / Severe) and duration
- Full symptom history with timeline view

### 🔍 Symptom Detail View
Each logged symptom includes a comprehensive information sheet:
- What it is, common causes, and red flags
- Personalised advice based on severity × duration
- Do's and Don'ts
- What to eat and what to avoid
- Home remedies
- When to seek professional help

### 😌 Relief Mode
- Guided breathing exercises and relaxation techniques
- Designed specifically for mental health symptom management

### 🩻 Doctor Prep Sheet
- Auto-generates a summary of recent symptoms, severity, and duration
- Helps users communicate their health history clearly during medical visits

### 📊 Full Health Report
- Consolidated view of all logged symptoms and health data
- Exportable summary for personal records or sharing with a doctor

### 🗺️ Nearby Hospital Finder
- Detects user location via CoreLocation
- Displays nearby hospitals and clinics on an interactive MapKit map
- Handles location permission gracefully

### 👤 Profile & Health Metrics
- Store personal health information: name, age, gender, blood group, height, weight
- Record medical conditions, allergies, and emergency contact
- View body metrics, health goals progress, and health summary

### 🎯 Health Goals
- Create and track personal health goals
- Mark goals as complete directly from the dashboard

### ⚙️ Settings
- Dark / Light mode toggle
- Notification/alert preferences
- Data management (clear all data)
- App info and about section

---

## 🛠️ Tech Stack

| Technology | Usage |
|---|---|
| **SwiftUI** | Entire UI layer |
| **MapKit** | Nearby hospital map view |
| **CoreLocation** | User location detection |
| **UserDefaults / AppStorage** | Local data persistence |
| **Swift Playgrounds (.swiftpm)** | Project format |

---

## 📦 Project Structure

```
EarlyCare.swiftpm/
├── MyApp.swift            # App entry point (@main)
├── Models.swift           # Data models, app data, symptom info database, theme colors
├── Views.swift            # Root view, splash screen, onboarding, setup screens
├── HomeScreen.swift       # Dashboard, log sheet, relief sheet, report, map, alerts
├── ProfileSettings.swift  # Profile screen, edit profile, settings screen
└── Package.swift          # Swift package manifest
```

---

## 🚀 Getting Started

### Requirements
- **Xcode 15+** or **Swift Playgrounds 4.4+**
- **iOS 18.1** or later
- iPhone or iPad (supports both)

### Run the App

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/EarlyCare.git
   ```
2. Open `My App copy 8.swiftpm` in **Xcode** or **Swift Playgrounds**.
3. Select your target device or simulator (iOS 18.1+).
4. Build and run.

> **Note:** Location features require a physical device or a simulator with a simulated location for full functionality.

---

## 🎨 Design System

EarlyCare uses a custom **Shamrock Green** theme:

| Token | Hex |
|---|---|
| Primary | `#009E60` |
| Primary Light | `#00B870` |
| Primary Dark | `#007A4A` |
| Accent Yellow | `#F2C720` |
| Accent Red | `#E63838` |

The app fully supports **Dark Mode** with adaptive color tokens throughout.

---

## 🔒 Privacy

EarlyCare is built with a **privacy-first** approach:
- All health data is stored **locally on-device** using UserDefaults.
- No data is sent to any server or third party.
- Location access is requested only when using the Nearby Hospital feature and is never stored.

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add your feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Yuvraj**  
B.Tech Computer Science — SRM University, Chennai  


---

> _EarlyCare — Because early awareness leads to better health outcomes._
