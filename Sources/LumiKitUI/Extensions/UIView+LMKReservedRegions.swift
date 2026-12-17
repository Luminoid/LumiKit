//
//  UIView+LMKReservedRegions.swift
//  LumiKit
//

internal import LMKUIKitRegions
import UIKit

public extension UIView {
    /// Active system regions in this view's coordinates, including their system margins.
    /// Read from a layout pass so UIKit tracks changes even if the window size stays the same.
    /// Empty with an SDK or system before iOS 27.1, and on Mac Catalyst.
    var lmk_reservedRegions: LMKScene.ReservedRegions {
        LMKScene.ReservedRegions(
            divisions: LMKReservedRegionFrames(self, true).map(\.cgRectValue),
            occlusions: LMKReservedRegionFrames(self, false).map(\.cgRectValue)
        )
    }
}

public extension LMKScene {
    /// Areas to consider in addition to safe-area insets when placing custom content.
    nonisolated struct ReservedRegions: Equatable, Sendable {
        /// Active folds. A tall region separates left and right panes.
        public var divisions: [CGRect]
        /// Areas covered by system elements, such as an active camera.
        public var occlusions: [CGRect]

        /// Creates reserved regions from rectangles in the same coordinate space as the area passed to `largestPane(in:)`.
        public init(divisions: [CGRect] = [], occlusions: [CGRect] = []) {
            self.divisions = divisions
            self.occlusions = occlusions
        }

        /// The largest clear rectangle in `area`, or zero when no space remains.
        /// Pass a safe-area frame to account for bars as well as hardware.
        public func largestPane(in area: CGRect) -> CGRect {
            clearFrames(in: area).max { $0.width * $0.height < $1.width * $1.height } ?? .zero
        }

        /// Each obstacle leaves up to four candidate rectangles. Keep overlapping candidates
        /// so a corner occlusion allows either a tall narrow pane or a wide short one.
        private func clearFrames(in area: CGRect) -> [CGRect] {
            guard !area.isEmpty else { return [] }
            return (divisions + occlusions).reduce([area]) { frames, region in
                frames.flatMap { frame -> [CGRect] in
                    let cut = region.intersection(frame)
                    guard !cut.isEmpty else { return [frame] }
                    return [
                        CGRect(x: frame.minX, y: frame.minY, width: cut.minX - frame.minX, height: frame.height),
                        CGRect(x: cut.maxX, y: frame.minY, width: frame.maxX - cut.maxX, height: frame.height),
                        CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: cut.minY - frame.minY),
                        CGRect(x: frame.minX, y: cut.maxY, width: frame.width, height: frame.maxY - cut.maxY),
                    ].filter { !$0.isEmpty }
                }
            }
        }

        /// Keep the control close to the preferred position, even when a larger pane is farther away.
        func nearestCenter(to point: CGPoint, side: CGFloat, in area: CGRect) -> CGPoint {
            func clamped(to rect: CGRect) -> CGPoint {
                let dx = min(rect.width, side) / 2
                let dy = min(rect.height, side) / 2
                return CGPoint(
                    x: min(max(point.x, rect.minX + dx), rect.maxX - dx),
                    y: min(max(point.y, rect.minY + dy), rect.maxY - dy)
                )
            }

            let candidates = clearFrames(in: area).filter { $0.width >= side && $0.height >= side }
            return candidates.map(clamped).min {
                hypot($0.x - point.x, $0.y - point.y) < hypot($1.x - point.x, $1.y - point.y)
            } ?? clamped(to: area)
        }
    }
}
