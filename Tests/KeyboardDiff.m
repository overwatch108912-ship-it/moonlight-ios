#import "../Limelight/Input/KeyboardDiff.h"
#include <assert.h>

int main(void) {
    @autoreleasepool {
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
