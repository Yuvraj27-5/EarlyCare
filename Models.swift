import SwiftUI
import MapKit
import CoreLocation

// MARK: - Screen
enum AppScreen { case splash, onboard, setup, main }

// MARK: - Models
struct SymptomLog: Identifiable, Codable {
    var id = UUID()
    var category: String
    var symptom: String
    var severity: String
    var duration: String
    var date: Date
}

struct UserProfile: Codable {
    var name: String
    var age: String
    var gender: String
    var conditions: String
    var bloodGroup: String
    var height: String
    var weight: String
    var emergencyContact: String
    var allergies: String
}

struct HealthGoal: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool
}

struct SymptomInfo {
    let name: String
    let emoji: String
    let category: String
    let whatIsIt: String
    let causes: [String]
    let redFlags: [String]
    let prevention: [String]
    let advice: [String: [String: String]]
    let doList: [String]
    let dontList: [String]
    let whatToEat: [String]
    let whatToAvoid: [String]
    let homeRemedies: [String]
    let whenToSeekHelp: String
    let isMental: Bool
}

// MARK: - Shamrock Green Theme
extension Color {
    static let shamrock      = Color(red: 0.00, green: 0.62, blue: 0.376)
    static let shamrockLight = Color(red: 0.00, green: 0.72, blue: 0.44)
    static let shamrockDark  = Color(red: 0.00, green: 0.48, blue: 0.29)
    static let accentGreen   = Color(red: 0.00, green: 0.62, blue: 0.376)
    static let accentYellow  = Color(red: 0.95, green: 0.78, blue: 0.12)
    static let accentRed     = Color(red: 0.90, green: 0.22, blue: 0.22)
    static let splashBg      = Color(red: 0.00, green: 0.18, blue: 0.10)
    static let homeBgTop     = Color(red: 0.00, green: 0.62, blue: 0.376)
    static let homeBgMid     = Color(red: 0.90, green: 0.98, blue: 0.93)
    static let homeCard      = Color.white
    // Adaptive — auto switches light/dark
    static let darkText      = Color.primary
    static let midText       = Color.secondary
    static let cardBg        = Color(UIColor.secondarySystemBackground)
    static let darkCard      = Color(red: 0.12, green: 0.16, blue: 0.13)
    static let darkBg        = Color(red: 0.06, green: 0.09, blue: 0.07)
}

func sevScore(_ s: String) -> Double { s == "Mild" ? 1 : s == "Moderate" ? 2 : 3 }
func sevColor(_ s: String) -> Color  { s == "Mild" ? .accentGreen : s == "Moderate" ? .accentYellow : .accentRed }

// MARK: - App Data
struct AppData {
    static let mentalSymptoms  = ["Stress", "Anxiety", "Low Mood", "Overthinking", "Insomnia", "Mental Fatigue"]
    static let generalSymptoms = ["Headache", "Fever", "Cough", "Cold", "Stomach Pain", "Nausea", "Body Pain", "Physical Fatigue"]
    static let seriousSymptoms = ["Chest Pain", "Shortness of Breath", "Severe Dizziness", "Sudden Weakness", "High Fever"]
    static let durations       = ["Started Today", "2–3 Days", "More than 3 Days"]
    static let severities      = ["Mild", "Moderate", "Severe"]
    
    static let healthTips = [
        "💧 Drink at least 8 glasses of water today.",
        "🚶 A 20-min walk reduces stress by 40%.",
        "😴 7–9 hours of sleep boosts immunity dramatically.",
        "🥗 Colourful vegetables support brain health.",
        "🧘 5 minutes of deep breathing lowers cortisol.",
        "📵 Limit screens 1 hour before bed.",
        "☀️ 15 mins of sunlight boosts vitamin D and serotonin.",
        "🤝 Strong social bonds are as vital as exercise.",
        "🍎 Fibre-rich foods feed your gut and boost mood.",
        "🏋️ 150 mins of exercise weekly cuts disease risk 30%."
    ]
    
    static let affirmations = [
        "You are doing great by taking care of your health 💚",
        "Every breath is a step toward healing.",
        "Small steps lead to big changes. Keep going!",
        "Your wellbeing matters. Be kind to yourself.",
        "You showed up for yourself today. That matters deeply."
    ]
    
    static func info(_ name: String) -> SymptomInfo? { details[name] }
    
