//
//  LMKPhotoCropViewController+Layout.swift
//  LumiKit
//
//  Frame-driven layout of the crop editor: image fitting, the crop frame and
//  its bounds, the dimming mask, handles, and the grid.
//

import LumiKitUI
import UIKit

extension LMKPhotoCropViewController {
    /// Keep the handles and the part of the photo they select in one unobstructed pane.
    private var editingBoundary: CGRect {
        let safe = view.safeAreaLayoutGuide.layoutFrame
        let top = max(safe.minY, cancelButton.frame.maxY, doneButton.frame.maxY)
        let bottom = aspectRatioControl.frame.isEmpty ? safe.maxY : min(safe.maxY, aspectRatioControl.frame.minY)
        guard bottom > top else { return .zero }
        let available = CGRect(x: safe.minX, y: top, width: safe.width, height: bottom - top)
        let pane = view.lmk_reservedRegions.largestPane(in: available)
        let padding = max(resolvedStyle.padding(theme: traitCollection.lmkTheme), resolvedStyle.handleSide / 2)
        guard pane.width > 2 * padding, pane.height > 2 * padding else { return .zero }
        return pane.insetBy(dx: padding, dy: padding)
    }

    /// Where the crop frame may sit: the boundary rect, narrowed to the image when the image
    /// does not fill it (a landscape photo under a square preset crops a square of the photo,
    /// not of the stage).
    var cropArea: CGRect {
        let bounds = boundaryRect
        let imageFrame = imageView.frame
        guard !imageFrame.isEmpty else { return bounds }
        let area = bounds.intersection(imageFrame)
        return area.isEmpty ? bounds : area
    }

    func updateLayout() {
        // A fold or a side bar can move the editor without changing the view's bounds. Ignore
        // temporary empty layouts, keeping the last valid frame for the next remap.
        let area = editingBoundary
        guard !area.isEmpty else { return }
        let previousImageFrame = imageView.frame
        if area != boundaryRect, currentZoomScale > 1, !previousImageFrame.isEmpty, !cropFrame.isEmpty {
            // Zoom out only as far as needed to fit an off-center selection after a resize.
            let spanX = cropFrame.width + 2 * abs(cropFrame.midX - previousImageFrame.midX)
            let spanY = cropFrame.height + 2 * abs(cropFrame.midY - previousImageFrame.midY)
            let maxScale = min(area.width / spanX, area.height / spanY) * previousImageFrame.width / image.size.width
            currentZoomScale = max(1, min(currentZoomScale, maxScale / baseScale(in: area)))
        }
        boundaryRect = area
        updateImageViewFrame()
        if needsInitialLayout {
            needsInitialLayout = false
            createInitialCropFrame()
        } else {
            if previousImageFrame != imageView.frame {
                cropFrame = Self.remapped(cropFrame, from: previousImageFrame, to: imageView.frame)
            }
            // A selection that becomes smaller than the drag minimum still covers the same pixels.
            updateCropFrame(enforceMinimum: false)
        }
        updateOverlayMask()
        updateHandlePositions()
        updateGridLines()
        bringChromeToFront()
    }

    private func baseScale(in area: CGRect) -> CGFloat {
        min(area.width / image.size.width, area.height / image.size.height)
    }

    func updateImageViewFrame() {
        guard image.size.width > 0, image.size.height > 0, !boundaryRect.isEmpty else { return }
        let scale = baseScale(in: boundaryRect) * currentZoomScale
        let scaledWidth = image.size.width * scale
        let scaledHeight = image.size.height * scale
        imageView.frame = CGRect(
            x: boundaryRect.midX - scaledWidth / 2,
            y: boundaryRect.midY - scaledHeight / 2,
            width: scaledWidth,
            height: scaledHeight
        )
    }

