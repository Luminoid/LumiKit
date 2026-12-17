//
//  PhotoGridExample.swift
//  LumiKitExample
//
//  Photo Grid: Pinch columns, drag to select, sort, fit or fill.
//

import LumiKitCore
import LumiKitPhoto
import LumiKitUI
import SnapKit
import UIKit

// MARK: - Photo Grid

final class PhotoGridDetailViewController: UIViewController, LMKPhotoGridDataSource, LMKPhotoGridDelegate {
    /// Cache just the encoded samples. Like a disk-backed source, the grid decodes each
    /// request off the main actor at the size asked for.
    private let sampleImageData = NSCache<NSNumber, NSData>()
    private let sampleDates: [Date] = {
        let calendar = Calendar.current
        let now = Date()
        return (0 ..< 300).map { index in
            let dayOffset = -(index * 2 + (index * 7) % 5)
            return calendar.date(byAdding: .day, value: dayOffset, to: now) ?? now
        }
    }()

    private var gridVC: LMKPhotoGridViewController?
    private var showsEmptyState = false
    /// The catalog's title, restored when selection mode ends.
    private var pageTitle: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        pageTitle = title
        view.backgroundColor = LMKColor.backgroundPrimary
        sampleImageData.countLimit = sampleDates.count
        setupGrid()
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(title: "Empty", style: .plain, target: self, action: #selector(toggleEmptyState)),
            UIBarButtonItem(title: "Select", style: .plain, target: self, action: #selector(toggleSelection)),
        ]
    }

    @objc private func toggleEmptyState() {
        showsEmptyState.toggle()
        navigationItem.rightBarButtonItems?.first?.title = showsEmptyState ? "Populate" : "Empty"
        gridVC?.reloadData()
    }

    /// Multi-selection: taps toggle cells instead of opening the browser.
    @objc private func toggleSelection() {
        guard let gridVC else { return }
        gridVC.allowsMultipleSelection.toggle()
        navigationItem.rightBarButtonItems?.last?.title = gridVC.allowsMultipleSelection ? "Done" : "Select"
        title = gridVC.allowsMultipleSelection ? "0 selected" : pageTitle
    }

    private static let sampleSymbols = [
        "star.fill", "camera.fill", "sun.max.fill", "drop.fill", "flame.fill",
        "leaf.fill", "heart.fill", "bolt.fill", "moon.fill", "cloud.fill",
        "snowflake", "wind", "tornado", "sparkles", "wand.and.stars",
        "paintbrush.fill", "eyedropper.full", "scissors", "pencil", "trash.fill",
        "globe", "map.fill", "location.fill", "flag.fill", "pin.fill",
        "bell.fill", "tag.fill", "bookmark.fill", "envelope.fill", "phone.fill",
        "video.fill", "mic.fill", "speaker.wave.3.fill", "music.note",
        "play.fill", "pause.fill", "stop.fill", "forward.fill", "backward.fill",
        "shuffle", "repeat", "airplayaudio", "antenna.radiowaves.left.and.right",
        "wifi", "network", "lock.fill", "key.fill", "shield.fill",
        "person.fill", "person.2.fill", "person.3.fill",
    ]

    private static let sampleColors: [UIColor] = [
        .systemRed, .systemOrange, .systemYellow, .systemGreen, .systemMint,
        .systemTeal, .systemCyan, .systemBlue, .systemIndigo, .systemPurple,
        .systemPink, .systemBrown, .systemGray, .systemGray2, .systemGray3,
    ]

    private static let sampleAspectRatios: [CGSize] = [
        CGSize(width: 200, height: 200),   // 1:1
        CGSize(width: 200, height: 150),   // 4:3 landscape
        CGSize(width: 150, height: 200),   // 3:4 portrait
        CGSize(width: 200, height: 112),   // 16:9 landscape
        CGSize(width: 112, height: 200),   // 9:16 portrait
        CGSize(width: 200, height: 133),   // 3:2 landscape
        CGSize(width: 133, height: 200),   // 2:3 portrait
        CGSize(width: 200, height: 260),   // tall portrait
        CGSize(width: 260, height: 200),   // wide landscape
    ]