    static let details: [String: SymptomInfo] = [
        
        "Stress": SymptomInfo(name: "Stress", emoji: "😤", category: "mental",
                              whatIsIt: "Stress is your body's natural response to demands. Chronic stress harms both physical and mental health, affecting sleep, immunity, and mood.",
                              causes: ["Work overload", "Financial pressure", "Relationship conflicts", "Sleep deprivation", "Major life changes"],
                              redFlags: ["Chest pain with stress", "Cannot function daily", "Thoughts of self-harm", "Severe insomnia"],
                              prevention: ["Daily 10-min relaxation", "Regular exercise", "Consistent sleep times", "Talk to trusted friends", "Limit news and social media"],
                              advice: [
                                "Mild": [
                                    "Started Today": "Take 5 slow deep breaths right now. Drink cold water and step away from screens for 15 minutes. A short walk outside will help immediately.",
                                    "2–3 Days": "Stress persisting 2–3 days needs attention. Schedule proper rest today, reduce your task list, and talk to someone you trust.",
                                    "More than 3 Days": "Ongoing mild stress can accumulate into burnout. Consider journaling, taking a full day off, or speaking with a counsellor."
                                ],
                                "Moderate": [
                                    "Started Today": "Use Relief Mode now for guided breathing. Reduce today's workload and take a full break away from all screens.",
                                    "2–3 Days": "Moderate stress for several days is serious. Talk to a trusted friend, limit caffeine, and prioritise 8 hours of sleep tonight.",
                                    "More than 3 Days": "Persistent moderate stress leads to burnout. Please see a doctor or counsellor today."
                                ],
                                "Severe": [
                                    "Started Today": "Severe stress needs immediate action. Stop all work now. Open Relief Mode. Call someone you trust immediately.",
                                    "2–3 Days": "Severe stress lasting days requires professional support. See a doctor today — do not manage this alone.",
                                    "More than 3 Days": "Chronic severe stress is a medical concern. See a doctor immediately. You deserve professional support."
                                ]
                              ],
                              doList: ["Take regular breaks every 45 mins", "Talk openly to trusted people", "Practice deep breathing 3× daily", "Sleep 7–9 hours nightly", "Exercise for at least 20 mins daily", "Write in a gratitude journal each morning"],
                              dontList: ["Don't bottle emotions inside", "Don't skip meals — it worsens stress", "Don't use alcohol or nicotine to cope", "Don't ignore persistent symptoms", "Don't take on too many commitments", "Don't compare yourself to others"],
                              whatToEat: ["Dark chocolate (70%+) — reduces cortisol", "Blueberries — rich in antioxidants that protect stress-damaged cells", "Oatmeal — stabilises blood sugar and boosts serotonin", "Avocado — healthy fats support brain health", "Green tea — L-theanine promotes calm without drowsiness", "Nuts and seeds — magnesium helps muscle relaxation", "Warm milk — tryptophan supports sleep and mood", "Banana — potassium helps regulate blood pressure during stress"],
                              whatToAvoid: ["Caffeine (coffee, energy drinks) — amplifies anxiety and disrupts sleep", "Alcohol — may feel calming but worsens stress long term", "Refined sugar — causes blood sugar spikes followed by crashes", "Processed and junk foods — deplete nutrients needed for stress response", "Excessive salt — raises blood pressure under stress", "Large heavy meals — slow digestion adds to physical discomfort"],
                              homeRemedies: ["Ashwagandha tea — adaptogen that lowers cortisol naturally", "5-minute cold water face splash — activates the calming dive reflex", "Box breathing: in 4s, hold 4s, out 4s, hold 4s — repeat 4 times", "Progressive muscle relaxation before bed — tense and release each muscle group", "Lavender oil on pillow — clinically shown to reduce anxiety", "Write out your worries for 5 minutes, then fold and put the paper away"],
                              whenToSeekHelp: "See a doctor if stress prevents sleep, work, or normal function for more than 5 days, or if you have chest pain, thoughts of self-harm, or feel completely unable to cope.",
                              isMental: true),
        
        "Anxiety": SymptomInfo(name: "Anxiety", emoji: "😰", category: "mental",
                               whatIsIt: "Anxiety is intense, persistent worry about everyday situations that can interfere with daily life. It triggers physical symptoms including rapid heartbeat, sweating, and trembling.",
                               causes: ["Accumulated stress", "Genetic predisposition", "Brain chemistry imbalance", "Past trauma", "Excess caffeine or alcohol", "Thyroid disorders"],
                               redFlags: ["Panic attacks lasting over 20 minutes", "Cannot leave home", "Suicidal thoughts", "Chest pain with anxiety"],
                               prevention: ["Limit caffeine to 1 cup per day", "Daily mindfulness or meditation", "Regular gentle exercise", "Consistent sleep schedule", "Avoid alcohol"],
                               advice: [
                                "Mild": [
                                    "Started Today": "Box breathing: inhale 4s, hold 4s, exhale 4s. Name 5 things you can see right now. Sip cold water slowly.",
                                    "2–3 Days": "Mild anxiety lasting days: reduce screen time, go for a daily walk, avoid known triggers for 24 hours.",
                                    "More than 3 Days": "Persistent mild anxiety benefits from journaling and talking openly. Consider a short meditation course."
                                ],
                                "Moderate": [
                                    "Started Today": "Open Relief Mode for immediate calming. Call a trusted person. Avoid caffeine and stimulants today completely.",
                                    "2–3 Days": "Moderate anxiety for days: limit news and social media, do gentle yoga, share what you feel with someone safe.",
                                    "More than 3 Days": "Moderate anxiety this long needs a doctor. Consider speaking with a mental health professional this week."
                                ],
                                "Severe": [
                                    "Started Today": "Severe anxiety needs support. Call a trusted person now. Slow breathing: in for 4, out for 8. Use Relief Mode.",
                                    "2–3 Days": "Severe anxiety 2–3 days is a medical concern. Please see a doctor today — treatment works very well.",
                                    "More than 3 Days": "Persistent severe anxiety requires professional care. Contact a mental health service now."
                                ]
                               ],
                               doList: ["Breathe slowly and deeply during episodes", "Stay connected with supportive people", "Exercise gently for 20+ mins daily", "Maintain a predictable routine", "Journal your anxious thoughts to externalise them", "Challenge negative thoughts — ask: is this really likely?"],
                               dontList: ["Don't drink caffeine — worsens anxiety significantly", "Don't avoid all anxiety-provoking situations — avoidance reinforces anxiety", "Don't isolate yourself", "Don't dismiss your feelings as overreacting", "Don't use alcohol to calm down", "Don't scroll social media when anxious"],
                               whatToEat: ["Chamomile tea — clinically proven to reduce anxiety symptoms", "Fatty fish (salmon, mackerel) — omega-3s reduce anxiety by 20%", "Yoghurt — gut-brain connection: probiotics improve mood", "Turmeric in warm milk — curcumin reduces brain inflammation", "Magnesium-rich foods: spinach, almonds, pumpkin seeds", "Eggs — vitamin D and tryptophan support calm", "Dark leafy greens — B vitamins support nervous system"],
                               whatToAvoid: ["Coffee and all caffeine sources", "Energy drinks and cola", "Alcohol", "Refined sugars — cause blood sugar spikes that mimic anxiety", "Processed foods with additives", "Excessive news consumption"],
                               homeRemedies: ["Cold water on wrists and face — reduces heart rate rapidly", "4-7-8 breathing: inhale 4s, hold 7s, exhale 8s", "Hold an ice cube in your palm — grounds your attention in the present", "Lavender essential oil on temples", "Chamomile tea — one cup 30 mins before anxiety tends to peak", "Write your worry, then write the realistic best-case outcome"],
                               whenToSeekHelp: "See a doctor if anxiety causes panic attacks or has lasted more than 1 week without improvement.",
                               isMental: true),
        
        "Low Mood": SymptomInfo(name: "Low Mood", emoji: "😔", category: "mental",
                                whatIsIt: "Low mood is a persistent feeling of sadness or emptiness that affects thinking, feeling, and daily activities. It can range from normal sadness to clinical depression.",
                                causes: ["Difficult life events", "Hormonal changes", "Lack of sunlight (seasonal)", "Poor nutrition", "Social isolation", "Thyroid imbalance"],
                                redFlags: ["Thoughts of self-harm", "Cannot eat for days", "Complete social withdrawal", "Sleeping more than 12 hours daily"],
                                prevention: ["Stay socially connected daily", "Outdoor activity in sunlight", "Balanced nutrition", "Gratitude journaling", "Regular exercise"],
                                advice: [
                                    "Mild": [
                                        "Started Today": "Do one small enjoyable activity right now. Go outside for fresh air. Eat a warm nourishing meal.",
                                        "2–3 Days": "Reach out to a friend or family member today. Limit time alone. Listen to uplifting music or take a walk.",
                                        "More than 3 Days": "Persistent low mood deserves attention. Journal, eat well, and consider talking to a counsellor."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Use Relief Mode breathing. Talk to someone you trust today. Do not spend the day alone.",
                                        "2–3 Days": "Moderate low mood for 2–3 days: see a doctor or counsellor this week.",
                                        "More than 3 Days": "This level of low mood requires professional assessment. Book a doctor appointment today."
                                    ],
                                    "Severe": [
                                        "Started Today": "Please reach out to a trusted person right now. A doctor can help today.",
                                        "2–3 Days": "Severe low mood for days is serious. Speak to a mental health professional or call a helpline today.",
                                        "More than 3 Days": "This is urgent. Please contact your doctor or a mental health crisis line now."
                                    ]
                                ],
                                doList: ["Stay connected with loved ones daily", "Get sunlight for 15+ mins every day", "Eat nourishing regular meals", "Do one small enjoyable activity daily", "Limit alcohol completely", "Set one small achievable goal each morning"],
                                dontList: ["Don't isolate yourself", "Don't skip meals", "Don't dismiss how you feel", "Don't make major life decisions when very low", "Don't use alcohol or sleep as escape", "Don't compare your situation to others online"],
                                whatToEat: ["Oily fish — omega-3 fatty acids linked to reduced depression symptoms", "Walnuts — highest plant source of omega-3s", "Saffron in warm milk — clinical trials show antidepressant effect", "Dark chocolate — stimulates endorphin and serotonin release", "Leafy greens — folate deficiency strongly linked to low mood", "Fermented foods: yoghurt, kefir — gut health affects serotonin production", "Eggs — contain B12 and D which both affect mood regulation"],
                                whatToAvoid: ["Alcohol — a depressant that worsens low mood significantly", "Processed sugars — cause energy and mood crashes", "Ultra-processed foods — linked to 33% higher depression risk", "Caffeine after 12pm — disrupts sleep which worsens mood", "Social media comparison — evidence shows it worsens low mood", "Isolation — avoid spending full days alone"],
                                homeRemedies: ["Morning sunlight — stand outside for 10 mins within 30 mins of waking", "Cold shower — releases noradrenaline which boosts mood immediately", "St John's Wort tea — mild cases only, consult doctor first", "Write 3 things you're grateful for each evening", "Light physical movement — even a 10-min walk increases dopamine", "Listen to uplifting music — shown to elevate mood in 15 minutes"],
                                whenToSeekHelp: "See a doctor if low mood involves self-harm thoughts, lasts 2+ weeks, or stops you functioning normally.",
                                isMental: true),
        
        "Overthinking": SymptomInfo(name: "Overthinking", emoji: "🤯", category: "mental",
                                    whatIsIt: "Overthinking is dwelling repeatedly on the same thoughts, keeping you stuck in worry loops without resolution. It exhausts the brain and prevents clear decision-making.",
                                    causes: ["Underlying anxiety", "Perfectionism", "Past trauma or regret", "Low self-confidence", "High-pressure environments"],
                                    redFlags: ["Cannot perform daily tasks", "Triggers full panic attacks", "Thoughts of self-harm"],
                                    prevention: ["Schedule a 15-min daily worry window", "Practice mindfulness", "Focus only on what you can control", "Journal your thoughts regularly"],
                                    advice: [
                                        "Mild": [
                                            "Started Today": "Write all your thoughts for 5 minutes then close the notebook. Walk without your phone to break the loop.",
                                            "2–3 Days": "Reduce information input — limit news and social media. Do one simple task fully before thinking about others.",
                                            "More than 3 Days": "Try 5-4-3-2-1 grounding: name 5 things you see, 4 you hear, 3 you feel, 2 you smell, 1 you taste."
                                        ],
                                        "Moderate": [
                                            "Started Today": "Use Relief Mode focus exercise now. Say your thoughts aloud to a friend — externalising helps break loops.",
                                            "2–3 Days": "Set a strict 20-min worry window daily. After the window, deliberately redirect to a hands-on activity.",
                                            "More than 3 Days": "This pattern benefits from CBT. Consider booking a therapy session this week."
                                        ],
                                        "Severe": [
                                            "Started Today": "Severe overthinking loops need a circuit breaker. Call someone now. Physical activity interrupts rumination.",
                                            "2–3 Days": "Persistent severe overthinking is exhausting and harmful. Please see a therapist — CBT is highly effective.",
                                            "More than 3 Days": "Chronic severe overthinking requires professional support. Book with a doctor or therapist today."
                                        ]
                                    ],
                                    doList: ["Write thoughts in a journal to externalise them", "Use 5-4-3-2-1 grounding technique", "Take regular physical activity breaks", "Talk to trusted people", "Set a 20-min daily 'worry window' — then stop", "Practice 'good enough' decisions instead of perfect ones"],
                                    dontList: ["Don't make big decisions when in a thought loop", "Don't stay alone with your thoughts", "Don't rely on social media for reassurance", "Don't seek constant external validation", "Don't avoid all decision-making — small decisions build confidence", "Don't drink caffeine when already overthinking"],
                                    whatToEat: ["Magnesium-rich foods: almonds, spinach — calms an overactive nervous system", "Chamomile tea — reduces rumination and promotes calm", "Fatty fish — omega-3s reduce anxiety-driven overthinking", "Oats — stabilise blood sugar which reduces mental agitation", "Brazil nuts — selenium deficiency linked to anxiety and low mood", "Dark chocolate — small amounts reduce stress hormones"],
                                    whatToAvoid: ["Caffeine — dramatically amplifies circular thinking", "Energy drinks", "Alcohol — temporarily numbs but worsens thoughts after", "Social media doom-scrolling", "News binging", "Isolating yourself with your thoughts"],
                                    homeRemedies: ["The 'worry window' technique: allow 15 mins of worry, then firmly stop", "Physical interruption: go for a brisk walk or do jumping jacks", "Write the thought, then write one small action you can take", "Cold water on face — activates parasympathetic nervous system", "Repeat a grounding mantra: 'This thought is not a fact'", "5-4-3-2-1 sensory technique to return to the present moment"],
                                    whenToSeekHelp: "Seek help if overthinking prevents sleep or affects work or relationships for more than 5 days.",
                                    isMental: true),
        
        "Insomnia": SymptomInfo(name: "Insomnia", emoji: "🌙", category: "mental",
                                whatIsIt: "Insomnia is difficulty falling or staying asleep despite adequate opportunity — causing daytime fatigue, irritability, and reduced performance.",
                                causes: ["Stress and racing thoughts", "Irregular sleep schedule", "Screen blue light at night", "Caffeine or alcohol", "Anxiety or depression"],
                                redFlags: ["Zero sleep 3+ consecutive nights", "Hallucinations from sleep deprivation", "Severe disorientation"],
                                prevention: ["Fixed sleep/wake times daily — even weekends", "No screens 1hr before bed", "Cool dark quiet bedroom", "No caffeine after 12pm"],
                                advice: [
                                    "Mild": [
                                        "Started Today": "Tonight: do 4-7-8 breathing before bed. Put your phone in another room. Read a physical book for 20 mins.",
                                        "2–3 Days": "Avoid all naps today to build sleep pressure. Keep bedroom cool and completely dark tonight.",
                                        "More than 3 Days": "Wake at the same time every day regardless of quality. Avoid lying awake in bed for long periods."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Progressive muscle relaxation: tense and release each muscle group from toes to head. No caffeine at all today.",
                                        "2–3 Days": "Keep a notepad by bed to write worries before sleep. Warm bath 90 mins before bedtime lowers core temperature and signals sleep.",
                                        "More than 3 Days": "Persistent moderate insomnia benefits greatly from CBT-I (Cognitive Behavioural Therapy for Insomnia). See your doctor."
                                    ],
                                    "Severe": [
                                        "Started Today": "Severe insomnia is dangerous — see a doctor this week. Do not take unprescribed sleeping pills.",
                                        "2–3 Days": "Several nights of severe insomnia is medically serious. See a doctor today.",
                                        "More than 3 Days": "Chronic severe insomnia requires specialist assessment. See a doctor now — treatment is effective."
                                    ]
                                ],
                                doList: ["Keep a perfectly consistent sleep and wake time", "Create a relaxing 30-min pre-sleep routine", "Keep bedroom only for sleep", "Exercise daily but not after 6pm", "Write a to-do list before bed to empty your mind", "Expose yourself to bright light within 30 mins of waking"],
                                dontList: ["Don't use screens 1 hour before bed", "Don't nap during the day if you have insomnia", "Don't drink caffeine after noon", "Don't drink alcohol — it fragments sleep", "Don't lie awake in bed for more than 20 mins — get up briefly", "Don't check the time repeatedly at night"],
                                whatToEat: ["Tart cherry juice — natural source of melatonin, proven to improve sleep duration", "Kiwi fruit — two kiwis before bed improved sleep onset by 35% in studies", "Warm milk — tryptophan and calcium support melatonin production", "Chamomile tea — apigenin binds to brain receptors to induce sleepiness", "Oatmeal at dinner — complex carbs raise tryptophan availability", "Almonds — magnesium and melatonin content aids sleep quality", "Walnuts — contain their own melatonin"],
                                whatToAvoid: ["Caffeine after 12pm (stays in system 5-6 hours)", "Alcohol — disrupts REM sleep profoundly", "Heavy meals within 3 hours of bed", "Spicy foods at dinner — cause discomfort and temperature rise", "Excessive fluids after 8pm — reduces night waking", "Sugar before bed — causes blood sugar fluctuations"],
                                homeRemedies: ["4-7-8 breathing: inhale 4s, hold 7s, exhale 8s — repeat 4 cycles", "Warm bath 90 mins before bed — body temperature drop signals sleep", "Lavender oil on pillow — evidence-based sleep aid", "Military sleep technique: relax face, drop shoulders, breathe out, clear mind — sleep in 2 mins", "Write tomorrow's to-do list before bed to mentally 'close' the day", "Keep bedroom at 18-20°C — optimal sleep temperature"],
                                whenToSeekHelp: "See a doctor if insomnia affects daily function or has lasted more than 3 weeks.",
                                isMental: true),
        
        "Mental Fatigue": SymptomInfo(name: "Mental Fatigue", emoji: "🧠", category: "mental",
                                      whatIsIt: "Mental fatigue is profound exhaustion from prolonged cognitive effort, reducing ability to think, decide, and feel clearly. It is distinct from physical tiredness.",
                                      causes: ["Extended mental work without breaks", "Chronic stress", "Poor sleep quality", "Information overload", "Emotional labour and caregiving"],
                                      redFlags: ["Cannot function at work for 3+ consecutive days", "Significant memory problems", "Emotional collapse or breakdown"],
                                      prevention: ["Pomodoro technique: 25 mins work, 5 mins rest", "Single-task only — no multitasking", "7–9 hours quality sleep", "Set firm work-end times daily"],
                                      advice: [
                                        "Mild": [
                                            "Started Today": "Take a 20-minute complete screen break. Go outside or do a simple physical task to shift your brain state.",
                                            "2–3 Days": "Reduce today's task list by half. Take full proper breaks. Switch to lower-cognitive tasks for the rest of the day.",
                                            "More than 3 Days": "Schedule a half-day complete rest. Prioritise sleep and nutrition. Tell someone how you're feeling."
                                        ],
                                        "Moderate": [
                                            "Started Today": "Use Relief Mode now. Cut your task list to one single priority. Take a full lunch break away from your desk.",
                                            "2–3 Days": "Moderate fatigue for days: take a full day off this week. Talk to someone you trust about your workload.",
                                            "More than 3 Days": "Persistent moderate mental fatigue may be burnout — speak to a doctor this week."
                                        ],
                                        "Severe": [
                                            "Started Today": "Take a full mental health day today — zero work. Rest, eat well, and sleep.",
                                            "2–3 Days": "Severe fatigue for days is clinical burnout. Please see a doctor this week.",
                                            "More than 3 Days": "Chronic severe mental fatigue requires medical attention. Book with your doctor today."
                                        ]
                                      ],
                                      doList: ["Take regular breaks every 25 minutes (Pomodoro)", "Single-task — complete one thing before starting another", "Prioritise 8+ hours of quality sleep", "Set a clear time when work ends each day", "Spend time in nature — scientifically shown to restore attention", "Socialise lightly — even 15 mins of conversation helps"],
                                      dontList: ["Don't push through severe fatigue — rest is treatment", "Don't multitask — it doubles mental exhaustion", "Don't skip meals — brain needs glucose", "Don't make important decisions when mentally exhausted", "Don't use caffeine to override fatigue — it worsens the crash", "Don't isolate yourself completely"],
                                      whatToEat: ["Blueberries — shown to improve memory and concentration", "Fatty fish — DHA directly supports brain cell function", "Eggs — choline in eggs is essential for neurotransmitter production", "Avocado — healthy fats improve blood flow to the brain", "Dark chocolate — flavonoids improve focus and blood flow", "Green tea — L-theanine provides calm focus without jitteriness", "Pumpkin seeds — zinc, iron, and magnesium support brain function"],
                                      whatToAvoid: ["Caffeine in large amounts — creates a cycle of dependency and crashes", "Alcohol — significantly impairs memory consolidation", "Ultra-processed foods — linked to brain fog", "Refined sugars — cause energy spikes followed by mental crashes", "Skipping meals — the brain consumes 20% of your energy", "Social media scrolling — it consumes attention without restoring it"],
                                      homeRemedies: ["20-min nature walk — evidence shows it restores directed attention capacity", "Napping 10-20 mins before 3pm — improves alertness without disrupting night sleep", "Alternate nostril breathing — 5 mins balances brain hemispheres", "Cold water on face and wrists — stimulates alertness", "Journaling to offload mental load onto paper", "Switching tasks completely — use a different part of the brain"],
                                      whenToSeekHelp: "See a doctor if mental fatigue prevents normal function or has lasted more than 2 weeks.",
                                      isMental: true),
        
        "Headache": SymptomInfo(name: "Headache", emoji: "🤕", category: "general",
                                whatIsIt: "A headache is pain or discomfort in the head, scalp, or neck. Types include tension, migraine, cluster, and sinus headaches — each with different causes.",
                                causes: ["Dehydration — the most common cause", "Tension in neck and shoulder muscles", "Lack of sleep", "Eye strain from screens", "Sinus congestion", "Skipping meals"],
                                redFlags: ["Sudden worst-ever headache (thunderclap)", "After head injury", "Fever with stiff neck", "With vision changes or drooping face"],
                                prevention: ["Drink 8+ glasses water daily", "Regular sleep schedule", "Screen break every 45 mins", "Manage stress daily", "Don't skip meals"],
                                advice: [
                                    "Mild": [
                                        "Started Today": "Drink 2 large glasses of water immediately — dehydration is the most common cause. Rest in a quiet room for 15 mins.",
                                        "2–3 Days": "Ensure proper hydration, reduce screen time, check your sleep posture and pillow height. Use a warm compress on your neck.",
                                        "More than 3 Days": "Track potential triggers (food, stress, screens, weather) and consider seeing a doctor if no pattern emerges."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Lie in a dark quiet room for 30 mins. Apply cold compress to forehead. Take OTC pain relief if appropriate with no contraindications.",
                                        "2–3 Days": "Moderate headache for 2–3 days: stay well hydrated, rest completely, see a doctor if not improving.",
                                        "More than 3 Days": "Persistent moderate headache 3+ days: see a doctor this week to rule out migraine or tension disorders."
                                    ],
                                    "Severe": [
                                        "Started Today": "Severe headache: seek medical attention today. Do not drive. Rest in a dark quiet room until seen.",
                                        "2–3 Days": "Severe headache lasting days requires urgent medical evaluation today — do not delay.",
                                        "More than 3 Days": "Severe headache 3+ days: go to a doctor or emergency now."
                                    ]
                                ],
                                doList: ["Drink at least 2 litres water daily", "Rest in a dark, quiet room", "Apply cold or warm compress to the forehead/neck", "Track headache triggers in a diary", "Take OTC pain relief if needed (not daily)", "Gentle neck and shoulder stretches"],
                                dontList: ["Don't stare at screens during headache", "Don't skip meals — hunger headaches are common", "Don't take painkillers more than 3 days consecutively — medication overuse headache risk", "Don't ignore sudden worst-ever headache — emergency", "Don't consume excess caffeine — rebound headaches occur", "Don't sleep in an uncomfortable position"],
                                whatToEat: ["Ginger tea — proven to reduce migraine pain", "Watermelon — high water content helps rehydrate quickly", "Peppermint tea — menthol relaxes muscles that cause tension headaches", "Spinach and dark leafy greens — magnesium deficiency is linked to migraines", "Almonds — contain magnesium, a natural muscle relaxant", "Warm soup with salt — helps restore electrolytes if headache is dehydration-related"],
                                whatToAvoid: ["Alcohol especially red wine and beer — major migraine triggers", "Processed foods with MSG", "Tyramine-rich foods during migraines: aged cheese, cured meats, pickles", "Caffeine excess — causes rebound headaches", "Artificial sweeteners, especially aspartame", "Skipping meals — blood sugar drop triggers headaches"],
                                homeRemedies: ["Peppermint oil on temples — menthol reduces tension headache pain", "Cold compress on forehead for 15 mins — constricts blood vessels", "Warm compress on neck for tension headaches", "Drink 500ml water — often resolves mild headaches within 30 mins", "Ginger tea with honey", "Press the space between thumb and index finger (LI4 acupressure point) for 2 minutes"],
                                whenToSeekHelp: "Seek immediate care for: sudden worst-ever headache, headache with fever and stiff neck, or after head injury.",
                                isMental: false),
        
        "Fever": SymptomInfo(name: "Fever", emoji: "🌡️", category: "general",
                             whatIsIt: "Fever is a temporary rise in body temperature above 37.5°C — a natural immune response showing the body is fighting infection.",
                             causes: ["Viral infections (cold, flu, COVID)", "Bacterial infections", "Heat exhaustion", "Post-vaccination reaction", "Inflammatory conditions"],
                             redFlags: ["Above 39.5°C", "Persists 3+ days despite medication", "Accompanied by rash", "With stiff neck — possible meningitis", "With confusion or disorientation"],
                             prevention: ["Thorough hand washing", "Stay up-to-date with vaccinations", "Avoid close contact with sick people", "Strong immunity through sleep, diet, and exercise"],
                             advice: [
                                "Mild": [
                                    "Started Today": "Rest completely and drink warm fluids. Monitor temperature every 3–4 hours. Light comfortable breathable clothing.",
                                    "2–3 Days": "Mild fever 2–3 days: ensure full rest, continue hydration. See a doctor if not improving or temperature rising.",
                                    "More than 3 Days": "Mild fever 3+ days: see a doctor today to identify the underlying cause."
                                ],
                                "Moderate": [
                                    "Started Today": "Lukewarm (not cold) sponge bath on forehead and arms. Take OTC fever reducer if appropriate. Complete bed rest.",
                                    "2–3 Days": "Moderate fever 2 days: visit a clinic today for assessment. Blood tests may be needed.",
                                    "More than 3 Days": "Moderate fever 3+ days: go to a doctor today — dengue, typhoid, and malaria must be ruled out."
                                ],
                                "Severe": [
                                    "Started Today": "Temperature above 39°C: go to a clinic or hospital today. Take fever reducer now and stay fully hydrated.",
                                    "2–3 Days": "High fever 2+ days: go to hospital today for blood tests. Do not delay.",
                                    "More than 3 Days": "High fever 3+ days is a medical emergency. Go to emergency care now."
                                ]
                             ],
                             doList: ["Rest completely in bed", "Drink minimum 3 litres of fluids daily — water, ORS, coconut water", "Monitor temperature every 4 hours", "Eat light easily digestible food", "Wear light breathable clothing", "Take fever reducer as directed by doctor"],
                             dontList: ["Don't bundle up in heavy blankets — prevents heat from escaping", "Don't use ice-cold water for sponging — use lukewarm", "Don't take aspirin for fever (especially in children under 16)", "Don't ignore rash with fever — possible dengue or meningitis", "Don't eat heavy oily food — your digestive system is compromised", "Don't delay if temperature exceeds 39.5°C"],
                             whatToEat: ["Coconut water — electrolytes are lost through sweating during fever", "ORS (Oral Rehydration Solution) — critical for preventing dehydration", "Rice water or khichdi — easily digestible, gentle on stomach", "Clear vegetable broth — provides minerals without taxing digestion", "Oranges and citrus fruits — vitamin C supports immune response", "Ginger and tulsi (basil) tea — traditional fever reducers with antimicrobial properties"],
                             whatToAvoid: ["Heavy oily food — your body needs energy for fighting infection, not digestion", "Dairy products during high fever — can cause nausea", "Fried or spicy foods", "Alcohol completely", "Caffeine — worsens dehydration", "Cold drinks and ice — avoid during fever"],
                             homeRemedies: ["Lukewarm sponging on forehead, armpits, and neck — proven to bring fever down", "Tulsi (basil) and ginger decoction — traditional antipyretic", "Wet cloth on forehead — cooling effect for mild fever", "Coriander (dhania) seed tea — diuretic that helps reduce fever", "Room temperature water sips every 15 minutes", "Rest in a well-ventilated cool room"],
                             whenToSeekHelp: "See a doctor immediately if fever is above 39°C, lasts 3+ days, or has rash or stiff neck.",
                             isMental: false),
        
        "Cough": SymptomInfo(name: "Cough", emoji: "😮‍💨", category: "general",
                             whatIsIt: "A cough is the body's reflex to clear the airways. It can be dry or productive (with mucus) and signals various conditions from simple irritation to infection.",
                             causes: ["Common cold or flu", "Throat irritation or post-nasal drip", "Asthma", "Seasonal allergies", "Acid reflux (GERD)", "Smoking"],
                             redFlags: ["Coughing up blood", "Lasting 3+ weeks without improvement", "With high fever over 39°C", "Severe chest pain with coughing"],
                             prevention: ["Stay smoke-free", "Stay well hydrated daily", "Avoid known allergens", "Wash hands frequently", "Steam inhalation during dusty seasons"],
                             advice: [
                                "Mild": [
                                    "Started Today": "Warm water with honey and lemon is excellent. Gargle warm salt water 3× today. Rest your voice and stay hydrated.",
                                    "2–3 Days": "Continue warm fluids, elevate head while sleeping, avoid cold drinks, air conditioning, and dusty environments.",
                                    "More than 3 Days": "Cough 3+ days: see a doctor if no improvement, especially if fever is present."
                                ],
                                "Moderate": [
                                    "Started Today": "Steam inhalation twice today with eucalyptus oil. OTC cough syrup if appropriate. Avoid all cold foods.",
                                    "2–3 Days": "Moderate cough 2–3 days: see a doctor for evaluation — chest infection needs ruling out.",
                                    "More than 3 Days": "Persistent moderate cough 3+ days needs medical assessment. A chest X-ray may be needed."
                                ],
                                "Severe": [
                                    "Started Today": "Severe cough with breathing difficulty: see a doctor today. If breathless, go to emergency.",
                                    "2–3 Days": "Severe cough 2 days: go to a clinic today — pneumonia needs medical treatment.",
                                    "More than 3 Days": "Severe persistent cough 3+ days: go to hospital today for full evaluation."
                                ]
                             ],
                             doList: ["Drink warm fluids constantly throughout the day", "Honey and lemon in warm water — 3× daily", "Steam inhalation with eucalyptus for 10 mins, twice daily", "Elevate head with extra pillow during sleep", "Salt water gargling — reduces throat inflammation", "Avoid cold air and air-conditioned environments"],
                             dontList: ["Don't smoke or be near smokers", "Don't drink cold water or eat ice cream", "Don't ignore blood in cough — emergency", "Don't take antibiotics without a prescription", "Don't lie flat — it worsens cough at night", "Don't expose yourself to dust or polluted air"],
                             whatToEat: ["Honey — proven cough suppressant", "Warm ginger tea with honey — anti-inflammatory, soothes throat", "Chicken soup — reduces airway inflammation and loosens mucus", "Turmeric milk (haldi doodh) — curcumin has antimicrobial properties", "Pineapple — bromelain enzyme helps thin mucus", "Garlic — allicin has proven antiviral properties"],
                             whatToAvoid: ["Cold drinks and ice cream — worsen throat inflammation", "Dairy milk in excess — can thicken mucus in some people", "Fried and oily foods", "Alcohol — dehydrates and weakens immune response", "Caffeine in large amounts", "Cold air from fans or AC directly on face"],
                             homeRemedies: ["Honey + black pepper + ginger mixture — potent natural cough suppressant", "Steam inhalation with eucalyptus or Vicks in boiling water", "Tulsi (basil) and ginger kadha — boil for 10 mins, strain, drink warm", "Licorice root (mulethi) tea — soothes bronchial tubes", "Salt water gargle 4× daily", "Clove tea — natural analgesic for throat pain"],
                             whenToSeekHelp: "See a doctor if cough lasts 3+ weeks, produces blood, or is with chest pain or high fever.",
                             isMental: false),
        
        "Cold": SymptomInfo(name: "Cold", emoji: "🤧", category: "general",
                            whatIsIt: "The common cold is a viral upper respiratory infection — usually caused by rhinovirus. It is self-limiting but uncomfortable, lasting 7-10 days.",
                            causes: ["Rhinovirus (most common)", "Other respiratory viruses", "Weakened immunity", "Cold and dry weather", "Close contact with infected people"],
                            redFlags: ["Lasts 10+ days without improvement", "Fever above 38.5°C", "Ear pain or hearing loss", "Complete loss of smell for weeks"],
                            prevention: ["Frequent thorough hand washing", "Avoid touching your face", "Avoid close contact with sick people", "Boost immunity with sleep, diet, and vitamin C"],
                            advice: [
                                "Mild": [
                                    "Started Today": "Rest at home and drink warm fluids — hot lemon tea, ginger soup. Saline nasal spray relieves congestion safely.",
                                    "2–3 Days": "Continue warm fluids and rest. Add garlic and ginger to your food. Monitor for fever development.",
                                    "More than 3 Days": "Cold 3+ days: see a doctor if symptoms worsen or fever develops above 38.5°C."
                                ],
                                "Moderate": [
                                    "Started Today": "Steam inhalation twice today. OTC decongestant if needed. Monitor temperature every 4 hours.",
                                    "2–3 Days": "Moderate cold 2–3 days: see a doctor if fever develops or symptoms worsen. Check for ear or sinus pain.",
                                    "More than 3 Days": "Persistent moderate cold 3+ days: see a doctor to rule out sinusitis or ear infection."
                                ],
                                "Severe": [
                                    "Started Today": "Severe cold symptoms: see a doctor today. Test for flu and COVID-19 if fever is present.",
                                    "2–3 Days": "Severe cold 2 days: go to a clinic today for assessment.",
                                    "More than 3 Days": "Severe symptoms 3+ days: see a doctor today — secondary bacterial infection is possible."
                                ]
                            ],
                            doList: ["Rest and stay warm", "Drink warm soups, herbal teas, and hot lemon water", "Use saline nasal spray to clear congestion", "Monitor your temperature twice daily", "Gargle salt water for sore throat", "Eat vitamin C rich foods"],
                            dontList: ["Don't take antibiotics without prescription — colds are viral", "Don't go to work — you'll infect others", "Don't drink cold drinks", "Don't ignore fever above 38.5°C", "Don't use nasal decongestant spray for more than 3 days — rebound congestion", "Don't suppress a productive cough completely"],
                            whatToEat: ["Hot chicken soup — reduces nasal congestion and inflammation", "Hot lemon and honey tea — vitamin C plus soothing effect", "Garlic (raw or lightly cooked) — allicin has antiviral activity", "Ginger and tulsi (basil) tea — traditional cold remedy", "Citrus fruits — vitamin C reduces cold duration", "Zinc-rich foods: pumpkin seeds, legumes — shortens cold duration"],
                            whatToAvoid: ["Cold drinks and ice cream", "Dairy products in large amounts — may thicken mucus", "Alcohol completely", "Fried and processed foods", "Eating heavy meals — digestive energy is better spent on immunity", "Sharing food, drink, or utensils"],
                            homeRemedies: ["Ginger, honey, and lemon in hot water — 3× daily", "Steam inhalation with eucalyptus or Vicks twice daily", "Saline nasal rinse (neti pot) — proven to reduce cold duration", "Tulsi kadha: boil tulsi + ginger + black pepper + honey", "Turmeric milk at night — anti-inflammatory and promotes sleep", "Warm salt water gargling — 4× daily for sore throat"],
                            whenToSeekHelp: "See a doctor if symptoms last 10+ days, fever above 38.5°C, or ear pain develops.",
                            isMental: false),
        
        "Stomach Pain": SymptomInfo(name: "Stomach Pain", emoji: "🤢", category: "general",
                                    whatIsIt: "Abdominal pain is discomfort between the chest and groin. It ranges from minor digestive upset to potentially serious conditions requiring emergency care.",
                                    causes: ["Indigestion and gas", "Food poisoning", "Gastritis or peptic ulcer", "Stress and anxiety", "Constipation", "Irritable Bowel Syndrome (IBS)"],
                                    redFlags: ["Sudden severe pain unlike anything before", "Right lower abdomen pain — possible appendicitis", "Blood in stool or vomit", "After abdominal trauma"],
                                    prevention: ["Eat slowly and chew thoroughly", "Avoid trigger foods if sensitive", "Stay hydrated", "Regular mealtimes", "Manage stress which worsens gut function"],
                                    advice: [
                                        "Mild": [
                                            "Started Today": "Rest with a warm compress on your abdomen. Ginger or peppermint tea. Avoid solid food for 1 hour.",
                                            "2–3 Days": "Try BRAT diet: banana, rice, applesauce, toast. Stay hydrated with clear fluids and coconut water.",
                                            "More than 3 Days": "Ongoing mild stomach pain 3+ days: see a doctor to rule out gastritis or IBS."
                                        ],
                                        "Moderate": [
                                            "Started Today": "OTC antacid if indigestion suspected. Stick to bland foods. Avoid dairy, fatty foods, and caffeine today.",
                                            "2–3 Days": "Moderate pain 2 days: see a doctor today.",
                                            "More than 3 Days": "Persistent moderate pain 3+ days: see a doctor today — ulcer needs ruling out."
                                        ],
                                        "Severe": [
                                            "Started Today": "Severe stomach pain: go to emergency now. Do not take strong painkillers before diagnosis.",
                                            "2–3 Days": "Severe pain 2 days: go to hospital now — appendicitis and other serious conditions need ruling out.",
                                            "More than 3 Days": "Severe pain 3+ days is a medical emergency. Go to hospital immediately."
                                        ]
                                    ],
                                    doList: ["Drink warm clear fluids — water, coconut water, ORS", "Use warm compress on abdomen", "Eat small bland meals — banana, rice, toast", "Rest in a comfortable position", "Keep a food diary to identify triggers", "Practice stress management — gut and brain are connected"],
                                    dontList: ["Don't eat spicy, oily, or acidic foods", "Don't take strong painkillers before diagnosis — may mask serious conditions", "Don't ignore right lower abdominal pain with fever — possible appendicitis", "Don't drink carbonated drinks", "Don't eat large meals", "Don't skip water even if nauseous — sip slowly"],
                                    whatToEat: ["BRAT diet: Banana, Rice, Applesauce, Toast — gentle on the stomach", "Coconut water — replenishes electrolytes", "Ginger tea — proven to reduce nausea and stomach cramping", "Plain rice or khichdi — bland and easily digestible", "Papaya — digestive enzymes aid digestion", "Curd (yoghurt) with active cultures — restores gut bacteria", "Peppermint tea — relaxes intestinal muscles and reduces cramping"],
                                    whatToAvoid: ["Spicy foods — irritate gastric lining", "Fried and fatty foods — slow digestion and worsen pain", "Caffeine and alcohol — both irritate the stomach lining", "Dairy during acute pain — can worsen lactose intolerance symptoms", "Carbonated drinks — increase gas and bloating", "Raw vegetables during an episode — difficult to digest"],
                                    homeRemedies: ["Warm castor oil compress on abdomen — reduces cramping", "Ginger + honey tea — anti-inflammatory for gut", "Jeera (cumin) water: boil 1 tsp jeera in 2 cups water, cool and drink", "Fennel seeds chewed after meals — reduces gas and bloating", "Asafoetida (hing) dissolved in warm water — traditional Indian gas remedy", "Applying gentle clockwise circular pressure on abdomen — aids gas movement"],
                                    whenToSeekHelp: "Seek emergency care for: sudden severe pain, right lower pain with fever, or blood in stool.",
                                    isMental: false),
        
        "Nausea": SymptomInfo(name: "Nausea", emoji: "🤮", category: "general",
                              whatIsIt: "Nausea is an uncomfortable sensation in the stomach with urge to vomit. It is a symptom of many conditions, from motion sickness to serious illness.",
                              causes: ["Motion sickness", "Food poisoning", "Pregnancy (first trimester)", "Medications", "Stress or anxiety", "Migraine"],
                              redFlags: ["Blood in vomit", "After head injury — emergency", "Lasts 2+ days with inability to keep fluids down", "Signs of severe dehydration: extreme thirst, no urination, dizziness"],
                              prevention: ["Eat small frequent meals", "Avoid strong smells if sensitive", "Stay hydrated throughout the day", "Limit fatty and spicy foods"],
                              advice: [
                                "Mild": [
                                    "Started Today": "Sip cold water slowly in very small amounts. Plain crackers or dry toast help settle the stomach. Ginger tea or chews are very effective.",
                                    "2–3 Days": "Stick to BRAT diet. Avoid all strong smells. Rest in a cool well-ventilated room.",
                                    "More than 3 Days": "Nausea 3+ days: see a doctor — persistent nausea needs investigation."
                                ],
                                "Moderate": [
                                    "Started Today": "Avoid all solid food until nausea eases. Oral rehydration salts. Press inner wrist firmly at P6 acupressure point.",
                                    "2–3 Days": "Moderate nausea 2 days: see a doctor today, especially if unable to keep fluids down.",
                                    "More than 3 Days": "Persistent moderate nausea 3+ days: see a doctor today — dehydration risk is serious."
                                ],
                                "Severe": [
                                    "Started Today": "Severe nausea: go to a doctor today. IV fluids may be needed if you cannot keep water down.",
                                    "2–3 Days": "Severe nausea 2 days: go to hospital today.",
                                    "More than 3 Days": "Severe nausea 3+ days: go to hospital now — severe dehydration is dangerous."
                                ]
                              ],
                              doList: ["Sip cold water slowly every 5 minutes", "Eat ginger chews or drink ginger tea", "Rest in a cool, fresh-air environment", "Oral rehydration salts to prevent dehydration", "Try acupressure at the P6 point (inner wrist)", "Eat small amounts of bland food once nausea eases"],
                              dontList: ["Don't eat heavy meals", "Don't lie flat immediately after eating", "Don't ignore blood in vomit — emergency", "Don't skip fluids even if difficult — dehydration worsens nausea", "Don't drink dairy when nauseous", "Don't take medications on an empty stomach"],
                              whatToEat: ["Ginger in any form — proven antiemetic", "Plain crackers or dry biscuits — bland carbohydrates settle the stomach", "Peppermint tea — menthol relaxes the stomach muscle", "Banana — easy to digest, replaces potassium lost through vomiting", "Cold water or ice chips — cold reduces nausea sensation", "ORS drinks — critical if vomiting has occurred", "Plain white rice — easily digestible and filling"],
                              whatToAvoid: ["Strong-smelling foods", "Dairy products when nauseous", "Spicy and fried foods", "Caffeine and alcohol", "Large meals", "Lying flat immediately after any food or drink"],
                              homeRemedies: ["Fresh ginger — slice and chew, or make strong tea", "P6 acupressure: press inner wrist 3 finger-widths from wrist crease, hold firmly for 2 minutes", "Cool damp cloth on back of neck — reduces nausea sensation", "Deep slow breathing: in through nose for 5s, out through mouth for 5s", "Fresh air — open a window or step outside", "Lemon aromatherapy — sniffing a cut lemon reduces nausea in clinical studies"],
                              whenToSeekHelp: "Emergency if blood in vomit, nausea after head injury, or signs of severe dehydration.",
                              isMental: false),
        
        "Body Pain": SymptomInfo(name: "Body Pain", emoji: "💪", category: "general",
                                 whatIsIt: "Body pain (myalgia) is aching or soreness felt in muscles — either in specific areas or generalised throughout the body. Often accompanies viral infections.",
                                 causes: ["Viral infection (flu, COVID-19, dengue)", "Overexertion or exercise", "Chronic stress", "Poor posture", "Dehydration", "Vitamin D deficiency"],
                                 redFlags: ["Sudden severe unexplained weakness", "High fever above 39°C with pain", "After significant trauma or injury", "Significant joint swelling"],
                                 prevention: ["Proper warm-up before exercise", "Stay well hydrated daily", "Good ergonomic posture at work", "Adequate protein and vitamin D intake", "Regular gentle stretching"],
                                 advice: [
                                    "Mild": [
                                        "Started Today": "Rest the affected muscles. Warm compress or warm shower. Drink extra water and an electrolyte drink.",
                                        "2–3 Days": "Continue rest and warmth. Gentle stretching may help. Monitor for fever — if present, see a doctor.",
                                        "More than 3 Days": "Body pain 3+ days without fever: see a doctor for blood tests — vitamin D deficiency is very common."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Complete rest for 24 hours. OTC pain relief if appropriate. Warm Epsom salt bath helps significantly.",
                                        "2–3 Days": "Moderate body pain 2 days: see a doctor today — viral infection may need specific treatment.",
                                        "More than 3 Days": "Persistent moderate pain 3+ days: see a doctor today for blood tests."
                                    ],
                                    "Severe": [
                                        "Started Today": "Severe body pain: see a doctor today. Rule out dengue, chikungunya, or COVID-19 with blood tests.",
                                        "2–3 Days": "Severe pain 2 days: go to a clinic today — systemic viral infection needs management.",
                                        "More than 3 Days": "Severe body pain 3+ days: go to hospital today."
                                    ]
                                 ],
                                 doList: ["Rest completely", "Apply warm compress to painful areas", "Drink extra water and electrolyte drinks", "Eat anti-inflammatory foods", "Gentle stretching after the acute phase", "Apply castor oil or mustard oil with warm massage"],
                                 dontList: ["Don't do intense exercise during body pain", "Don't ignore high fever with pain — may be dengue", "Don't skip hydration", "Don't take excessive painkillers without a doctor's guidance", "Don't expose yourself to cold during body pain", "Don't delay doctor visit if pain is with fever above 38.5°C"],
                                 whatToEat: ["Turmeric milk — curcumin is a powerful anti-inflammatory", "Ginger tea — gingerol reduces muscle pain", "Omega-3 rich foods: salmon, walnuts, flaxseeds — reduce muscle inflammation", "Tart cherry juice — reduces post-exertion muscle pain", "Protein-rich foods: eggs, lentils, legumes — needed for muscle repair", "Electrolyte drinks or coconut water — replenishes minerals", "Watermelon — contains L-citrulline which reduces muscle soreness"],
                                 whatToAvoid: ["Processed and fried foods — increase systemic inflammation", "Refined sugars — worsen inflammatory response", "Alcohol completely — impairs muscle recovery", "Insufficient water — dehydration worsens muscle pain", "Cold exposure — vasoconstriction worsens pain in many people", "Overexertion — pushing through severe body pain causes injury"],
                                 homeRemedies: ["Warm Epsom salt bath for 20 minutes — magnesium absorbs through skin and relaxes muscles", "Mustard oil warm massage — traditional Indian pain remedy", "Turmeric and ginger paste applied to painful areas (external)", "Warm castor oil wrap on painful joints", "Tiger Balm or similar menthol balm", "Rest with legs elevated to reduce inflammation in lower limbs"],
                                 whenToSeekHelp: "See a doctor if body pain is severe, with fever above 38.5°C, or lasts more than 5 days.",
                                 isMental: false),
        
        "Physical Fatigue": SymptomInfo(name: "Physical Fatigue", emoji: "😴", category: "general",
                                        whatIsIt: "Physical fatigue is extreme tiredness reducing ability to exert force or perform physical tasks. It differs from mental fatigue and often signals nutritional or medical issues.",
                                        causes: ["Iron deficiency anaemia — very common in India", "Overexertion without adequate recovery", "Poor nutrition", "Dehydration", "Sleep deprivation", "Thyroid disorders"],
                                        redFlags: ["Fatigue lasting 6+ months", "Extreme fatigue after minimal activity (possible CFS)", "Chest pain with fatigue", "Unexplained rapid weight loss"],
                                        prevention: ["Iron and B12 rich diet", "7–9 hours quality sleep", "Regular moderate exercise", "Good hydration", "Annual blood tests for iron, B12, vitamin D, thyroid"],
                                        advice: [
                                            "Mild": [
                                                "Started Today": "20-30 minute rest with legs elevated. Drink water or an electrolyte drink. Light snack with protein and iron.",
                                                "2–3 Days": "Review diet for nutritional gaps — iron and B12 deficiency are very common. Ensure 8 hours of sleep tonight.",
                                                "More than 3 Days": "Persistent mild fatigue 3+ days: see a doctor for blood tests — iron, B12, thyroid, and vitamin D are common causes."
                                            ],
                                            "Moderate": [
                                                "Started Today": "Complete rest for the rest of today. Eat a nourishing iron-rich meal. Sleep 8+ hours tonight.",
                                                "2–3 Days": "Moderate fatigue 2 days: see a doctor for blood tests this week — anaemia is very treatable.",
                                                "More than 3 Days": "Persistent moderate fatigue 3+ days: see a doctor today."
                                            ],
                                            "Severe": [
                                                "Started Today": "Severe fatigue: complete rest today. See a doctor this week for comprehensive blood tests.",
                                                "2–3 Days": "Severe fatigue 2 days: see a doctor today — do not push through. Rest is treatment.",
                                                "More than 3 Days": "Severe fatigue 3+ days: see a doctor today — anaemia, thyroid disorder, or infection needs treatment."
                                            ]
                                        ],
                                        doList: ["Rest completely — rest IS treatment, not laziness", "Eat iron-rich foods at every meal", "Stay hydrated throughout the day", "Sleep 8+ hours in a dark, cool room", "Light walking (not vigorous) to stimulate circulation once resting", "Take prescribed supplements as directed by your doctor"],
                                        dontList: ["Don't push through severe fatigue — it causes injury and worsens the underlying cause", "Don't skip meals — especially protein and iron-rich foods", "Don't drink caffeine to override fatigue — it worsens the crash", "Don't ignore fatigue for weeks without getting blood tests", "Don't take iron supplements without a blood test first — too much iron is also harmful", "Don't do intense exercise when fatigued"],
                                        whatToEat: ["Spinach and dark leafy greens — iron-rich, combats anaemia", "Beetroot — raises haemoglobin and improves exercise tolerance", "Dates and raisins — iron and natural sugar for quick energy", "Lentils and legumes — high iron and protein", "Vitamin C alongside iron (orange juice with spinach) — vitamin C triples iron absorption", "Eggs — B12, iron, and protein", "Pomegranate juice — increases haemoglobin levels", "Jaggery (gud) — traditional Indian iron source"],
                                        whatToAvoid: ["Tea and coffee with meals — tannins block iron absorption by 60%", "Calcium supplements with iron — compete for absorption", "Refined carbohydrates — provide quick energy then a crash", "Processed foods with poor nutritional value", "Alcohol — depletes B12 and iron stores", "Insufficient protein — needed for energy production and muscle maintenance"],
                                        homeRemedies: ["Beetroot and apple juice — iron-rich energy boosting combination", "Dates soaked overnight in water — traditional Indian energy remedy", "Tulsi (basil) leaf tea — adaptogen that combats fatigue", "Warm sesame seed (til) paste with jaggery — high iron combination", "Ashwagandha in warm milk — clinical evidence for reducing fatigue", "Legs elevated position for 20 minutes — improves blood return to heart and reduces fatigue"],
                                        whenToSeekHelp: "See a doctor if fatigue is severe, lasted 2+ weeks, or is with breathlessness or chest pain.",
                                        isMental: false),
        
        "Chest Pain": SymptomInfo(name: "Chest Pain", emoji: "🫀", category: "serious",
                                  whatIsIt: "Chest pain is any discomfort in the chest area. It may signal a life-threatening cardiac emergency and requires immediate evaluation — never ignore it.",
                                  causes: ["Heart attack (myocardial infarction)", "Angina", "Acid reflux (GERD)", "Anxiety or panic attack", "Pulmonary embolism", "Pneumonia or pleuritis"],
                                  redFlags: ["Radiates to left arm, jaw, or back", "Crushing pressure sensation", "With breathlessness and sweating", "Lasts 15+ minutes", "With loss of consciousness"],
                                  prevention: ["Regular cardiac check-ups after age 35", "Heart-healthy diet low in saturated fat", "Stop smoking completely", "Control blood pressure and cholesterol", "Regular physical activity"],
                                  advice: [
                                    "Mild": [
                                        "Started Today": "Stop all activity immediately and sit or lie down. Call someone to be with you. Loosen tight clothing. Do not ignore this symptom.",
                                        "2–3 Days": "Any chest pain returning 2+ days: see a doctor urgently today — recurring chest pain needs cardiac evaluation with ECG.",
                                        "More than 3 Days": "Recurring chest pain 3+ days: go to hospital now for ECG and cardiac assessment."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Call emergency services or go to hospital now. Do not drive yourself. Lie down and loosen clothing.",
                                        "2–3 Days": "Moderate chest pain returning: go to hospital immediately — this may be cardiac.",
                                        "More than 3 Days": "Recurring moderate chest pain: CALL EMERGENCY SERVICES NOW."
                                    ],
                                    "Severe": [
                                        "Started Today": "CALL EMERGENCY SERVICES IMMEDIATELY — 108 or 112. Lie flat. Loosen clothing. Stay calm and still.",
                                        "2–3 Days": "CALL EMERGENCY SERVICES NOW. Severe chest pain recurring is life-threatening.",
                                        "More than 3 Days": "EMERGENCY. CALL 108 OR 112 NOW. Go to hospital immediately."
                                    ]
                                  ],
                                  doList: ["Stop all activity immediately", "Call emergency services (108 or 112)", "Lie down and loosen all tight clothing", "Note the exact time symptoms started", "Stay calm — panic increases oxygen demand", "Chew one regular aspirin (325mg) if not allergic and directed by medical professional"],
                                  dontList: ["Don't drive yourself to hospital", "Don't ignore this symptom — ever", "Don't exert yourself in any way", "Don't delay calling for help", "Don't eat or drink anything until evaluated", "Don't take unprescribed medications"],
                                  whatToEat: ["After evaluation: Omega-3 rich foods: fatty fish, walnuts — protect heart", "Oats — lowers LDL cholesterol", "Berries — antioxidants protect heart vessels", "Dark leafy greens — nitrates improve blood flow", "Olive oil — monounsaturated fats reduce heart disease risk", "Garlic — clinically shown to reduce blood pressure and cholesterol"],
                                  whatToAvoid: ["Saturated and trans fats: red meat, butter, processed snacks", "Salt — raises blood pressure", "Refined sugars and sweets", "Alcohol", "Caffeine in large amounts", "Smoking — the single biggest modifiable heart risk factor"],
                                  homeRemedies: ["DURING EVENT: No home remedies — call emergency services immediately", "Post-recovery: Arjuna bark tea — Ayurvedic cardiac tonic with clinical evidence", "Garlic in diet daily — cholesterol lowering effect", "Omega-3 supplementation under doctor's guidance"],
                                  whenToSeekHelp: "ANY chest pain: seek emergency care immediately. Call 108 or 112 for severe symptoms.",
                                  isMental: false),
        
        "Shortness of Breath": SymptomInfo(name: "Shortness of Breath", emoji: "🫁", category: "serious",
                                           whatIsIt: "Shortness of breath (dyspnea) is the uncomfortable feeling of not getting enough air. It can signal serious cardiac, pulmonary, or haematological conditions.",
                                           causes: ["Asthma attack", "Anxiety or panic attack", "Heart failure", "Pulmonary embolism", "Severe anaemia", "Pneumonia"],
                                           redFlags: ["Bluish lips or nails — oxygen emergency", "Cannot speak full sentences", "Breathless completely at rest", "With chest pain — possible heart attack"],
                                           prevention: ["Never smoke", "Regular cardiovascular exercise to strengthen lungs", "Proper asthma management with prescribed inhalers", "Avoid air pollutants and allergens"],
                                           advice: [
                                            "Mild": [
                                                "Started Today": "Sit upright or lean slightly forward — optimal breathing position. Breathe slowly through pursed lips. Use inhaler if asthmatic.",
                                                "2–3 Days": "Mild breathlessness 2 days: see a doctor today — anaemia and asthma both need evaluation.",
                                                "More than 3 Days": "Breathlessness 3+ days: see a doctor urgently today."
                                            ],
                                            "Moderate": [
                                                "Started Today": "Seek urgent medical attention today. Use inhaler if asthmatic. Avoid all physical exertion.",
                                                "2–3 Days": "Moderate breathlessness 2 days: go to a clinic or hospital today.",
                                                "More than 3 Days": "Persistent moderate breathlessness: go to hospital today."
                                            ],
                                            "Severe": [
                                                "Started Today": "CALL EMERGENCY SERVICES IMMEDIATELY. Sit upright. Loosen clothing. Use inhaler if prescribed.",
                                                "2–3 Days": "CALL EMERGENCY SERVICES NOW. Severe breathlessness 2 days is life-threatening.",
                                                "More than 3 Days": "EMERGENCY. CALL 108 OR 112 NOW."
                                            ]
                                           ],
                                           doList: ["Sit upright — optimal position for maximum lung expansion", "Breathe slowly through pursed lips", "Use prescribed inhaler immediately if asthmatic", "Stay calm — panic worsens breathlessness", "Call someone to stay with you", "Loosen all tight clothing around chest"],
                                           dontList: ["Don't lie flat if breathless — worsens breathing", "Don't exert yourself physically", "Don't ignore blue lips or nails — oxygen emergency", "Don't delay calling emergency services", "Don't exercise during an episode", "Don't use unprescribed inhalers"],
                                           whatToEat: ["After stabilisation: Magnesium-rich foods — relaxes bronchial muscles: spinach, pumpkin seeds", "Ginger tea — anti-inflammatory for airways", "Vitamin C foods — orange, guava — reduce airway inflammation", "Honey — soothes airways and has antimicrobial properties", "Anti-inflammatory diet: turmeric, leafy greens", "Stay well hydrated — keeps mucus thin and easier to clear"],
                                           whatToAvoid: ["Dairy in asthma — may thicken mucus for some individuals", "Sulphite-rich foods: wine, dried fruit — trigger asthma", "Processed foods with preservatives", "Smoke and strong chemical fumes", "Cold air in asthma — triggers bronchospasm", "Allergens specific to your triggers"],
                                           homeRemedies: ["Pursed lip breathing: breathe in through nose 2s, purse lips, breathe out 4s — immediately improves oxygenation", "Tripod position: lean forward with hands on knees — maximises diaphragm expansion", "Eucalyptus steam inhalation for asthma and congestion", "Honey and ginger mixture — soothing for airways", "Fan directed at face — reduces feeling of breathlessness in non-emergency situations"],
                                           whenToSeekHelp: "CALL EMERGENCY for blue lips, breathlessness at rest, or with chest pain.",
                                           isMental: false),
        
        "Severe Dizziness": SymptomInfo(name: "Severe Dizziness", emoji: "😵", category: "serious",
                                        whatIsIt: "Severe dizziness is an intense spinning or imbalance sensation (vertigo) that may signal serious neurological, cardiovascular, or inner ear conditions.",
                                        causes: ["BPPV (benign paroxysmal positional vertigo) — most common", "Low blood pressure (orthostatic hypotension)", "Severe dehydration", "Stroke or TIA — emergency", "Vestibular neuritis", "Medications"],
                                        redFlags: ["With chest pain — possible cardiac", "With sudden severe headache — possible stroke", "After head injury", "With sudden one-sided numbness — stroke sign"],
                                        prevention: ["Stay well hydrated throughout the day", "Stand up slowly from lying or sitting", "Monitor and control blood pressure", "Review medications with doctor if dizziness is a side effect"],
                                        advice: [
                                            "Mild": [
                                                "Started Today": "Sit or lie down safely immediately. Focus your vision on one fixed point. Drink water slowly.",
                                                "2–3 Days": "Mild dizziness 2–3 days: see a doctor this week — BPPV is very treatable with specific exercises.",
                                                "More than 3 Days": "Recurring mild dizziness 3+ days: see a doctor today for blood pressure check and inner ear assessment."
                                            ],
                                            "Moderate": [
                                                "Started Today": "Sit down on the floor safely — do not stand. See a doctor today. Do not drive.",
                                                "2–3 Days": "Moderate dizziness 2 days: see a doctor today for blood pressure and vestibular assessment.",
                                                "More than 3 Days": "Persistent moderate dizziness 3+ days: see a doctor today."
                                            ],
                                            "Severe": [
                                                "Started Today": "CALL EMERGENCY if dizziness is with chest pain, numbness, or confusion — possible stroke. Do the FAST test.",
                                                "2–3 Days": "Severe dizziness 2 days: go to hospital today. Stroke and cardiac causes must be ruled out.",
                                                "More than 3 Days": "Severe dizziness 3+ days: go to hospital now for neurological evaluation."
                                            ]
                                        ],
                                        doList: ["Sit or lie down safely immediately", "Focus on a single fixed point to reduce spinning", "Drink water slowly — dehydration is common cause", "Call someone to stay with you", "Move your head very slowly", "Avoid all driving until evaluated"],
                                        dontList: ["Don't drive", "Don't climb stairs alone", "Don't ignore dizziness with headache or chest pain — emergency", "Don't stand up quickly", "Don't take unprescribed medications", "Don't use screens — worsens vestibular dizziness"],
                                        whatToEat: ["Ginger — proven vestibular suppressant, reduces vertigo", "Hydrating foods: watermelon, cucumber — helps if dizziness is dehydration-related", "Vitamin D rich foods: egg yolk, fortified milk — low vitamin D linked to BPPV", "Magnesium-rich foods — low magnesium causes dizziness", "Potassium-rich foods: banana, orange — regulates fluid balance in inner ear", "Small frequent meals — prevents blood sugar drops that cause dizziness"],
                                        whatToAvoid: ["Caffeine — constricts blood vessels in inner ear", "Alcohol — directly affects vestibular system and blood pressure", "High salt diet — worsens Meniere's disease dizziness", "Excess sugar — blood sugar swings cause dizziness", "Standing up quickly — causes blood pressure drop", "Dehydration — immediately worsens dizziness"],
                                        homeRemedies: ["Epley manoeuvre — repositions ear crystals in BPPV (look up the technique on a reputable medical site)", "Ginger tea — 2 cups daily for vestibular dizziness", "Coriander seed soak: soak 1 tsp in water overnight, strain and drink in morning", "Deep slow breathing — reduces anxiety-related dizziness", "Cold water on wrists — grounds sensation during spinning episodes"],
                                        whenToSeekHelp: "CALL EMERGENCY if dizziness is with chest pain, headache, numbness, or speech difficulty — possible stroke.",
                                        isMental: false),
        
        "Sudden Weakness": SymptomInfo(name: "Sudden Weakness", emoji: "⚡", category: "serious",
                                       whatIsIt: "Sudden unexplained weakness is abrupt loss of strength in one or more limbs — may indicate stroke, TIA, hypoglycaemia, or another serious neurological event.",
                                       causes: ["Stroke or TIA (mini-stroke)", "Severe hypoglycaemia (low blood sugar)", "Multiple sclerosis", "Guillain-Barré syndrome", "Severe electrolyte imbalance"],
                                       redFlags: ["One-sided weakness — immediate stroke sign", "Face drooping on one side", "Slurred or confused speech", "Sudden severe headache accompanying weakness"],
                                       prevention: ["Manage blood pressure and cholesterol with lifestyle and medication", "Control blood sugar if diabetic", "Stop smoking completely", "Regular medical check-ups after age 40"],
                                       advice: [
                                        "Mild": [
                                            "Started Today": "Sit down safely immediately. Check blood sugar if diabetic. Call someone to be with you. Do not drive.",
                                            "2–3 Days": "Any weakness recurring 2 days: see a doctor today urgently — neurological causes need evaluation.",
                                            "More than 3 Days": "Recurring weakness 3+ days: see a doctor today for neurological assessment."
                                        ],
                                        "Moderate": [
                                            "Started Today": "Perform FAST test: Face drooping? Arm weak? Speech slurred? Time to call 108. Any YES = CALL 108 NOW.",
                                            "2–3 Days": "Moderate weakness 2 days: go to hospital today — stroke and TIA must be ruled out.",
                                            "More than 3 Days": "Recurring moderate weakness 3+ days: go to hospital today."
                                        ],
                                        "Severe": [
                                            "Started Today": "CALL EMERGENCY SERVICES IMMEDIATELY — POSSIBLE STROKE. Note exact time symptoms started — critical for treatment.",
                                            "2–3 Days": "CALL 108 NOW. Severe weakness recurring is a neurological emergency.",
                                            "More than 3 Days": "MEDICAL EMERGENCY. CALL 108 OR 112 IMMEDIATELY."
                                        ]
                                       ],
                                       doList: ["Sit or lie down safely immediately", "Call emergency services if one-sided", "Perform FAST stroke test", "Note exact time symptoms started — essential for stroke treatment window", "Stay calm and still", "Call someone to be with you"],
                                       dontList: ["Don't drive under any circumstances", "Don't eat or drink before diagnosis in acute weakness", "Don't ignore one-sided symptoms — stroke emergency", "Don't wait to see if it passes", "Don't take medications not prescribed for this", "Don't panic — it worsens the situation"],
                                       whatToEat: ["Post-evaluation: Omega-3 rich foods — protect nerve function", "Potassium-rich foods: banana, orange juice — if caused by electrolyte imbalance", "Complex carbohydrates — if caused by hypoglycaemia (low blood sugar)", "Vitamin B12 foods: eggs, fish — nerve function depends on B12", "Anti-inflammatory diet long-term to protect blood vessels", "Stay well hydrated at all times"],
                                       whatToAvoid: ["High sodium foods — worsens blood pressure and stroke risk", "Saturated fats — damage blood vessels over time", "Alcohol — affects neurological function", "Smoking — dramatically increases stroke risk", "Dehydration — blood thickens and clots more easily", "Excess sugar if diabetic — damages blood vessels"],
                                       homeRemedies: ["DURING EVENT: No home remedies — call emergency services immediately", "Long-term: Ginkgo biloba — improves cerebral blood flow (consult doctor first)", "Ashwagandha — builds neurological resilience over time", "Regular physical therapy exercises after any neurological event", "Yoga and balance exercises to rehabilitate weakness"],
                                       whenToSeekHelp: "CALL EMERGENCY IMMEDIATELY for one-sided weakness, facial drooping, or speech difficulty — potential stroke.",
                                       isMental: false),
        
        "High Fever": SymptomInfo(name: "High Fever", emoji: "🔥", category: "serious",
                                  whatIsIt: "High fever above 39°C persisting for 3+ days requires urgent evaluation. In India's climate, dengue, malaria, typhoid, and sepsis are key concerns.",
                                  causes: ["Dengue fever", "Malaria", "Typhoid (enteric fever)", "Severe bacterial infections", "Meningitis", "Severe COVID-19 or influenza"],
                                  redFlags: ["Above 39.5°C", "With stiff neck and sensitivity to light — meningitis sign", "With rash — dengue or meningitis", "Confusion or disorientation with fever", "Lasts 72+ hours"],
                                  prevention: ["Mosquito protection: nets, repellents, no stagnant water near home", "Stay vaccinated — typhoid vaccine available", "Safe food and water only", "Consistent hand hygiene"],
                                  advice: [
                                    "Mild": [
                                        "Started Today": "Monitor temperature every 3-4 hours. Drink 3+ litres of fluids today. Complete bed rest.",
                                        "2–3 Days": "High fever 2 days: see a doctor today for blood tests — dengue and malaria must be checked immediately.",
                                        "More than 3 Days": "High fever 3+ days: go to hospital today. Typhoid, malaria, dengue need urgent testing."
                                    ],
                                    "Moderate": [
                                        "Started Today": "Visit a doctor today. Take fever reducer. Stay aggressively hydrated with water, ORS, and coconut water.",
                                        "2–3 Days": "Moderate high fever 2 days: go to hospital today for blood tests — dengue platelet count needs checking.",
                                        "More than 3 Days": "High fever 3+ days: go to hospital today — medically urgent."
                                    ],
                                    "Severe": [
                                        "Started Today": "Temperature above 39.5°C: go to emergency care now. Take fever reducer and stay very hydrated.",
                                        "2–3 Days": "Very high fever 2 days: go to emergency now. IV fluids may be needed.",
                                        "More than 3 Days": "EMERGENCY. Severe high fever 3+ days. Go to hospital IMMEDIATELY — life-threatening without treatment."
                                    ]
                                  ],
                                  doList: ["Drink minimum 3 litres of fluids daily — water, ORS, coconut water, nimbu pani", "Complete bed rest — no exertion whatsoever", "Take fever reducer as directed by doctor", "Monitor temperature every 3-4 hours", "Go to hospital if fever exceeds 39.5°C", "Check for dengue rash daily (red spots on skin)"],
                                  dontList: ["Don't ignore fever with rash or stiff neck — emergency", "Don't delay medical care beyond 24 hours at this level", "Don't wrap in heavy blankets — allows heat to build", "Don't use aspirin — especially risk in dengue (increases bleeding risk)", "Don't eat heavy meals during fever", "Don't take antibiotics without prescription — not effective for viral causes"],
                                  whatToEat: ["Coconut water — the single best electrolyte drink during fever", "ORS (Oral Rehydration Solution) — prevents dangerous dehydration", "Vegetable khichdi or rice water — easily digestible energy", "Nimbu pani (lemon water with salt and sugar) — natural ORS", "Tulsi and ginger kadha — traditional antimicrobial and fever-reducing properties", "Papaya leaf juice — clinical evidence for increasing platelet count in dengue", "Pomegranate juice — boosts immunity and haemoglobin"],
                                  whatToAvoid: ["Solid oily food until fever breaks", "Dairy products during high fever", "Caffeine and alcohol completely", "Ice-cold water — use room temperature or slightly warm", "Self-prescribed antibiotics — incorrect use worsens situation", "Avoiding doctor — high fever in India needs blood tests urgently"],
                                  homeRemedies: ["Lukewarm sponging on forehead, wrists, and neck — most effective physical fever reducer", "Tulsi + ginger + black pepper + honey kadha — 3× daily", "Coriander seed water (dhania water) — diuretic, supports fever clearance", "Wet cloth on forehead changed every 10 minutes", "Resting in a well-ventilated room at 20-24°C", "Papaya leaf juice for dengue — 30ml twice daily (with medical supervision)"],
                                  whenToSeekHelp: "Go to hospital IMMEDIATELY if fever above 39.5°C, lasts 3+ days, or has rash, stiff neck, or confusion.",
                                  isMental: false),
    ]
}

