import SwiftUI

/// Chrome of the floating menus under the top bar: raised surface, 12pt corners,
/// popover shadow, rows 2pt apart.
struct MenuCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s2) { content }
            .padding(Spacing.s6)
            .background(AppColor.Surface.raised, in: RoundedRectangle(cornerRadius: Radius.menu, style: .continuous))
            .elevation(.popover)
    }
}
