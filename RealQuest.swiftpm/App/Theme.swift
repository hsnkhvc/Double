import SwiftUI

enum Theme {
    static let teal = Color(red: 0.05, green: 0.55, blue: 0.53)
    static let deepTeal = Color(red: 0.03, green: 0.32, blue: 0.36)
    static let plum = Color(red: 0.45, green: 0.18, blue: 0.42)
    static let coral = Color(red: 0.93, green: 0.36, blue: 0.40)
    static let sunset = Color(red: 0.98, green: 0.62, blue: 0.33)
    static let sky = Color(red: 0.25, green: 0.52, blue: 0.90)
    static let leaf = Color(red: 0.30, green: 0.66, blue: 0.38)

    static var heroGradient: LinearGradient {
        LinearGradient(colors: [teal, deepTeal, plum, coral], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

enum TimeFormat {
    /// 125 -> "02:05", 3725 -> "1:02:05"
    static func clock(_ seconds: TimeInterval) -> String {
        let total = Int(seconds.rounded(.up))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 { return String(format: "%d:%02d:%02d", h, m, s) }
        return String(format: "%02d:%02d", m, s)
    }
}