// MARK: - Store
class Store: ObservableObject {
    @Published var screen: AppScreen = .splash
    @Published var onboardPage: Int = 0
    @Published var activeTab: Int = 0
    @Published var showLog: Bool = false
    @Published var showRelief: Bool = false
    @Published var showReport: Bool = false
    @Published var showAlerts: Bool = false
    @Published var showDoctorPrep: Bool = false
    @Published var detailLog: SymptomLog? = nil
    @Published var profile: UserProfile? = nil
    @Published var logs: [SymptomLog] = []
    @Published var goals: [HealthGoal] = []
    @Published var waterCount: Int = 0
    @Published var sleepHours: Double = 0
    @Published var alertBanner: String? = nil
    @Published var alertHistory: [AlertItem] = []
    @Published var darkMode: Bool = false
    
    struct AlertItem: Identifiable, Codable {
        var id = UUID()
        var message: String
        var date: Date
    }
    
    init() {
        if let d = UserDefaults.standard.data(forKey: "ec_prof"),
           let p = try? JSONDecoder().decode(UserProfile.self, from: d) { profile = p }
        if let d = UserDefaults.standard.data(forKey: "ec_logs"),
           let l = try? JSONDecoder().decode([SymptomLog].self, from: d) { logs = l }
        if let d = UserDefaults.standard.data(forKey: "ec_goals"),
           let g = try? JSONDecoder().decode([HealthGoal].self, from: d) { goals = g }
        if let d = UserDefaults.standard.data(forKey: "ec_alerts"),
           let a = try? JSONDecoder().decode([AlertItem].self, from: d) { alertHistory = a }
        waterCount = UserDefaults.standard.integer(forKey: "ec_water")
        sleepHours = UserDefaults.standard.double(forKey: "ec_sleep")
        darkMode   = UserDefaults.standard.bool(forKey: "ec_dark")
    }
    