    /// Generate only requested samples. PNG keeps the symbols sharp and avoids the iOS 27
    /// simulator's unsupported RGBA pixel buffer during JPEG thumbnail decoding.
    private func sampleData(at index: Int) async -> Data? {
        guard sampleDates.indices.contains(index), !Task.isCancelled else { return nil }
        let key = NSNumber(value: index)
        if let cached = sampleImageData.object(forKey: key) { return cached as Data }

        let symbol = Self.sampleSymbols[index % Self.sampleSymbols.count]
        let color = Self.sampleColors[index % Self.sampleColors.count]
        let size = Self.sampleAspectRatios[index % Self.sampleAspectRatios.count]
        guard let image = LMKImage.makeSymbolImage(
            symbol, size: size,
            symbolPointSize: min(size.width, size.height) * 0.3, tintColor: color,
            backgroundColor: color.lmk_composited(over: LMKColor.backgroundPrimary, alpha: LMKAlpha.xs)
        ), let data = await Self.encodeSample(image), !Task.isCancelled else { return nil }
        sampleImageData.setObject(data as NSData, forKey: key)
        return data
    }

    @concurrent
    private nonisolated static func encodeSample(_ image: UIImage) async -> Data? {
        Task.isCancelled ? nil : image.pngData()
    }

    private func setupGrid() {
        let grid = LMKPhotoGridViewController(columnCount: 3)
        grid.dataSource = self
        grid.delegate = self
        grid.onSelectionChange = { [weak self] selection in
            self?.title = "\(selection.count) selected"
        }
        grid.contextMenuProvider = { [weak self] index in
            UIMenu(children: [
                UIAction(title: "Show index", image: UIImage(systemName: "number")) { _ in
                    guard let self else { return }
                    LMKToast.show(.info, "Data source index \(index)", in: self)
                },
            ])
        }
        gridVC = grid

        addChild(grid)
        view.addSubview(grid.view)
        grid.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        grid.didMove(toParent: self)
    }

    // MARK: - LMKPhotoGridDataSource

    var numberOfPhotos: Int { showsEmptyState ? 0 : sampleDates.count }

    /// The full-size image, for the browser: decoded off the main actor and prepared for display.
    func photoGridImage(at index: Int) async -> UIImage? {
        guard let data = await sampleData(at: index) else { return nil }
        return await Task.detached { () -> UIImage? in
            guard let image = UIImage(data: data) else { return nil }
            return image.preparingForDisplay() ?? image
        }.value
    }

    /// A cell's thumbnail, decoded straight to the cell's pixel size (never a full-size decode).
    /// The grid shows its neutral placeholder meanwhile, and its generation token drops results
    /// that land after the cell was recycled, so no reuse bookkeeping is needed here.
    func photoGridThumbnail(at index: Int, pixelSize: CGSize) async -> UIImage? {
        guard let data = await sampleData(at: index) else { return nil }
        return await LMKImage.downsample(data: data, maxPixelSize: max(pixelSize.width, pixelSize.height))
    }

    func photoGridDate(at index: Int) -> Date? {
        sampleDates[lmk_safe: index]
    }

    /// Demo: mark every 5th cell as a Live Photo so the LIVE badge overlay is
    /// visible in the example. Real hosts would check whichever paired-file
    /// metadata they track alongside the still image.
    func photoGridIsLivePhoto(at index: Int) -> Bool {
        sampleDates.indices.contains(index) && index.isMultiple(of: 5)
    }

    // MARK: - LMKPhotoGridDelegate

    /// Runs while the browser is on top, so the toast goes there.
    func photoGrid(_ grid: LMKPhotoGridViewController, didRequestActionForPhotoAt index: Int) {
        LMKToast.show(.info, "Action for photo \(index + 1)", in: grid.browser ?? self)
    }
}
