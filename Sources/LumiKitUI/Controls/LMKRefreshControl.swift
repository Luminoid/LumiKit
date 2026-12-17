//
//  LMKRefreshControl.swift
//  LumiKit
//

import UIKit

/// Pull to draw a ring. While content loads, the ring spins until the host calls `endRefreshing()`.
///
/// Install on a scroll view to track its pulls automatically. On a Mac the installer returns
/// `nil` and `makeRefreshKeyCommand(action:)` supplies the equivalent Command-R shortcut.
///
/// ```swift
/// let refresh = LMKRefreshControl.install(on: collectionView) { [weak self] in self?.reload() }
/// ```
///
/// For manual tracking, call `updatePullProgress(scrollView:)` from `scrollViewDidScroll` and
/// `handleEndDragging(scrollView:)` from `scrollViewDidEndDragging`.
/// Reduce Motion uses the system refresh indicator in place of the animated ring.
public final class LMKRefreshControl: UIRefreshControl, LMKThemeApplying {
    // MARK: - Style

    /// Controls the ring's appearance, pull behavior and haptic feedback.
    public nonisolated struct Style: Sendable, Equatable, LMKThemeExtension {
        /// Pull distance in points for a full ring. Defaults to the theme's pull threshold.
        public var pullThreshold: CGFloat?
        /// Minimum time the spinner stays up after a refresh starts. Defaults to 0.8 seconds.
        public var minimumSpinDuration: TimeInterval?
        /// Side of the ring's canvas, including padding. Defaults to twice the theme's xxl spacing.
        public var size: CGFloat?
        /// Ring color. Defaults to the primary accent.
        public var tintColor: UIColor?
        /// Impact haptic when the pull crosses the threshold. Enabled by default.
        public var haptics: Bool?

        /// Creates a style that inherits each omitted value from the theme.
        public init(
            pullThreshold: CGFloat? = nil,
            minimumSpinDuration: TimeInterval? = nil,
            size: CGFloat? = nil,
            tintColor: UIColor? = nil,
            haptics: Bool? = nil
        ) {
            self.pullThreshold = pullThreshold
            self.minimumSpinDuration = minimumSpinDuration
            self.size = size
            self.tintColor = tintColor
            self.haptics = haptics
        }

        /// A style with no overrides.
        public static let defaultValue = Self()

        /// Returns a copy with each non-nil value from `other` applied.
        public func merging(_ other: Self) -> Self {
            Self(
                pullThreshold: other.pullThreshold ?? pullThreshold,
                minimumSpinDuration: other.minimumSpinDuration ?? minimumSpinDuration,
                size: other.size ?? size,
                tintColor: other.tintColor ?? tintColor,
                haptics: other.haptics ?? haptics
            )
        }
    }

    // MARK: - Strings

    /// Localized text for the keyboard shortcut.
    public nonisolated struct Strings: Sendable, Equatable {
        /// Title of the Command-R key command.
        public var refresh: String

        /// Uses the localized refresh title unless you provide a replacement.
        public init(refresh: String = LMKLocalized("refreshControl.refresh")) {
            self.refresh = refresh
        }
    }

    /// Process-wide strings. Override at app launch to localize.
    public nonisolated(unsafe) static var strings = Strings()

    // MARK: - Constants

    private static let defaultMinimumSpinDuration: TimeInterval = 0.8
    private static let spinKey = "spin"
    private static let spinCycle: TimeInterval = 2
    // Proportions of the original ring within its square canvas.
    private static let ringRadiusRatio: CGFloat = 100 / 320
    private static let strokeWidthRatio: CGFloat = 12 / 320

    // MARK: - Properties

    /// Per-instance style, layered over `theme.refreshControl`.
    public var style: Style {
        didSet {
            guard style != oldValue else { return }
            applyTheme(traitCollection.lmkTheme)
        }
    }

    /// Called at the end of every `applyTheme`, for tweaks the style does not cover.
    public var didApplyStyle: ((LMKRefreshControl) -> Void)?

    /// The style in effect after the theme and instance style are merged.
    public private(set) var resolvedStyle = Style()

    /// Called on a user-initiated refresh, alongside `.valueChanged`.
    public var onRefresh: (() -> Void)?

    /// The canvas for the native ring. Its contents are decorative.
    public let ringView = UIView()
    let ringLayer = CAShapeLayer()

    /// The scroll view `install(on:)` attached to, if any.
    public private(set) weak var attachedScrollView: UIScrollView?