    func saveProfile(_ p: UserProfile) {
        profile = p
        if let d = try? JSONEncoder().encode(p) { UserDefaults.standard.set(d, forKey: "ec_prof") }
    }
    func addLog(_ l: SymptomLog) {
        logs.append(l)
        if let d = try? JSONEncoder().encode(logs) { UserDefaults.standard.set(d, forKey: "ec_logs") }
        triggerAlert(for: l)
    }
    func deleteLog(at offsets: IndexSet) {
        logs.remove(atOffsets: offsets)
        if let d = try? JSONEncoder().encode(logs) { UserDefaults.standard.set(d, forKey: "ec_logs") }
    }
    func saveGoals() {
        if let d = try? JSONEncoder().encode(goals) { UserDefaults.standard.set(d, forKey: "ec_goals") }
    }
    func setWater(_ n: Int) { waterCount = n; UserDefaults.standard.set(n, forKey: "ec_water") }
    func setSleep(_ h: Double) { sleepHours = h; UserDefaults.standard.set(h, forKey: "ec_sleep") }
    func setDarkMode(_ v: Bool) { darkMode = v; UserDefaults.standard.set(v, forKey: "ec_dark") }
    
    private func triggerAlert(for log: SymptomLog) {
        var msg = ""
        if AppData.seriousSymptoms.contains(log.symptom) {
            msg = "⚠️ \(log.symptom) logged — please seek medical attention if needed."
        } else if log.severity == "Severe" {
            msg = "🔴 Severe \(log.symptom) — monitor closely and see a doctor if worsening."
        } else {
            let recentMental = logs.suffix(5).filter { $0.category == "mental" }
            if recentMental.count >= 3 { msg = "💚 Multiple mental symptoms — Relief Mode can help right now." }
        }
        if !msg.isEmpty {
            alertBanner = msg
            let item = AlertItem(message: msg, date: Date())
            alertHistory.append(item)
            if alertHistory.count > 50 { alertHistory.removeFirst() }
            if let d = try? JSONEncoder().encode(alertHistory) { UserDefaults.standard.set(d, forKey: "ec_alerts") }
        }
    }
    
