//
// MTOGaborTransformer.m
//
// Copyright 2019-2026. All rights reserved.
//

@import AppKit;
#import "MTO.h"
#import "MTOGaborTransformer.h"
#import <Lablib/LLMathUtil.h>

@implementation MTOGaborTransformer

// Convert the separation in sigma back to angular separation
- (id)reverseTransformedValue:(id)value;
{
    float aziDeg = [task.defaults floatForKey:kMTORFAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTORFElevationDegKey];
    float radiusDeg = sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sigmaDeg = [task.defaults floatForKey:@"MTOGaborSigmaDeg"];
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
    float aziDeg = [task.defaults floatForKey:kMTORFAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTORFElevationDegKey];
    float rotRad = [task.defaults floatForKey:kMTOGaborSepDegKey] * kRadiansPerDeg;
    float sigmaDeg = [task.defaults floatForKey:@"MTOGaborSigmaDeg"];
    float radiusDeg = sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sepDeg = 2.0 * radiusDeg * sin(rotRad / 2.0);
    float sepSigma = sepDeg / sigmaDeg;
    return [NSNumber numberWithFloat:sepSigma];
}
@end