    /// Whether the spinner is up: from `beginRefreshing()` until the fade after `endRefreshing()`
    /// completes. Unlike `isRefreshing`, it does not depend on the scroll view being on screen.
    public private(set) var isAnimatingRefresh = false

    /// Whether an `endRefreshing()` is waiting out `minimumSpinDuration`.
    public var hasPendingEndRefresh: Bool { pendingEndRefresh != nil }

    // MARK: - State

    private var isTriggeringRefresh = false
    private var isDismissing = false
    private var passedThreshold = false
    /// A finger that stayed down through a refresh must lift before its pull can arm another.
    private var needsRelease = false
    private var spinStartTime: Date?
    private var pendingEndRefresh: Task<Void, Never>?
    private var contentOffsetObservation: NSKeyValueObservation?

    // MARK: - Initialization

    /// Creates a control with per-instance overrides for the theme's refresh style.
    public init(style: Style) {
        self.style = style
        super.init()
        setup()
    }

    /// Creates a control that inherits its style from the theme.
    override public convenience init() {
        self.init(style: Style())
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        pendingEndRefresh?.cancel()
    }

    private func setup() {
        ringView.isAccessibilityElement = false
        ringView.isUserInteractionEnabled = false
        ringView.isHidden = true
        ringLayer.fillColor = nil
        ringLayer.lineCap = .round
        ringLayer.strokeEnd = 0
        // The finger drives every frame of the pull. Disable implicit interpolation.
        ringLayer.actions = ["strokeEnd": NSNull(), "strokeColor": NSNull(), "lineWidth": NSNull(), "path": NSNull(), "bounds": NSNull(), "position": NSNull()]
        ringView.layer.addSublayer(ringLayer)
        addSubview(ringView)
        addTarget(self, action: #selector(handleValueChanged), for: .valueChanged)
        registerForTraitChanges([UITraitUserInterfaceStyle.self, UITraitAccessibilityContrast.self]) { (control: Self, _: UITraitCollection) in
            control.applyTint()
        }
        NotificationCenter.default.addObserver(self, selector: #selector(updateSpinnerVisibility), name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(resumeSpinning), name: UIApplication.didBecomeActiveNotification, object: nil)
        lmk_startApplyingTheme()
    }

    // MARK: - Installation

    /// Installs a control on `scrollView` and tracks its pulls; returns `nil` under Mac
    /// Catalyst's Mac idiom, where `UIRefreshControl` is unsupported (offer
    /// `makeRefreshKeyCommand(action:)` there instead).
    public static func install(
        on scrollView: UIScrollView,
        style: Style = Style(),
        onRefresh: (() -> Void)? = nil
    ) -> LMKRefreshControl? {
        guard scrollView.traitCollection.userInterfaceIdiom != .mac else { return nil }
        let control = LMKRefreshControl(style: style)
        control.onRefresh = onRefresh
        scrollView.refreshControl = control
        control.attach(to: scrollView)
        return control
    }

    /// A Command-R key command titled with `strings.refresh`, the Mac idiom's stand-in for the pull.
    public static func makeRefreshKeyCommand(action: Selector, strings: Strings = LMKRefreshControl.strings) -> UIKeyCommand {
        UIKeyCommand(title: strings.refresh, action: action, input: "r", modifierFlags: .command)
    }

    private func attach(to scrollView: UIScrollView) {
        attachedScrollView = scrollView
        contentOffsetObservation = scrollView.observe(\.contentOffset, options: [.new]) { [weak self] scrollView, _ in
            MainActor.assumeIsolated {
                self?.updatePullProgress(scrollView: scrollView, armsRefresh: scrollView.isTracking)
            }
        }
        scrollView.panGestureRecognizer.addTarget(self, action: #selector(handlePan(_:)))
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        if gesture.state == .cancelled {
            passedThreshold = false
            needsRelease = false
        } else if gesture.state == .ended, let attachedScrollView {
            handleEndDragging(scrollView: attachedScrollView)
        }
    }

    /// `.valueChanged` from UIKit: the pull crossed the system's distance and the control is
    /// refreshing without `beginRefreshing()` having run, so the spin starts here.
    /// `handleEndDragging` reports its own trigger itself. Internal so tests can drive it.
    @objc func handleValueChanged() {
        guard !isTriggeringRefresh else { return }
        if !isAnimatingRefresh {
            startSpinning()
        }
        onRefresh?()
    }

    // MARK: - Theme

    /// Applies the theme and instance overrides, then calls `didApplyStyle`.
    public func applyTheme(_ theme: LMKTheme) {
        resolvedStyle = theme.refreshControl.merging(style)
        applyTint()
        setNeedsLayout()
        didApplyStyle?(self)
    }

    private func applyTint() {
        let tint = resolvedStyle.tintColor ?? LMKColor.primary
        ringLayer.strokeColor = tint.resolvedColor(with: traitCollection).cgColor
        tintColor = LMKAnimation.shouldAnimate ? .clear : tint
    }

    // MARK: - Layout

    /// Pauses the ring offscreen and resumes it when the control returns during a refresh.
    override public func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            ringLayer.removeAnimation(forKey: Self.spinKey)
        } else {
            resumeSpinning()
        }
    }

    /// Sizes the ring to fit the control and positions it clear of active folds when possible.
    override public func layoutSubviews() {
        super.layoutSubviews()
        let preferred = resolvedStyle.size ?? traitCollection.lmkTheme.spacing.xxl * 2
        // The control slides under the top bar. Only inset the sides, then avoid any active fold.
        let safe = safeAreaLayoutGuide.layoutFrame
        let area = safe.width > 0 ? CGRect(x: safe.minX, y: bounds.minY, width: safe.width, height: bounds.height) : bounds
        let side = max(0, min(area.width, area.height, preferred))
        ringView.center = lmk_reservedRegions.nearestCenter(to: CGPoint(x: area.midX, y: area.midY), side: side, in: area)
        guard ringView.bounds.width != side else { return }
        ringView.bounds.size = CGSize(width: side, height: side)
        ringLayer.frame = ringView.bounds
        ringLayer.lineWidth = side * Self.strokeWidthRatio
        ringLayer.path = UIBezierPath(
            arcCenter: CGPoint(x: side / 2, y: side / 2),
            radius: side * Self.ringRadiusRatio,
            startAngle: -.pi / 2,
            endAngle: 3 * .pi / 2,
            clockwise: true
        ).cgPath
    }

    @objc private func updateSpinnerVisibility() {
        applyTint()
        if LMKAnimation.shouldAnimate {
            resumeSpinning()
        } else {
            resetRing()
        }
    }

    // MARK: - Pull tracking

    /// Draws the ring from the scroll offset (call from `scrollViewDidScroll` when not installed).
    public func updatePullProgress(scrollView: UIScrollView) {
        updatePullProgress(scrollView: scrollView, armsRefresh: true)
    }

    /// `updatePullProgress(scrollView:)`; `armsRefresh` is false for offsets no finger is driving.
    private func updatePullProgress(scrollView: UIScrollView, armsRefresh: Bool) {
        guard !isRefreshing, !isAnimatingRefresh, !isDismissing else { return }
        if needsRelease, !scrollView.isTracking {
            needsRelease = false
        }
        // A bounce can unwind a visible pull. UIKit also animates the offset when the
        // refresh ends, which must not bring the ring back after it has faded out.
        guard !needsRelease, armsRefresh || !ringView.isHidden else { return }
        let offset = -(scrollView.contentOffset.y + scrollView.adjustedContentInset.top)
        let pull = Self.pullProgress(offset: offset, threshold: pullThreshold)

        if armsRefresh {
            let crossed = pull >= 1
            if crossed, !passedThreshold, resolvedStyle.haptics ?? true {
                LMKHaptics.light()
            }
            passedThreshold = crossed
        }

        let shows = pull > 0 && LMKAnimation.shouldAnimate
        guard shows || !ringView.isHidden else { return }
        ringLayer.strokeEnd = pull
        ringView.isHidden = !shows
    }

    /// Triggers a refresh when the last drag ended past the threshold (call from
    /// `scrollViewDidEndDragging` when not installed). Returns whether it did.
    @discardableResult
    public func handleEndDragging(scrollView: UIScrollView) -> Bool {
        needsRelease = false
        guard !isRefreshing, !isAnimatingRefresh, !isDismissing else { return false }
        let shouldRefresh = passedThreshold
        passedThreshold = false
        if shouldRefresh {
            beginRefreshing()
            isTriggeringRefresh = true
            sendActions(for: .valueChanged)
            isTriggeringRefresh = false
            onRefresh?()
        }
        return shouldRefresh
    }

    // MARK: - Refreshing

    /// Starts the indicator programmatically without calling `onRefresh`.
    override public func beginRefreshing() {
        super.beginRefreshing()
        startSpinning()
    }

    /// Starts the same spinner for programmatic refreshes, releases past the threshold and UIKit.
    private func startSpinning() {
        cancelPendingEndRefresh()
        isAnimatingRefresh = true
        isDismissing = false
        passedThreshold = false
        needsRelease = trackedScrollView?.isTracking ?? false
        spinStartTime = Date()
        ringView.layer.removeAnimation(forKey: "opacity")
        ringView.alpha = 1
        spin()
    }

    /// Dismisses the indicator once its minimum spin duration has elapsed.
    override public func endRefreshing() {
        guard isRefreshing || isAnimatingRefresh, !isDismissing else { return }
        if let startTime = spinStartTime {
            let remaining = minimumSpinDuration - Date().timeIntervalSince(startTime)
            if remaining > 0 {
                guard pendingEndRefresh == nil else { return }
                pendingEndRefresh = Task { [weak self] in
                    try? await Task.sleep(for: .seconds(remaining))
                    guard !Task.isCancelled, let self else { return }
                    pendingEndRefresh = nil
                    performDismiss()
                }
                return
            }
        }
        performDismiss()
    }

    /// Drops a deferred `endRefreshing()` (a new refresh started, or the host went away).
    public func cancelPendingEndRefresh() {
        pendingEndRefresh?.cancel()
        pendingEndRefresh = nil
    }

    private func performDismiss() {
        guard !isDismissing else { return }
        isDismissing = true
        spinStartTime = nil
        let duration = traitCollection.lmkTheme.animation.moderate
        LMKAnimation.fadeOut(ringView, duration: duration) { [weak self] in
            guard let self, isDismissing else { return }
            resetRing()
            ringView.alpha = 1
            isDismissing = false
            isAnimatingRefresh = false
            finishEndRefreshing()
        }
    }

    private func finishEndRefreshing() {
        super.endRefreshing()
    }

    // MARK: - Private

    private var pullThreshold: CGFloat {
        max(1, resolvedStyle.pullThreshold ?? traitCollection.lmkTheme.layout.pullThreshold)
    }

    /// The scroll view whose touches drive the control: the installed one, else the host's.
    private var trackedScrollView: UIScrollView? {
        attachedScrollView ?? superview as? UIScrollView
    }

    private var minimumSpinDuration: TimeInterval {
        max(0, resolvedStyle.minimumSpinDuration ?? Self.defaultMinimumSpinDuration)
    }

    @objc private func resumeSpinning() {
        guard window != nil, isAnimatingRefresh, !isDismissing else { return }
        spin()
    }

    private func spin() {
        guard LMKAnimation.shouldAnimate else { return }
        ringView.isHidden = false
        ringLayer.strokeEnd = 1
        guard ringLayer.animation(forKey: Self.spinKey) == nil else { return }

        // Rotate twice while the tail catches up and falls back. Both ends match at the seam.
        let rotation = CABasicAnimation(keyPath: "transform.rotation.z")
        rotation.fromValue = 0
        rotation.toValue = 4 * Double.pi
        rotation.duration = Self.spinCycle
        rotation.timingFunction = LMKAnimation.Curve.linear.timingFunction

        let tail = CAKeyframeAnimation(keyPath: "strokeStart")
        tail.values = [0, 0.75, 0]
        tail.timingFunctions = [LMKAnimation.Curve.easeInOut.timingFunction, LMKAnimation.Curve.easeInOut.timingFunction]
        tail.duration = Self.spinCycle

        let group = CAAnimationGroup()
        group.animations = [rotation, tail]
        group.duration = Self.spinCycle
        group.repeatCount = .infinity
        ringLayer.add(group, forKey: Self.spinKey)
    }

    private func resetRing() {
        ringLayer.removeAnimation(forKey: Self.spinKey)
        ringLayer.strokeEnd = 0
        ringView.isHidden = true
    }

    /// Pull fraction for a downward `offset` past the top inset, 0...1.
    nonisolated static func pullProgress(offset: CGFloat, threshold: CGFloat) -> CGFloat {
        guard threshold > 0 else { return offset > 0 ? 1 : 0 }
        return min(max(0, offset) / threshold, 1)
    }
}

public nonisolated extension LMKTheme {
    /// App-wide default style for `LMKRefreshControl`.
    var refreshControl: LMKRefreshControl.Style {
        get { self[LMKRefreshControl.Style.self] }
        set { self[LMKRefreshControl.Style.self] = newValue }
    }
}
