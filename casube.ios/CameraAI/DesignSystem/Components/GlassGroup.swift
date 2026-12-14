import SwiftUI

/// Groups neighbouring glass controls in one `GlassEffectContainer` (iOS 26+), so they
/// sample the background together; before that it is just its content.
struct GlassGroup<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer { content }
        } else {
            content
        }
    }
}
