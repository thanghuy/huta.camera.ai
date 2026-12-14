import SwiftUI

/// The accent SF Symbol of a feature tile.
struct FeatureIcon: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .iconStyle(.feature)
            .foregroundStyle(AppColor.Accent.base)
    }
}
