// Adapted from moonlight-stream/moonlight-ios PR #733 (2a7019a)
#import <Foundation/Foundation.h>

// Returns YES if the string is non-empty and made up only of Hangul syllables and jamo
static BOOL isHangul(NSString* string) {
    if (string.length == 0) {
        return NO;
    }
    for (NSUInteger i = 0; i < string.length; i++) {
        unichar c = [string characterAtIndex:i];
        if (!((c >= 0x1100 && c <= 0x11FF) ||   // Hangul Jamo
              (c >= 0x3130 && c <= 0x318F) ||   // Hangul Compatibility Jamo
              (c >= 0xA960 && c <= 0xA97F) ||   // Hangul Jamo Extended-A
              (c >= 0xAC00 && c <= 0xD7A3) ||   // Hangul Syllables
              (c >= 0xD7B0 && c <= 0xD7FF))) {  // Hangul Jamo Extended-B
            return NO;
        }
    }
    return YES;
}

// Splits a string into user-perceived characters (a Hangul syllable or an emoji is one character)
static NSArray<NSString*>* composedCharacters(NSString* string) {
    NSMutableArray<NSString*>* characters = [[NSMutableArray alloc] init];
    [string enumerateSubstringsInRange:NSMakeRange(0, string.length)
                               options:NSStringEnumerationByComposedCharacterSequences
                            usingBlock:^(NSString* substring, NSRange substringRange, NSRange enclosingRange, BOOL* stop) {
        [characters addObject:substring];
    }];
    return characters;
}

static NSString* keyboardReplacement(NSString* sentKeyboardText, NSString* currentText, NSUInteger* deletes) {
    NSArray<NSString*>* sentCharacters = composedCharacters(sentKeyboardText);
    NSArray<NSString*>* currentCharacters = composedCharacters(currentText);
    NSUInteger commonLength = 0;
    while (commonLength < sentCharacters.count &&
           commonLength < currentCharacters.count &&
           [sentCharacters[commonLength] isEqualToString:currentCharacters[commonLength]]) {
        commonLength++;
    }

    *deletes = sentCharacters.count - commonLength;
    return  [[currentCharacters subarrayWithRange:NSMakeRange(commonLength, currentCharacters.count - commonLength)] componentsJoinedByString:@""];
}

static BOOL keyboardBoundary(NSString* text, BOOL marked) {
    if (marked || !text.length) return NO;
    unichar last = [text characterAtIndex:text.length - 1];
    return text.length >= 256 ||
        [[NSCharacterSet whitespaceAndNewlineCharacterSet] characterIsMember:last] ||
        [[NSCharacterSet punctuationCharacterSet] characterIsMember:last];
}

// A field update replaces the entire local draft. Only an explicit commit consumes it.
@interface HAYESDraft : NSObject
@property(nonatomic, copy) NSString *text;
- (NSString *)takeText;
@end
@implementation HAYESDraft
- (NSString *)takeText {
    NSString *result = self.text.precomposedStringWithCanonicalMapping ?: @"";
    self.text = @"";
    return result;
}
@end
