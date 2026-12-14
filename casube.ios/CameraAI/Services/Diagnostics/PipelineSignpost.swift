import os

/// Signposts for Instruments › Points of Interest (plan section 2b). Intervals: `frame`
/// (one camera frame through the pipeline), `detect` (Vision), `map+match`; event:
/// `first preview frame`.
enum PipelineSignpost {
    static let signposter = OSSignposter(subsystem: "com.casube.cameraai", category: "pipeline")
}
