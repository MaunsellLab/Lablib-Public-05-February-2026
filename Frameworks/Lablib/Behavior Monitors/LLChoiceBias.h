//
// LLChoiceBias.h
// Lablib
//
// Monitoring two-alternative choices
//
// Copyright 2023-2026 All rights reserved.

#ifndef LLChoiceBias_h
#define LLChoiceBias_h

#import <AppKit/AppKit.h>

#define kBiasBufferLength   50
#define kNumTypes       2

@interface LLChoiceBias : NSObject {
    long    choiceHistory[kBiasBufferLength];           // record of recent choices
    long    numTrials;                              // number of stims and choices recorded
    long    stimHistory[kBiasBufferLength];             // record of recent stimulus types
}

@property (readonly) float bias;
@property (readonly) float multiplier;

- (void)addChoice:(short)choice forStim:(short)stim withBiasFactor:(float)factor;

@end

#endif /* LLChoiceBias_h */
