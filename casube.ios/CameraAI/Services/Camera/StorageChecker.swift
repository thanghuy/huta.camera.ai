import Foundation

/// Reads how much space the device has left, for the save preflight
/// (`SaveErrorClassifier.preflight`).
enum StorageChecker {
    /// Free bytes for user-initiated data (what iOS would make room for), or nil when
    /// it can't be read — then saving is simply attempted.
    static func availableBytes() -> Int64? {
        let home = URL(fileURLWithPath: NSHomeDirectory())
        let values = try? home.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
        return values?.volumeAvailableCapacityForImportantUsage
    }
}
