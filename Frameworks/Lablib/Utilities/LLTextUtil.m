//
// LLTextUtil.m
// Lablib
//
// Copyright 2004-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import "math.h"
#import <Lablib/LLTextUtil.h>

@implementation LLTextUtil

+ (NSString *)capitalize:(NSString *)string prefix:(NSString *)prefix;
{
    if (prefix == nil) {
        return string;
    }
    return [NSString stringWithFormat:@"%@%@%@", prefix,
            [string substringWithRange:NSMakeRange(0, 1)].uppercaseString,
            [string substringFromIndex:1]];
}

+ (int)precisionForValue:(float)value significantDigits:(long)digits {

    long log10Rounded;
    
    if (value == 0) {
        return (int)digits - 1;
    }
    log10Rounded = log10(fabs(value));
    if (abs(value < 1.0)) {
        log10Rounded--;
    }
    return (int)MAX(0, digits - log10Rounded - 1);
}

+ (NSString *)stripPrefixAndDecapitalize:(NSString *)string prefix:(NSString *)prefix;
{
    return [NSString stringWithFormat:@"%@%@", 
            [string substringWithRange:NSMakeRange(prefix.length, 1)].lowercaseString,
            [string substringFromIndex:(prefix.length + 1)]];
}

@end
