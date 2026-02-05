//
//  LLVisualStimParams.m
//  Lablib
//
//  Created by John Maunsell on 05/04/2022
//  Copyright 2006-2022. All rights reserved.
//

#import <Lablib/LLVisualStimParams.h>

@implementation LLVisualStimParams

// Initialize with all values set to NaN so they will be ignored if not set

- (id)init;
{
    if ((self = [super init]) != nil) {
        _onFrame = NAN;
        _offFrame = NAN;
        _azimuthDeg = NAN;
        _elevationDeg = NAN;
        _contrast = NAN;
        _directionDeg = NAN;
        _temporalFreqHz = NAN;
    }
    return self;
}

@end
