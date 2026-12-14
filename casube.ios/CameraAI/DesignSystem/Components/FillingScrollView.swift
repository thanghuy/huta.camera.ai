import SwiftUI

/// A vertical scroll view whose content is at least as tall as the view: on a tall
/// screen the content lays out like a plain stack (spacers expand), on a short one
/// (iPhone SE, large Dynamic Type) it scrolls instead of clipping.
struct FillingScrollView<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { geometry in
            ScrollView(.vertical) {
                content
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
    }
}
