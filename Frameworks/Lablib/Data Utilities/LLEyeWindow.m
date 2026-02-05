//
// LLEyeWindow.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLEyeWindow.h>
#import <Lablib/LLBinocCalibrator.h>

#define kLineWidthDeg        0.02

@implementation LLEyeWindow

- (instancetype)initWithCalibrator:(LLBinocCalibrator *)theCalibrator;
{
    if ((self = [super init]) != nil) {
        _color = [NSColor blueColor];
        _shape = kSquareWindow;
        _lineWidth = kLineWidthDeg * 4;
        _calibrator = theCalibrator;
        _fillMode = kFillWhenIn;
    }
    [self update];
    return self;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _color = [NSColor blueColor];
        _shape = kSquareWindow;
        _lineWidth = kLineWidthDeg * 4;
        _calibrator = nil;
    }
    [self update];
    return self;
}

- (BOOL)inWindowDeg:(NSPoint)pointDeg;
{
    if (_shape == kSquareWindow) {
        return NSPointInRect(pointDeg, _rectDeg);
    }
    else {
        float deltaX = pointDeg.x - _azimuthDeg;
        float deltaY = pointDeg.y - _elevationDeg;
        return sqrt(deltaX * deltaX + deltaY * deltaY) < _radiusDeg;
    }
}

- (void)setAzimuthDeg:(float)azimuth;
{
    _azimuthDeg = azimuth;
    [self update];
}

- (void)setAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
{
    _azimuthDeg = newAzimuthDeg;
    _elevationDeg = newElevationDeg;
    [self update];
}

- (void)setElevationDeg:(float)newElevationDeg;
{
    _elevationDeg = newElevationDeg;
    [self update];
}

-(void)setIndex:(long)newIndex;
{
    _index = _data.index = newIndex;
}

- (void)setRadiusDeg:(float)newRadius;
{
    _radiusDeg = newRadius;
    _rectDeg.size.height = _rectDeg.size.width = 2 * _radiusDeg;
    [self update];
}

-(void)setShape:(long)newShape;
{
    _shape = _data.shape = newShape;
}

- (void)update;
{
    _rectDeg.origin.x = _azimuthDeg - _radiusDeg;
    _rectDeg.origin.y = _elevationDeg - _radiusDeg;

    // update data struct
    _data.shape = _shape;
    _data.index = _index;
    _data.windowDeg = _rectDeg;
    if (_calibrator != nil) {
        _data.windowUnits = [_calibrator unitRectFromDegRect:_rectDeg];
    }
    // make bezier path for drawing
    if (_shape == kCircularWindow) {
        _bezierPath = [NSBezierPath bezierPathWithOvalInRect:_rectDeg];
    }
    else {
        _bezierPath = [NSBezierPath bezierPathWithRect:_rectDeg];
    }
    _bezierPath.lineWidth = _lineWidth;
}

@end
