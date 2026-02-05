//
//  LLEyeXYView.h
//  Lablib
//
//  Created by John Maunsell on Thu May 01 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import <Lablib/LLEyeWindow.h>
#import <Lablib/LLEyeCalibrator.h>
#import <Lablib/LLViewScale.h>

#define kAlphaLevels        8
#define kMaxSamplesDisplay  1000

#ifndef kEyes
typedef NS_ENUM(unsigned int, LLWhichEye) {kLeftEye, kRightEye};
#define kEyes   (kRightEye + 1)
#endif

@interface LLEyeXYView:NSView {

    NSColor         *backgroundColor;
    NSRect          dirtyRectPix;
    NSMutableArray  *drawables;
    BOOL            drawOnlyDirtyRect;
    NSColor         *eyeColor[kEyes];
    NSMutableArray  *eyeWindows;
    NSColor         *gridColor;
    NSMutableArray  *paths;
    NSColor         *pointColors[kEyes][kMaxSamplesDisplay];
    long            sampleCount[kEyes];
    NSLock          *sampleLock;
    NSMutableArray  *sampleRectsDeg[kEyes];
    long            samplesToSave;
    NSRect          theBounds;
}

@property BOOL doDotFade;
@property BOOL doGrid;
@property BOOL doTicks;
@property CGFloat dotSizeDeg;
@property (readonly, copy) NSColor *eyeLColor;
@property (readonly, copy) NSColor *eyeRColor;
@property CGFloat gridDeg;
@property long oneInN;
@property CGFloat tickDeg;

- (void)addDrawable:(id <LLDrawable>)drawable;
- (void)addSample:(NSPoint)samplePointDeg;
- (void)addSample:(NSPoint)samplePointDeg forEye:(long)eyeIndex;
- (void)centerDisplay;
- (void)clearSamples;
- (void)drawPointsInRect:(NSRect)rect forEye:(long)eyeIndex;
- (NSPoint)pixPointFromDegPoint:(NSPoint)eyePointDeg;
- (NSRect)pixRectFromDegRect:(NSRect)eyeRectDeg;
- (void)removeAllDrawables;
- (void)removeDrawable:(id <LLDrawable>)drawable;
- (void)setDoDotFade:(BOOL)state;
- (void)setDrawOnlyDirtyRect:(BOOL)state;
- (void)setEyeColor:(NSColor *)newColor forEye:(long)eyeIndex;
- (void)setSamplesToSave:(long)samples;
- (void)setTickDeg:(CGFloat)spacingDeg;
- (void)updatePointColors;

@end
