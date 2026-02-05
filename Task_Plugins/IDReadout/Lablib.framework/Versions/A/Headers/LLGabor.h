//
//  LLGabor.h
//
//  Created by John Maunsell on Sat Feb 15 2003.
//  Copyright 2006-2023. All rights reserved.
//

#import <Lablib/LLVisualStimulus.h>

typedef struct {
    float   azimuthDeg;                 // Center of gabor
    float   contrast;                   // Contrast [0:1]
    float   directionDeg;               // Direction
    float   elevationDeg;               // Center of gabor
    float   kdlThetaDeg;                // kdl space (deg)
    float   kdlPhiDeg;                  // kdl space (deg)
    float   radiusDeg;                  // Radius of drawing
    float   sigmaDeg;                   // Gabor standard deviation
    float   spatialFreqCPD;             // Spatial frequency
    long    spatialModulation;          // Spatial Modulation: SINE, SQUARE, TRIANGLE
    float   spatialPhaseDeg;            // Spatial Phase
    float   temporalFreqHz;             // Temporal frequency
    long    temporalModulation;         // Temporal Modulation: kCounterPhase, kDrifting, kRandom
    long    temporalModulationParam;    // Parameter modulated in time
    float   temporalPhaseDeg;           // Temporal Phase
} Gabor;

#define kLLGaborEventDesc\
    {{"float", "azimuthDeg", 1, offsetof(Gabor, azimuthDeg)},\
    {"float", "contrast", 1, offsetof(Gabor, contrast)},\
    {"float", "directionDeg", 1, offsetof(Gabor, directionDeg)},\
    {"float", "elevationDeg", 1, offsetof(Gabor, elevationDeg)},\
    {"float", "kdlThetaDeg", 1, offsetof(Gabor, kdlThetaDeg)},\
    {"float", "kdlPhiDeg", 1, offsetof(Gabor, kdlPhiDeg)},\
    {"float", "radiusDeg", 1, offsetof(Gabor, radiusDeg)},\
    {"float", "sigmaDeg", 1, offsetof(Gabor, sigmaDeg)},\
    {"float", "spatialFreqCPD", 1, offsetof(Gabor, spatialFreqCPD)},\
    {"long", "spatialModulation", 1, offsetof(Gabor, spatialModulation)},\
    {"float", "spatialPhaseDeg", 1, offsetof(Gabor, spatialPhaseDeg)},\
    {"float", "temporalFreqHz", 1, offsetof(Gabor, temporalFreqHz)},\
    {"long", "temporalModulation", 1, offsetof(Gabor, temporalModulation)},\
    {"long", "temporalModulationParam", 1, offsetof(Gabor, temporalModulationParam)},\
    {"float", "temporalPhaseDeg", 1, offsetof(Gabor, temporalPhaseDeg)},\
    {nil}}

@interface LLGabor : LLVisualStimulus {
    Gabor       gabor;
    float       radiusLimitSigma;
@protected
    long        changeFrame;
    Gabor       changeGabor;
    BOOL        needsRestore;
    long        restoreFrame;
    Gabor       restoreGabor;
}

@property Gabor baseGabor;

- (void)abortChange;
- (Gabor *)gaborData NS_RETURNS_INNER_POINTER;
- (instancetype) init NS_UNAVAILABLE;
- (void)loadGabor:(Gabor *)pGabor;
- (void)restore;
- (void)setGaborData:(Gabor)newGabor;
- (void)setPhaseDeg:(float)newPhaseDeg;
- (void)setRadiusLimitSigma:(float)newLimit;
- (void)store;
- (void)syncZeroCrossing:(Gabor *)pData durationFrames:(long)durFrames;

@end

