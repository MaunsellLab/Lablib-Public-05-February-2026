//
//  LLTextUtil.h
//  Lablib
//
//  Created by John Maunsell on Sun Jun 20 2004.
//  Copyright 2004-2023 . All rights reserved.
//

@import AppKit;

@interface LLTextUtil : NSObject {

}

+ (NSString *)capitalize:(NSString *)string prefix:(NSString *)prefix;
+ (int)precisionForValue:(float)value significantDigits:(long)digits;
+ (NSString *)stripPrefixAndDecapitalize:(NSString *)string prefix:(NSString *)prefix;

@end
