//
// IDMLocBias.m
//
// Copyright 2006-2026 All rights reserved.
//
// The bias can either be computed based on evenly weighted trials since the last reset, or else on trials exponentially
// weighted toward most recent trial. The approach is detemined by the tau, which set the exponential, or forces
// even weighting when.

#import "IDMLocBias.h"

float correctSum[kNumSides];       // fraction correct on each side
float trialWeightSum[kNumSides];    // summed trial weight

@interface IDMLocBias()

@end

@implementation IDMLocBias

- (DotsSide)biasCorrectedRandomSide;
{
    DotsSide side;
    
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kIDMCorrectBiasKey]) {
        side = rand() % kNumSides;
    }
    else {
        float RFBias = [self RFBias];
        if (RFBias == 0) {
            side = kRFDots;
        }
        else if (RFBias == FLT_MAX) {
            side = kOppDots;
        }
        else {
            float sqrtBias = sqrt(RFBias);
            long numRF = 10000.0 * sqrtBias;
            long numOpp = 10000.0 / sqrtBias;
            side = (rand() % (numRF + numOpp)) > numOpp;
        }
    }
    return side;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        [self reset];
    }
    return self;
}

- (void)processEOT:(long)eotCode sideIndex:(long)sIndex;
{
    if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
        float biasPersist = [[NSUserDefaults standardUserDefaults] floatForKey:kIDMBiasPersistKey];
        float factor = biasPersist;
        correctSum[sIndex] = correctSum[sIndex] * factor + ((eotCode == kEOTCorrect) ? 1.0 : 0.0);
        trialWeightSum[sIndex] = trialWeightSum[sIndex] * factor + 1.0;
    }
}

- (void)reset;
{
    correctSum[kRFDots] = correctSum[kOppDots] = trialWeightSum[kRFDots] = trialWeightSum[kOppDots] = 0;
}

// Return bias for selecting the RF as ratio of proportion correct on two sides [0:inf]
- (float)RFBias;
{
    float RFBias;
    if (trialWeightSum[kRFDots] == 0 || trialWeightSum[kOppDots] == 0) {
        RFBias = 1.0;
    }
    else if (correctSum[kOppDots] == 0) {
        RFBias = FLT_MAX;
    }
    else {
        RFBias = (correctSum[kRFDots] / trialWeightSum[kRFDots]) / (correctSum[kOppDots] / trialWeightSum[kOppDots]);
    }
    return RFBias;
}
@end

