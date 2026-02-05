//
// LLRDKMixture.h
// Subclass of RDK that supports RDKs with specified direction distributions
//
// Copyright 2025-2026. All rights reserved.

#import <Lablib/LLRDK.h>

@interface LLRDKMixture : LLRDK {
    
@private
    long cohStepIndex;                 // index of the current step
    float **cohStepProbs;              // function-step * kNumDegBin p values of direction mixtures
    long numCohSteps;                  // number of function steps
    long *stepFirstFrames;          // array of first frames for steps
    long *stepMinProb;              // minimum probability across directions for steps
    float **stepPDFs;               // function step * kNumDegBin PDF of direction mixtures
    float *stepSpeedsDPS;           // speed for each dot function step
}

@end


