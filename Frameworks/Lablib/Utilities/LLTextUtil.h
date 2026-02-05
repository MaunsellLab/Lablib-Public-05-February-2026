//
// LLTextUtil.h
// Lablib
//
// Copyright 2004-2026 . All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLTextUtil : NSObject {

}

+ (NSString *)capitalize:(NSString *)string prefix:(NSString *)prefix;
+ (int)precisionForValue:(float)value significantDigits:(long)digits;
+ (NSString *)stripPrefixAndDecapitalize:(NSString *)string prefix:(NSString *)prefix;

@end