    func reset() {
        logs = []; profile = nil; goals = []; waterCount = 0; sleepHours = 0
        alertHistory = []; alertBanner = nil; darkMode = false
        ["ec_prof", "ec_logs", "ec_goals", "ec_water", "ec_sleep", "ec_alerts", "ec_dark"]
            .forEach { UserDefaults.standard.removeObject(forKey: $0) }
        onboardPage = 0
        screen = .onboard
    }
    
    // MARK: - Computed Properties
    var riskPct: Double {
        let r = logs.filter { Date().timeIntervalSince($0.date) < 604800 }
        guard !r.isEmpty else { return 0 }
        return min(r.reduce(0.0) { $0 + sevScore($1.severity) } / Double(r.count) / 3.0, 1.0)
    }
    var riskLabel: String { riskPct < 0.34 ? "Low" : riskPct < 0.67 ? "Medium" : "High" }
    var riskColor: Color  { riskPct < 0.34 ? .accentGreen : riskPct < 0.67 ? .accentYellow : .accentRed }
    var todayLogs: [SymptomLog] { logs.filter { Calendar.current.isDateInToday($0.date) } }
    var hasMental: Bool { todayLogs.contains { $0.category == "mental" } }
    var topSymptom: String {
        var c: [String: Int] = [:]; logs.forEach { c[$0.symptom, default: 0] += 1 }
        return c.max(by: { $0.value < $1.value })?.key ?? "None"
    }
    var avgSev: String {
        guard !logs.isEmpty else { return "—" }
        return String(format: "%.1f", logs.reduce(0.0) { $0 + sevScore($1.severity) } / Double(logs.count))
    }
    func logsFor(_ sym: String) -> [SymptomLog] {
        logs.filter { $0.symptom == sym }.sorted { $0.date < $1.date }
    }
    func weekBars() -> [(String, Double, Int)] {
        let lbs = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        return lbs.enumerated().map { i, lb in
            guard let d = Calendar.current.date(byAdding: .day, value: -(6 - i), to: Date()) else { return (lb, 0, 0) }
            let dl = logs.filter { Calendar.current.isDate($0.date, inSameDayAs: d) }
            if dl.isEmpty { return (lb, 0, 0) }
            return (lb, dl.reduce(0.0) { $0 + sevScore($1.severity) } / Double(dl.count), dl.count)
        }
    }
    var bmi: String {
        guard let p = profile, let h = Double(p.height), h > 0,
              let w = Double(p.weight), w > 0 else { return "—" }
        return String(format: "%.1f", w / ((h / 100) * (h / 100)))
    }
    var bmiCategory: String {
        guard let b = Double(bmi) else { return "" }
        if b < 18.5 { return "Underweight" }
        if b < 25   { return "Normal" }
        if b < 30   { return "Overweight" }
        return "Obese"
    }
    var overallTrend: String {
        let r = Array(logs.suffix(10))
        guard r.count >= 4 else { return "neutral" }
        let first = r.prefix(5).reduce(0.0) { $0 + sevScore($1.severity) } / 5
        let last  = r.suffix(5).reduce(0.0) { $0 + sevScore($1.severity) } / 5
        if last > first + 0.3 { return "worsening" }
        if last < first - 0.3 { return "improving" }
        return "stable"
    }
    func uniqueDays() -> Int {
        Set(logs.map { Calendar.current.startOfDay(for: $0.date) }).count
    }
    func symCounts() -> [(String, Int)] {
        var c: [String: Int] = [:]; logs.forEach { c[$0.symptom, default: 0] += 1 }
        return c.sorted { $0.value > $1.value }
    }
    func buildRecs() -> [String] {
        var r = [String]()
        if logs.isEmpty { return ["Start logging symptoms to get personalised recommendations."] }
        if riskPct > 0.6 { r.append("Risk is elevated — consider scheduling a doctor appointment.") }
        if waterCount < 5 { r.append("Under-hydrated today — aim for 6–8 glasses of water.") }
        if sleepHours > 0 && sleepHours < 7 { r.append("Sleep below 7–9 hrs — prioritise rest tonight.") }
        if logs.filter({ $0.category == "mental" }).count >= 3 { r.append("Multiple mental symptoms — regular Relief Mode sessions help.") }
        if logs.filter({ $0.category == "serious" }).count > 0 { r.append("Serious symptoms logged — please consult a healthcare provider.") }
        if r.isEmpty { r.append("Health looks well managed. Keep logging daily for better insights.") }
        r.append("The more you log, the smarter your health insights become.")
        return r
    }
    
