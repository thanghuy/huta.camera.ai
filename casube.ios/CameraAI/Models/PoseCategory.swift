import SwiftUI

enum PoseCategory: String, CaseIterable, Identifiable {
    case chanDung, toanThan, doi, yoga

    var id: String { rawValue }

    var label: LocalizedStringKey {
        switch self {
        case .chanDung: L10n.PoseLibrary.Category.portrait
        case .toanThan: L10n.PoseLibrary.Category.fullBody
        case .doi: L10n.PoseLibrary.Category.couple
        case .yoga: L10n.PoseLibrary.Category.yoga
        }
    }
}
