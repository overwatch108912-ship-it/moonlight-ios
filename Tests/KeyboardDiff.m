#import "../Limelight/Input/KeyboardSlots.h"
#import "../Limelight/Input/KeyboardDiff.h"
#include <assert.h>

int main(void) {
    @autoreleasepool {
        for (NSNumber *width in @[@320,@375,@390,@430,@568,@667,@812,@844,@852,@932,@1024,@1366]) {
            for (NSUInteger side = 0; side < 4; side++) {
                NSUInteger w = width.unsignedIntegerValue;
                NSUInteger inset = w > 500 ? 62 : 0;
                NSUInteger left = (side & 1) ? inset : 0, right = (side & 2) ? inset : 0;
                for (int mode = 0; mode < 2; mode++) {
                    NSUInteger previous = left;
                    for (NSUInteger i = 0; i < (mode ? 4 : 9); i++) {
                        NSRange slot = MLKeyboardSlot(w, left, right, mode, i);
                        assert(slot.location >= previous && NSMaxRange(slot) <= w - right);
                        assert(slot.length >= (mode && i == 2 ? 100 : 34));
                        previous = NSMaxRange(slot);
                    }
                }
            }
        }
        NSLog(@"Passed 96 layout cases");
        NSData *data = [NSData dataWithContentsOfFile:@"Tests/edits.json"];
        NSArray *cases = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
        assert(cases.count > 0);
        for (NSArray *row in cases) {
            NSUInteger deletes = 0;
            NSString *suffix = keyboardReplacement(row[0], row[1], &deletes);
            if (deletes != [row[2] unsignedIntegerValue] || ![suffix isEqualToString:row[3]]) {
                NSLog(@"Failed %@ -> %lu %@", row, (unsigned long)deletes, suffix);
                return 1;
            }
        }
        assert(isHangul(@"ㅎ하한하"));
        assert(!isHangul(@"nihao"));
        assert(!isHangul(@""));
        assert(keyboardBoundary(@"한글 ", NO));
        assert(keyboardBoundary(@"hello!", NO));
        assert(!keyboardBoundary(@"한글 ", YES));
        assert(!keyboardBoundary(@"한", NO));
        HAYESDraft *draft = [HAYESDraft new];
        for (NSArray *updates in @[@[@"1",@"12",@"123",@"1234",@"12345",@"123456"],
                                   @[@"ㅇ",@"아",@"안",@"안ㄴ",@"안녕",@"안녕하세요",@"안녕하세요"],
                                   @[@"하",@"한",@"하"], @[@"abc ",@"abc 한글 123"], @[@"0",@"00"]]) {
            for (NSString *update in updates) draft.text = update;
            assert([[draft takeText] isEqualToString:updates.lastObject]);
            assert([draft takeText].length == 0);
        }
        NSLog(@"Passed 5 draft sequences including duplicate submit");
        NSLog(@"Passed %lu edits and 7 checks", (unsigned long)cases.count);
    }
    return 0;
}
