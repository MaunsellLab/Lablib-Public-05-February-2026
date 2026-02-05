//
// LLDotProbDist.m
// Lablib
//
// Copyright 2026-2026 All rights reserved.
//

#import <Lablib/LLDotProbDist.h>
#import <Lablib/LLDotFuncStep.h>

@interface LLDotProbDist()
@end

@implementation LLDotProbDist
{
}

+ (float *)probDistCohPC:(float)cohPC cohDirDeg:(long)cohDirDeg;
{
    static _Thread_local float probs[kNumDegBins];

    cohDirDeg = MAX(0, MIN(cohDirDeg, kNumDegBins - 1));
    float cohProb = cohPC / 100.0;
    float bkgProb = (1.0 - cohProb) / (kNumDegBins - 1.0);
    for (long index = 0; index < kNumDegBins; index++) {
        probs[index] = (index == cohDirDeg) ? cohProb : bkgProb;
    }
    return probs;
}

@end
