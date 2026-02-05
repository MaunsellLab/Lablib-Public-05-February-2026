//
// MTDGaborBackTransformer.m
//
// Copyright 2019-2026. All rights reserved.
//

@import AppKit;
#import "MTD.h"
#import "MTDGaborBackTransformer.h"
#import <Lablib/LLMathUtil.h>

@implementation MTDGaborBackTransformer

// Convert the separation in degrees back to angular separation
- (id)reverseTransformedValue:(id)value;
{
    float sigmaDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTDGaborSigmaDegKey];
    return [NSNumber numberWithFloat:[value floatValue] / sigmaDeg];
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

// Convert from Gabor sigmas to degrees
- (id)transformedValue:(id)value;
{
    float sigmaDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTDGaborSigmaDegKey];
    return [NSNumber numberWithFloat:[value floatValue] * sigmaDeg];
}
@end
