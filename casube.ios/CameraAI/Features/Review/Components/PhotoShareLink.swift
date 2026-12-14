import SwiftUI

/// Opens the share sheet for the reviewed photo (header button and "CHIA SẺ").
struct PhotoShareLink<Label: View>: View {
    let photo: CapturedPhoto
    @ViewBuilder var label: Label

    var body: some View {
        ShareLink(
            item: photo,
            preview: SharePreview(L10n.Review.title, image: Image(uiImage: photo.image))
        ) {
            label
        }
    }
}
