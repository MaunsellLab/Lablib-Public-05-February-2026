//
// LLSynthSaccade.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLEyeCalibrator.h>

@interface LLSynthSaccade : NSObject {

@protected

    long    accelSteps;
    NSPoint    currentPosition;
    long     decelSteps;
    double    dirRad;
    double    magnitudeUnits;
    double    samplesPerS;
    double    unitsPerDeg;
    double    xMagEye;
    double    xStepAccelPerSample;
    double    xStepSize;
    double    yMagEye;
    double    yStepAccelPerSample;
    double    yStepSize;
}

@property (readonly) BOOL done;
@property (readonly) NSPoint nextPosition;

- (instancetype)initFrom:(NSPoint)current samplePerMS:(long)samplePer unitsPerDeg:(float)calibration;
- (instancetype)initFrom:(NSPoint)current to:(NSPoint)target samplePerMS:(long)samplePer 
                    unitsPerDeg:(float)calibration;
- (void)initParameters;

@end
