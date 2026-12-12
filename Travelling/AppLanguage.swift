import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case ukrainian = "uk"

    static let preferenceKey = "appLanguage"
    static let appGroupSuiteName = "group.io.github.turskyi.Travelling"

    static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupSuiteName)
    }

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: "English"
        case .ukrainian: "Українська"
        }
    }

    static var defaultCode: String {
        let savedCode = sharedDefaults?.string(forKey: preferenceKey) ?? UserDefaults.standard.string(forKey: preferenceKey)
        if let savedCode, AppLanguage(rawValue: savedCode) != nil {
            return savedCode
        }
        let preferredLanguage = Bundle.main.preferredLocalizations.first ?? Locale.current.identifier
        return preferredLanguage.hasPrefix("uk") ? ukrainian.rawValue : english.rawValue
    }

    static var currentCode: String {
        let savedCode = sharedDefaults?.string(forKey: preferenceKey) ?? UserDefaults.standard.string(forKey: preferenceKey)
        return savedCode.flatMap(AppLanguage.init(rawValue:))?.rawValue ?? defaultCode
    }

    static func localized(_ key: String) -> String {
        guard let localizationPath = Bundle.main.path(forResource: currentCode, ofType: "lproj"),
              let localizationBundle = Bundle(path: localizationPath)
        else {
            return NSLocalizedString(key, comment: "")
        }
        return localizationBundle.localizedString(forKey: key, value: nil, table: nil)
    }

    static func countryCount(_ count: Int) -> String {
        let code = currentCode
        if code.hasPrefix("uk") {
            let mod10 = count % 10
            let mod100 = count % 100
            if mod10 == 1 && mod100 != 11 {
                return String(format: localized("%lld країна"), count)
            } else if mod10 >= 2 && mod10 <= 4 && !(mod100 >= 12 && mod100 <= 14) {
                return String(format: localized("%lld країни"), count)
            } else {
                return String(format: localized("%lld країн"), count)
            }
        } else {
            if count == 1 {
                return String(format: localized("%lld country"), count)
            } else {
                return String(format: localized("%lld countries"), count)
            }
        }
    }
}
