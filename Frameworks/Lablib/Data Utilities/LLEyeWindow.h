//
// LLEyeWindow.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLDrawable.h>
#import <Lablib/LLStandardDataEvents.h>
@class LLBinocCalibrator;

typedef NS_ENUM(short, EyeWindowShape) {kCircularWindow, kSquareWindow};
typedef NS_ENUM(short, EyeWindowFillMode) {kFillWhenIn, kFillAlways, kFillNever};

@interface LLEyeWindow:NSObject {

}

@property (nonatomic) float azimuthDeg;
@property (strong) NSBezierPath *bezierPath;
@property (strong) LLBinocCalibrator *calibrator;
@property (copy) NSColor *color;
@property EyeWindowData data;
@property (nonatomic) float elevationDeg;
@property short fillMode;
@property (nonatomic) long index;
@property (nonatomic) float radiusDeg;
@property (readonly) NSRect rectDeg;
@property (nonatomic) long shape;
@property CGFloat lineWidth;

- (instancetype)initWithCalibrator:(LLBinocCalibrator *)theCalibrator;
- (BOOL)inWindowDeg:(NSPoint)pointDeg;
- (void)setAzimuthDeg:(float)azimuth elevationDeg:(float)elevation;

@end
