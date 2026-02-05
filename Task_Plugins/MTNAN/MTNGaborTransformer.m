//
//  MTNGaborTransformer.m
//
//  Created by John Maunsell on 10/05/22.
//  Copyright 2019-2022. All rights reserved.
//

@import AppKit;
#import "MTN.h"
#import "MTNGaborTransformer.h"
#import <Lablib/LLMathUtil.h>

@implementation MTNGaborTransformer

// Convert the separation in sigma back to angular separation
- (id)reverseTransformedValue:(id)value;
{
    NSUserDefaults *defaults  = [NSUserDefaults standardUserDefaults];
    float aziDeg = [defaults floatForKey:kMTNRFAzimuthDegKey];
    float eleDeg = [defaults floatForKey:kMTNRFElevationDegKey];
    float radiusDeg = sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sigmaDeg = [defaults floatForKey:@"MTNGaborSigmaDeg"];
    float sepDeg = [value floatValue] * sigmaDeg;
    float rotRad = asin(sepDeg / (2.0 * radiusDeg)) * 2.0;

    return [NSNumber numberWithFloat:rotRad / kRadiansPerDeg];
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

// Conver the angular separation to separation in units of sigma
- (id)transformedValue:(id)value;
{
    NSUserDefaults *defaults  = [NSUserDefaults standardUserDefaults];
    float aziDeg = [defaults floatForKey:kMTNRFAzimuthDegKey];
    float eleDeg = [defaults floatForKey:kMTNRFElevationDegKey];
    float rotRad = [defaults floatForKey:kMTNGaborSepDegKey] * kRadiansPerDeg;
    float sigmaDeg = [defaults floatForKey:@"MTNGaborSigmaDeg"];
    float radiusDeg = sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sepDeg = 2.0 * radiusDeg * sin(rotRad / 2.0);
    float sepSigma = sepDeg / sigmaDeg;
    return [NSNumber numberWithFloat:sepSigma];
}
@end
