//
//  LLSynthBinocSaccade.h
//  Lablib
//
//  Created by John Maunsell on 2012
//  Copyright 2012-2023. All rights reserved.
//

@import AppKit;

#ifndef kEyes
typedef NS_ENUM(unsigned int, WhichEye) {kLeftEye, kRightEye};
#define kEyes   (kRightEye + 1)
#endif


@interface LLSynthBinocSaccade : NSObject {

@protected

    NSSize  accelPerSample[kEyes];
    long    accelSteps[kEyes];
    NSPoint    currentPosition[kEyes];
    long     decelSteps[kEyes];
    NSSize    stepSize[kEyes];
}

@property (readonly) BOOL done;
- (instancetype)initFrom:(NSPoint *)currentDeg degToUnits:(NSAffineTransform **)degToUnits samplePerMS:(long)AIPeriodMS;
- (instancetype)initFrom:(NSPoint *)currentDeg to:(NSPoint)targetDeg degToUnits:(NSAffineTransform **)degToUnits
                                samplePerMS:(long)AIPeriodMS;
- (void)initParametersFrom:(NSPoint *)currentDeg to:(NSPoint)targetDeg degToUnits:(NSAffineTransform **)degToUnits
               samplePerMS:(long)AIPeriodMS;
- (void)nextPositions:(NSPoint *)positions;

@end
