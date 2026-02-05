//
// LLEyeCalibrator.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLEyeWindow.h>

#define kLLEyeCalibratorOffsets     4
#define kLLFixCalAzimuthDegKey      @"LLFixCalAzimuthDeg"
#define kLLFixCalElevationDegKey    @"LLFixCalElevationDeg"
#define kLLFixCalOffsetDegKey       @"LLFixCalOffsetDeg"
#define kLLFixCorrectFactorKey      @"LLFixCorrectFactor"

typedef struct {
    float                   offsetSizeDeg;                          // size of the total fixation point offset
    NSPoint                 currentOffsetDeg;                       // total offset of the current test position
    NSPoint                 targetDeg[kLLEyeCalibratorOffsets];     // total offset of each target position
    NSPoint                 actualUnits[kLLEyeCalibratorOffsets];   // total offset of running average of positions
    NSAffineTransformStruct calibration;                            // current calibration structure
} LLEyeCalibrationData;

@interface LLEyeCalibrator : NSWindowController {
}

+ (NSBezierPath *)bezierPathForCalibration:(LLEyeCalibrationData)cal;
+ (void)makeMatrixInvertible:(NSAffineTransformStruct *)pCal;

@property (readonly) NSAffineTransformStruct calibration;
@property (readonly) LLEyeCalibrationData *calibrationData;

- (void)computeTransformFromOffsets;
- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint;
- (instancetype)initWithKeyPrefix:(NSString *)theKey;
- (NSString *)keyFor:(NSString *)keyType;
- (void)loadOffsets;
- (void)loadTransforms;
- (void)readDefaults;
- (void)setCalibrationPosition:(long)index;
- (void)setFixAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
- (void)setKeyPrefix:(NSString *)newKey;
- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint;
- (NSRect)unitRectFromDegRect:(NSRect)rectDeg;
- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow;
- (NSSize)unitSizeFromDegSize:(NSSize)sizeDeg;
- (void)updateCalibration:(NSPoint)pointDeg;

- (IBAction)changeToDefaults:(id)sender;
- (IBAction)parametersChanged:(id)sender;

@end
