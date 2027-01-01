#import <Foundation/Foundation.h>

// Horizontal frames shared by the iOS accessory and macOS geometry tests.
static inline NSRange MLKeyboardSlot(NSUInteger width, NSUInteger left, NSUInteger right,
                                    BOOL composing, NSUInteger index) {
    if (width <= left + right + 12) return NSMakeRange(0, 0);
    NSUInteger available = width - left - right - 12;
    NSUInteger span = MIN(available, 810u);
    NSUInteger origin = left + 6 + (available - span) / 2;
    NSUInteger count = composing ? 4 : 9;
    if (index >= count) return NSMakeRange(0, 0);
    NSUInteger start = index * span / count;
    NSUInteger end = (index + 1) * span / count;
    if (composing) {
        NSUInteger close = MIN(44u, span / 6);
        NSUInteger action = MIN(66u, span / 5);
        NSUInteger edges[] = {0, close, close + action, span - action, span};
        start = edges[index];
        end = edges[index + 1];
    }
    return NSMakeRange(origin + start, end - start);
}
