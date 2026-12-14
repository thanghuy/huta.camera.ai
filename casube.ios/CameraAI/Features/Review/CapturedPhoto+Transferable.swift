import SwiftUI
import UniformTypeIdentifiers

/// Shares the reviewed photo as a JPEG (the same encoding "LƯU ẢNH" saves).
extension CapturedPhoto: Transferable {
    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { photo in
            guard let data = photo.image.jpegData(compressionQuality: PhotoSaver.jpegQuality) else {
                throw CocoaError(.fileWriteUnknown)
            }
            return data
        }
    }
}
