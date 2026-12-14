import SwiftUI

enum PoseDifficulty: CaseIterable {
    case easy, medium, hard

    var label: LocalizedStringKey {
        switch self {
        case .easy: L10n.PoseLibrary.Difficulty.easy
        case .medium: L10n.PoseLibrary.Difficulty.medium
        case .hard: L10n.PoseLibrary.Difficulty.hard
        }
    }
}
