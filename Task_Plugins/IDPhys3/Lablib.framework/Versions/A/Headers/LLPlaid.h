//
//  LLPlaid.h
//
//  Created by John Maunsell on Sat Feb 15 2003.
//  Copyright 2006-2023. All rights reserved.
//

#import <Lablib/LLVisualStimulus.h>

#define kLLPlaidEventDesc \
{{"float", "azimuthDeg", 1, offsetof(Plaid, azimuthDeg)},\
{"float", "elevationDeg", 1, offsetof(Plaid, elevationDeg)},\
{"float", "radiusDeg", 1, offsetof(Plaid, radiusDeg)},\
{"float", "sigmaDeg", 1, offsetof(Plaid, sigmaDeg)},\
{"float", "contrast0", 1, offsetof(Plaid, contrast0)},\
{"float", "contrast1", 1, offsetof(Plaid, contrast1)},\
{"float", "directionDeg0", 1, offsetof(Plaid, directionDeg0)},\
{"float", "directionDeg1", 1, offsetof(Plaid, directionDeg1)},\
{"float", "kdlThetaDeg0", 1, offsetof(Plaid, kdlThetaDeg0)},\
{"float", "kdlThetaDeg1", 1, offsetof(Plaid, kdlThetaDeg1)},\
{"float", "kdlPhiDeg0", 1, offsetof(Plaid, kdlPhiDeg0)},\
{"float", "kdlPhiDeg1", 1, offsetof(Plaid, kdlPhiDeg1)},\
{"float", "spatialFreqCPD0", 1, offsetof(Plaid, spatialFreqCPD0)},\
{"float", "spatialFreqCPD1", 1, offsetof(Plaid, spatialFreqCPD1)},\
{"long", "spatialModulation0", 1, offsetof(Plaid, spatialModulation0)},\
{"long", "spatialModulation1", 1, offsetof(Plaid, spatialModulation1)},\
{"float", "spatialPhaseDeg0", 1, offsetof(Plaid, spatialPhaseDeg0)},\
{"float", "spatialPhaseDeg1", 1, offsetof(Plaid, spatialPhaseDeg1)},\
{"float", "temporalFreqHz0", 1, offsetof(Plaid, temporalFreqHz0)},\
{"float", "temporalFreqHz1", 1, offsetof(Plaid, temporalFreqHz1)},\
{"long", "temporalModulation0", 1, offsetof(Plaid, temporalModulation0)},\
{"long", "temporalModulation1", 1, offsetof(Plaid, temporalModulation1)},\
{"long", "temporalModulationParam0", 1, offsetof(Plaid, temporalModulationParam0)},\
{"long", "temporalModulationParam1", 1, offsetof(Plaid, temporalModulationParam1)},\
{"float", "temporalPhaseDeg0", 1, offsetof(Plaid, temporalPhaseDeg0)},\
{"float", "temporalPhaseDeg1", 1, offsetof(Plaid, temporalPhaseDeg1)},\
{nil}}

typedef struct {
    float   contrast;                   // Contrast [0:1]
    float   directionDeg;               // Direction
    float   kdlThetaDeg;                // kdl space (deg)
    float   kdlPhiDeg;                  // kdl space (deg)
    float   spatialFreqCPD;             // Spatial frequency
    long    spatialModulation;          // Spatial Modulation: SINE, SQUARE, TRIANGLE
    float   spatialPhaseDeg;            // Spatial Phase
    float   temporalFreqHz;             // Temporal frequency
    long    temporalModulation;         // Temporal Modulation: COUNTERPHASE, DRIFTING
    long    temporalModulationParam;    // Parameter modulated in time
    float   temporalPhaseDeg;           // Temporal Phase
} Grating;

typedef struct {
    float azimuthDeg;               // Center of plaid
    float elevationDeg;             // Center of plaid
    float radiusDeg;                // Radius of drawing
    float sigmaDeg;                 // standard deviation
    float contrast0;                // Contrast [0:1]
    float contrast1;                // Contrast [0:1]
    float directionDeg0;            // Direction
    float directionDeg1;            // Direction
    float kdlThetaDeg0;             // kdl space (deg)
    float kdlThetaDeg1;             // kdl space (deg)
    float kdlPhiDeg0;               // kdl space (deg)
    float kdlPhiDeg1;               // kdl space (deg)
    float radiusLimitSigma;         // max radius in sigmas
    float spatialFreqCPD0;          // Spatial frequency
    float spatialFreqCPD1;          // Spatial frequency
    long  spatialModulation0;       // Spatial Modulation: SINE, SQUARE, TRIANGLE
    long  spatialModulation1;       // Spatial Modulation: SINE, SQUARE, TRIANGLE
    float spatialPhaseDeg0;         // Spatial Phase
    float spatialPhaseDeg1;         // Spatial Phase
    float temporalFreqHz0;          // Temporal frequency
    float temporalFreqHz1;          // Temporal frequency
    long  temporalModulation0;      // Temporal Modulation: COUNTERPHASE, DRIFTING
    long  temporalModulation1;      // Temporal Modulation: COUNTERPHASE, DRIFTING
    long  temporalModulationParam0; // Parameter modulated in time
    long  temporalModulationParam1; // Parameter modulated in time
    float temporalPhaseDeg0;        // Temporal Phase
    float temporalPhaseDeg1;        // Temporal Phase
} Plaid;

@interface LLPlaid : LLVisualStimulus {
    BOOL    achromatic;                            // Achromatic grating
    Plaid   basePlaid;
    Plaid   plaid;
    float   radiusLimitSigma;
}

- (instancetype) init NS_UNAVAILABLE;
- (void)loadPlaid:(Plaid *)pPlaid;
- (Plaid *)plaidData NS_RETURNS_INNER_POINTER;
- (void)restore;
- (void)restore:(long)gratingNum;
- (void)setPlaidData:(Plaid)newPlaid;
- (void)setRadiusLimitSigma:(float)newLimit;
- (void)store;
- (void)store:(long)gratingNum;

@end