    // MARK: - Smart Insights Engine
    struct Insight { let emoji: String; let message: String }
    
    func generateInsights() -> [Insight] {
        guard logs.count >= 5 else { return [] }
        var results: [Insight] = []
        
        // Sleep link
        let logsWithBadSleep = logs.filter { log in
            let cal = Calendar.current
            let day = cal.startOfDay(for: log.date)
            guard let nextDay = cal.date(byAdding: .day, value: 1, to: day) else { return false }
            _ = nextDay
            return sleepHours > 0 && sleepHours < 6
        }
        if logsWithBadSleep.count >= 2 {
            let symName = logsWithBadSleep.map { $0.symptom }.mostCommon() ?? "symptoms"
            results.append(Insight(emoji: "😴", message: "You log \(symName) more often after nights with under 6 hours of sleep (\(logsWithBadSleep.count) of \(logs.count) times)."))
        }
        
        // Hydration link
        let highSevLogs = logs.filter { sevScore($0.severity) >= 2 }
        if highSevLogs.count >= 2 && waterCount < 5 {
            results.append(Insight(emoji: "💧", message: "Symptom severity is higher on low-hydration days. You logged \(highSevLogs.count) moderate/severe entries. Try to reach 8 glasses daily."))
        }
        
        // Day pattern
        var dayCounts: [String: Int] = [:]
        let formatter = DateFormatter(); formatter.dateFormat = "EEEE"
        logs.forEach { dayCounts[formatter.string(from: $0.date), default: 0] += 1 }
        if let topDay = dayCounts.max(by: { $0.value < $1.value }), topDay.value >= 2 {
            results.append(Insight(emoji: "📅", message: "You log the most symptoms on \(topDay.key)s (\(topDay.value) entries) — this could indicate a weekly stress or work pattern."))
        }
        
        // Top symptom recurrence
        let counts = symCounts()
        if let top = counts.first, top.1 >= 3 {
            let sym = top.0
            let sevs = logsFor(sym).map { $0.severity }
            let worstSev = sevs.contains("Severe") ? "Severe" : sevs.contains("Moderate") ? "Moderate" : "Mild"
            results.append(Insight(emoji: "🔁", message: "\(sym) is your most frequent symptom (\(top.1) times), most often at \(worstSev) level. Consider discussing this with a doctor."))
        }
        return results
    }
    
