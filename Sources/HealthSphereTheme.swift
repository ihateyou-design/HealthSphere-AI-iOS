import SwiftUI

enum HealthSphereTheme {
    static let navy = Color(red: 0.06, green: 0.15, blue: 0.27)
    static let blue = Color(red: 0.10, green: 0.43, blue: 0.82)
    static let teal = Color(red: 0.10, green: 0.66, blue: 0.64)
    static let background = Color(red: 0.95, green: 0.97, blue: 0.99)
    static let muted = Color(red: 0.39, green: 0.46, blue: 0.55)
}

struct SectionCard<Content: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline).foregroundStyle(HealthSphereTheme.navy)
                if let subtitle {
                    Text(subtitle).font(.caption).foregroundStyle(HealthSphereTheme.muted)
                }
            }
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(.black.opacity(0.04)))
    }
}
