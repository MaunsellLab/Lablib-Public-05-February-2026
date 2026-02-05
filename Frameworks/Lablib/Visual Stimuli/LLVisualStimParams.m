//
// LLVisualStimParams.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLVisualStimParams.h>

@implementation LLVisualStimParams

// Initialize with all values set to NaN so they will be ignored if not set

- (id)init;
{
    if ((self = [super init]) != nil) {
        _onFrame = -1;
        _offFrame = -1;
        _azimuthDeg = NAN;
        _elevationDeg = NAN;
        _contrast = NAN;
        _directionDeg = NAN;
        _foreColor = nil;
        _radiusDeg = NAN;
        _sigmaDeg = NAN;
        _spatialPhaseDeg = NAN;
        _temporalFreqHz = NAN;
    }
    return self;
}

@end
