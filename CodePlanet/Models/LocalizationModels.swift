import Foundation

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case zhHans = "zh-Hans"
    case en = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .zhHans: return "简体中文"
        case .en: return "English"
        }
    }

    var shortBadge: String {
        switch self {
        case .zhHans: return "中"
        case .en: return "EN"
        }
    }
}

struct LText: Codable, Hashable {
    let zh: String
    let en: String

    func value(_ lang: AppLanguage) -> String {
        switch lang {
        case .zhHans: return zh
        case .en: return en
        }
    }
}
