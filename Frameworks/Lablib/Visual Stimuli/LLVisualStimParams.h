//
// LLVisualStimParams.h
// Lablib
// Parameters for visual stim lists
//
// Copyright 2005-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLVisualStimParams : NSObject {

}

@property (nonatomic, assign) long onFrame;
@property (nonatomic, assign) long offFrame;
@property (nonatomic, assign) float azimuthDeg;
@property (nonatomic, assign) float elevationDeg;
@property (nonatomic, assign) float contrast;
@property (nonatomic, assign) float directionDeg;
@property (nonatomic, strong) NSColor *foreColor;
@property (nonatomic, assign) float radiusDeg;
@property (nonatomic, assign) float sigmaDeg;
@property (nonatomic, assign) float spatialPhaseDeg;
@property (nonatomic, assign) float temporalFreqHz;

@end
