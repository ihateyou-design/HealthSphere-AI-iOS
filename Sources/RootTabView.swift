import SwiftUI

enum AppTab: String, CaseIterable {
    case home = "Home"
    case learn = "Learn"
    case station = "Station"
    case profile = "Profile"

    var icon: String {
        switch self {
        case .home: "house.fill"
        case .learn: "book.closed.fill"
        case .station: "wave.3.right"
        case .profile: "person.crop.circle.fill"
        }
    }
}

struct RootTabView: View {
    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem { Label(AppTab.home.rawValue, systemImage: AppTab.home.icon) }
                .tag(AppTab.home)

            LearningView()
                .tabItem { Label(AppTab.learn.rawValue, systemImage: AppTab.learn.icon) }
                .tag(AppTab.learn)

            HealthCheckStationView()
                .tabItem { Label(AppTab.station.rawValue, systemImage: AppTab.station.icon) }
                .tag(AppTab.station)

            ProfileView()
                .tabItem { Label(AppTab.profile.rawValue, systemImage: AppTab.profile.icon) }
                .tag(AppTab.profile)
        }
        .tint(HealthSphereTheme.blue)
    }
}

struct DashboardView: View {
    private let features: [(String, String, String)] = [
        ("AI Health Assistant", "Educational answers and healthy-habit guidance", "sparkles"),
        ("First-Aid Helper", "Basic safety information and when to seek help", "cross.case.fill"),
        ("Medical Imaging", "Learn about MRI, CT, X-ray and ultrasound", "waveform.path.ecg"),
        ("Health Monitoring", "Build awareness of everyday health habits", "heart.text.square.fill")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("HEALTHSPHERE AI")
                            .font(.caption.weight(.bold))
                            .tracking(1.5)
                            .foregroundStyle(.white.opacity(0.8))
                        Text("Your health,
your awareness.")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Learn healthy habits and explore health science.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.88))
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        LinearGradient(colors: [HealthSphereTheme.navy, HealthSphereTheme.blue],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 24)
                    )

                    SectionCard(title: "Explore HealthSphere", subtitle: "Choose a learning area") {
                        ForEach(features, id: \.0) { item in
                            NavigationLink {
                                FeatureDetailView(title: item.0, description: item.1, icon: item.2)
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: item.2)
                                        .font(.title3)
                                        .foregroundStyle(HealthSphereTheme.blue)
                                        .frame(width: 42, height: 42)
                                        .background(HealthSphereTheme.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(item.0).font(.subheadline.weight(.semibold)).foregroundStyle(HealthSphereTheme.navy)
                                        Text(item.1).font(.caption).foregroundStyle(HealthSphereTheme.muted)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 5)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Text("HealthSphere AI is an educational tool, not a diagnostic service.")
                        .font(.caption)
                        .foregroundStyle(HealthSphereTheme.muted)
                        .padding(.horizontal, 4)
                }
                .padding()
            }
            .background(HealthSphereTheme.background)
            .navigationBarHidden(true)
        }
    }
}

struct LearningView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("First-Aid Helper") {
                    FeatureDetailView(title: "First-Aid Helper", description: "Basic first-aid awareness and emergency guidance.", icon: "cross.case.fill")
                }
                NavigationLink("Medical Imaging") {
                    FeatureDetailView(title: "Medical Imaging", description: "Explore MRI, CT, X-ray and ultrasound.", icon: "waveform.path.ecg")
                }
                NavigationLink("Healthy Habits") {
                    FeatureDetailView(title: "Healthy Habits", description: "Learn about sleep, hydration, movement and screen breaks.", icon: "heart.fill")
                }
                NavigationLink("AI Health Assistant") {
                    FeatureDetailView(title: "AI Health Assistant", description: "A learning assistant for general health-awareness topics.", icon: "sparkles")
                }
            }
            .navigationTitle("Learn")
        }
    }
}

struct FeatureDetailView: View {
    let title: String
    let description: String
    let icon: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 44))
                .foregroundStyle(HealthSphereTheme.blue)
                .padding(22)
                .background(HealthSphereTheme.blue.opacity(0.10), in: Circle())
            Text(title).font(.title2.bold()).foregroundStyle(HealthSphereTheme.navy)
            Text(description).multilineTextAlignment(.center).foregroundStyle(HealthSphereTheme.muted)
            Text("This section will be connected to the matching HealthSphere AI content and workflows as the source project is integrated.")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(HealthSphereTheme.muted)
                .padding(.top, 8)
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(HealthSphereTheme.background)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    Label("Sign-in and account sync", systemImage: "person.crop.circle")
                    Label("Health profile", systemImage: "heart.text.square")
                }
                Section("App") {
                    Label("Offline learning content", systemImage: "wifi.slash")
                    Label("Privacy and safety", systemImage: "lock.shield")
                    Label("About HealthSphere AI", systemImage: "info.circle")
                }
                Section {
                    Text("For health education only. For urgent concerns, contact a trusted adult and local emergency services.")
                        .font(.footnote)
                        .foregroundStyle(HealthSphereTheme.muted)
                }
            }
            .navigationTitle("Profile")
        }
    }
}
