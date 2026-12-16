#import "LMKUIKitRegions.h"

NSArray<NSValue *> *LMKReservedRegionFrames(UIView *view, BOOL divisions) {
    // Xcode 27.0 and 27.1 both ship Swift 6.4. Only the latter has reserved regions,
    // and its Catalyst headers still target 27.0.
#if !TARGET_OS_MACCATALYST && __IPHONE_OS_VERSION_MAX_ALLOWED >= 270100
    if (@available(iOS 27.1, *)) {
        UIViewReservedRegionKind *kind = divisions ? UIViewReservedRegionKind.divisionRegionKind : UIViewReservedRegionKind.occlusionRegionKind;
        NSArray<UIViewReservedRegion *> *regions = [view reservedRegionsOfKind:kind];
        NSMutableArray<NSValue *> *frames = [NSMutableArray arrayWithCapacity:regions.count];
        for (UIViewReservedRegion *region in regions) {
            [frames addObject:[NSValue valueWithCGRect:region.frame]];
        }
        return frames;
    }
#endif
    return @[];
}