    // MARK: - Doctor Prep
    struct DoctorPrep {
        let patientInfo: [(String, String)]
        let recentSymptoms: [(String, Int, String)]
        let healthTrends: [(String, String)]
        let lifestyleSnapshot: [(String, String)]
        let suggestedQuestions: [String]
    }
    
    func buildDoctorPrep() -> DoctorPrep {
        let p = profile
        let patInfo: [(String, String)] = [
            ("Name",             p?.name ?? "—"),
            ("Age",              p?.age ?? "—"),
            ("Gender",           p?.gender ?? "—"),
            ("Blood Group",      p?.bloodGroup.isEmpty == false ? p!.bloodGroup : "—"),
            ("Height / Weight",  (p?.height.isEmpty == false && p?.weight.isEmpty == false) ? "\(p!.height) cm / \(p!.weight) kg" : "—"),
            ("Known Conditions", p?.conditions.isEmpty == false ? p!.conditions : "None recorded"),
            ("Known Allergies",  p?.allergies.isEmpty == false ? p!.allergies : "None recorded"),
            ("Emergency Contact", p?.emergencyContact.isEmpty == false ? p!.emergencyContact : "Not set")
        ]
        let topSym = symCounts().prefix(5).map { sym, count -> (String, Int, String) in
            let sevs = logsFor(sym).map { $0.severity }
            let worstSev = sevs.contains("Severe") ? "Severe" : sevs.contains("Moderate") ? "Moderate" : "Mild"
            return (sym, count, worstSev)
        }
        let trends: [(String, String)] = [
            ("Overall Risk",     "\(riskLabel) (\(Int(riskPct * 100))% this week)"),
            ("Trend Direction",  overallTrend.capitalized),
            ("Total Logs",       "\(logs.count)"),
            ("Active Days",      "\(uniqueDays())"),
            ("Average Severity", avgSev),
            ("Most Logged",      topSymptom)
        ]
        let lifestyle: [(String, String)] = [
            ("Water Today",       "\(waterCount)/8 glasses"),
            ("Sleep Last Night",  sleepHours > 0 ? String(format: "%.1f hours", sleepHours) : "Not logged"),
            ("Risk Level",        riskLabel),
            ("Mental Symptoms",   "\(logs.filter { $0.category == "mental" }.count) total logged")
        ]
        var questions: [String] = []
        for (sym, _) in symCounts().prefix(3) {
            if sym == "Chest Pain" || sym == "Shortness of Breath" {
                questions.append("I've had recurring \(sym) — should I get an ECG or cardiac evaluation?")
            } else if sym == "High Fever" {
                questions.append("I've had recurring high fever — should I be tested for dengue, malaria, or typhoid?")
            } else if sym == "Headache" {
                questions.append("I get frequent headaches — should I check my blood pressure or get a scan?")
            } else if AppData.mentalSymptoms.contains(sym) {
                questions.append("I've been experiencing \(sym) frequently — what treatment options should I consider?")
            } else {
                questions.append("I've logged \(sym) multiple times — what investigations or lifestyle changes do you recommend?")
            }
        }
        if riskPct > 0.6 { questions.append("My health app shows a high risk score — can you review my recent symptom pattern?") }
        if waterCount < 4 { questions.append("I tend to under-hydrate — are my symptoms possibly connected to dehydration?") }
        if sleepHours > 0 && sleepHours < 6 { questions.append("I'm averaging under 6 hours sleep — could this be affecting my health symptoms?") }
        if questions.isEmpty { questions.append("I've been generally well — what annual check-ups or tests do you recommend for my age?") }
        return DoctorPrep(patientInfo: patInfo, recentSymptoms: Array(topSym),
                          healthTrends: trends, lifestyleSnapshot: lifestyle, suggestedQuestions: questions)
    }
}

// MARK: - String Array Extension
extension Array where Element == String {
    func mostCommon() -> String? {
        var c: [String: Int] = [:]; self.forEach { c[$0, default: 0] += 1 }
        return c.max(by: { $0.value < $1.value })?.key
    }
}
