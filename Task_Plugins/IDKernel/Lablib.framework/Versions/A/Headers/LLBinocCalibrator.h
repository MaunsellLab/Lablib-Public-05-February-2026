//
//  LLBinocCalibrator.h
//  Lablib
//
//  Created by John Maunsell 
//  Copyright 2012-2023 All rights reserved.
//

#import <Lablib/LLEyeCalibrator.h>

#ifndef kEyes
typedef NS_ENUM(unsigned int, WhichEye) {kLeftEye = 0, kRightEye};
#define kEyes   (kRightEye + 1)
#endif

#define kLLEyeCalibratorOffsets         4

@interface LLBinocCalibrator : NSWindowController {

    LLEyeCalibrator         *calibrators[kEyes];
    NSAffineTransformStruct currentCalibration;                // calibration with offset
    LLEyeCalibrationData    data;
    NSAffineTransformStruct offsetCalibration;
    BOOL                    positionDone[kLLEyeCalibratorOffsets];
    long                    positionsDone;
}

@property (readonly) NSAffineTransformStruct calibration;
@property (readonly) LLEyeCalibrationData *calibrationData;
@property float calibrationOffsetDeg;
@property (readonly) NSPoint calibrationOffsetPointDeg;
@property (readonly) long offsetIndex;

- (NSAffineTransformStruct)calibrationForEye:(long)eyeIndex; 
- (LLEyeCalibrationData *)calibrationDataForEye:(long)eyeIndex NS_RETURNS_INNER_POINTER;
- (LLEyeCalibrator *)calibratorForEye:(long)eyeIndex;
- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint;
- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint forEye:(long)eyeIndex;
- (instancetype)initWithKeyPrefix:(NSString *)prefix;
- (void)loadOffsets;
- (long)nextCalibrationPosition;
- (long)nextCalibrationPosition:(long)offsetIndex;
- (NSPoint)offsetDeg;
- (void)setFixAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint;
- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint forEye:(long)eyeIndex;
- (NSRect)unitRectFromDegRect:(NSRect)rectDeg;
- (NSRect)unitRectFromDegRect:(NSRect)degRect forEye:(long)eyeIndex;
- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow;
- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow forEye:(long)eyeIndex;
- (NSSize)unitSizeFromDegSize:(NSSize)sizeDeg;
- (void)updateCalibration:(NSPoint)pointDeg;
- (void)updateCalibration:(NSPoint)pointDeg forEye:(long)eyeIndex;
- (void)updateLeftCalibration:(NSPoint)pointLDeg rightCalibration:(NSPoint)pointRDeg;

- (IBAction)changeToDefaults:(id)sender;
- (IBAction)parametersChanged:(id)sender;

@end
