import SwiftUI

/// Shared layout of the permission and denied screens: centered illustration and text
/// (scrolls on short screens), a primary button and a text link pinned to the bottom.
struct PermissionLayout<Content: View, Actions: View>: View {
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 0) {
            FillingScrollView {
                VStack(spacing: Spacing.s28) {
                    content
                }
                .padding(.horizontal, AppLayout.Screen.wide)
                .padding(.vertical, Spacing.s24)
            }
            VStack(spacing: Spacing.s6) {
                actions
            }
            .padding(.horizontal, AppLayout.Screen.gutter)
            .padding(.bottom, Spacing.s8)
        }
        .background(AppColor.Surface.base.ignoresSafeArea())
    }
}