    func createInitialCropFrame() {
        let area = cropArea
        let size = Self.initialCropSize(ratio: currentAspectRatio.ratio, in: area.size)
        cropFrame = CGRect(
            x: area.midX - size.width / 2,
            y: area.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
        updateCropFrame()
    }

    /// Fits the crop frame into the crop area (keeping a locked ratio: the frame shrinks as a
    /// whole when the area shrinks, never one side alone) and above the minimum size, then
    /// moves the view.
    func updateCropFrame(updateHandles: Bool = true, enforceMinimum: Bool = true) {
        let bounds = cropArea
        let minimum = enforceMinimum ? resolvedStyle.minimumCropSide(theme: traitCollection.lmkTheme) : 0
        var frame = cropFrame
        if let ratio = currentAspectRatio.ratio {
            frame.size = CGSize(width: max(minimum, frame.width), height: max(minimum, frame.height))
            frame = Self.reshaped(frame, toRatio: ratio, maximum: bounds.size)
        }
        cropFrame = Self.clamped(frame, within: bounds, minimumSize: currentAspectRatio.ratio == nil ? minimum : 0)
        cropFrameView.frame = cropFrame
        cropFrameAccessibilityElement.update()
        if updateHandles {
            updateHandlePositions()
            updateGridLines()
        }
    }

    /// Reshapes the crop frame around its center to the current preset.
    func applyAspectRatioToCropFrame() {
        guard let ratio = currentAspectRatio.ratio else { return }
        cropFrame = Self.reshaped(cropFrame, toRatio: ratio, maximum: cropArea.size)
    }

    /// Scales the crop frame by `factor` around its center, for the VoiceOver adjustments;
    /// the crop area and the minimum size apply as for a drag.
    func scaleCropFrame(by factor: CGFloat) {
        guard factor > 0 else { return }
        let center = CGPoint(x: cropFrame.midX, y: cropFrame.midY)
        let size = CGSize(width: cropFrame.width * factor, height: cropFrame.height * factor)
        cropFrame = CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
        updateCropFrame()
        updateOverlayMask()
    }

    /// Moves the crop frame by `delta`, for the VoiceOver actions; the crop area applies.
    func moveCropFrame(by delta: CGPoint) {
        cropFrame = cropFrame.offsetBy(dx: delta.x, dy: delta.y)
        updateCropFrame()
        updateOverlayMask()
    }

    // MARK: - Overlay, handles, grid

    func updateOverlayMask() {
        let path = UIBezierPath(rect: overlayView.bounds)
        path.append(UIBezierPath(rect: cropFrame).reversing())
        overlayMaskLayer.path = path.cgPath
    }

    func updateHandlePositions() {
        let width = cropFrame.width
        let height = cropFrame.height
        let half = resolvedStyle.handleSide / 2

        cornerHandleViews[.topLeft]?.frame.origin = CGPoint(x: -half, y: -half)
        cornerHandleViews[.topRight]?.frame.origin = CGPoint(x: width - half, y: -half)
        cornerHandleViews[.bottomLeft]?.frame.origin = CGPoint(x: -half, y: height - half)
        cornerHandleViews[.bottomRight]?.frame.origin = CGPoint(x: width - half, y: height - half)

        // Edge handles exist only for the free ratio.
        let showsEdges = currentAspectRatio == .free
        edgeHandleViews[.top]?.frame.origin = CGPoint(x: width / 2 - half, y: -half)
        edgeHandleViews[.bottom]?.frame.origin = CGPoint(x: width / 2 - half, y: height - half)
        edgeHandleViews[.left]?.frame.origin = CGPoint(x: -half, y: height / 2 - half)
        edgeHandleViews[.right]?.frame.origin = CGPoint(x: width - half, y: height / 2 - half)
        for handleView in edgeHandleViews.values {
            handleView.isHidden = !showsEdges
        }
    }

    func updateGridLines() {
        let width = cropFrame.width
        let height = cropFrame.height
        let count = resolvedStyle.gridCount
        guard width > 0, height > 0, resolvedStyle.drawsGrid else {
            gridLayer.path = nil
            return
        }
        let path = UIBezierPath()
        let divisions = CGFloat(count + 1)
        for line in 1 ... count {
            let x = width * CGFloat(line) / divisions
            path.move(to: CGPoint(x: x, y: 0))
            path.addLine(to: CGPoint(x: x, y: height))
            let y = height * CGFloat(line) / divisions
            path.move(to: CGPoint(x: 0, y: y))
            path.addLine(to: CGPoint(x: width, y: y))
        }
        gridLayer.frame = cropFrameView.bounds
        gridLayer.path = path.cgPath
    }

    // MARK: - Pure geometry

    /// The largest crop size of `ratio` (nil = the whole area) that fits in `area`.
    nonisolated static func initialCropSize(ratio: CGFloat?, in area: CGSize) -> CGSize {
        guard let ratio, ratio > 0 else { return area }
        if ratio >= 1 {
            let width = min(area.width, area.height * ratio)
            return CGSize(width: width, height: width / ratio)
        }
        let height = min(area.height, area.width / ratio)
        return CGSize(width: height * ratio, height: height)
    }

    /// `size` reshaped to `ratio` (keeping the larger dimension), capped to `maximum`.
    nonisolated static func reshaped(_ size: CGSize, toRatio ratio: CGFloat, maximum: CGSize) -> CGSize {
        guard ratio > 0, size.width > 0, size.height > 0 else { return size }
        var width = size.width
        var height = size.height
        if width / height > ratio {
            height = width / ratio
        } else {
            width = height * ratio
        }
        if width > maximum.width {
            width = maximum.width
            height = width / ratio
        }
        if height > maximum.height {
            height = maximum.height
            width = height * ratio
        }
        return CGSize(width: width, height: height)
    }

    /// `frame` reshaped around its center to `ratio`, capped to `maximum`.
    nonisolated static func reshaped(_ frame: CGRect, toRatio ratio: CGFloat, maximum: CGSize) -> CGRect {
        let size = reshaped(frame.size, toRatio: ratio, maximum: maximum)
        return CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height)
    }

    /// `frame`, given in the same coordinates as `source`, over the same part of the image once
    /// the image sits at `target` (the image moved or changed size under it).
    nonisolated static func remapped(_ frame: CGRect, from source: CGRect, to target: CGRect) -> CGRect {
        guard source.width > 0, source.height > 0, target.width > 0, target.height > 0 else { return frame }
        let scaleX = target.width / source.width
        let scaleY = target.height / source.height
        return CGRect(
            x: target.minX + (frame.minX - source.minX) * scaleX,
            y: target.minY + (frame.minY - source.minY) * scaleY,
            width: frame.width * scaleX,
            height: frame.height * scaleY
        )
    }

    /// `frame` moved and shrunk into `bounds`, respecting `minimumSize` where it fits.
    nonisolated static func clamped(_ frame: CGRect, within bounds: CGRect, minimumSize: CGFloat) -> CGRect {
        var result = frame
        result.size.width = min(bounds.width, max(result.width, minimumSize))
        result.size.height = min(bounds.height, max(result.height, minimumSize))
        result.origin.x = max(bounds.minX, min(result.origin.x, bounds.maxX - result.width))
        result.origin.y = max(bounds.minY, min(result.origin.y, bounds.maxY - result.height))
        return result
    }
}
