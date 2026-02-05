//
// LLChoiceBias.m
// Lablib
//
// Copyright 2023-2026 All rights reserved.
//

#import <Lablib/LLChoiceBias.h>

#define kMinBiasTrials      5

@interface LLChoiceBias()

@end

@implementation LLChoiceBias

- (void)addChoice:(short)choice forStim:(short)stim withBiasFactor:(float)factor;
{
    NSAssert(choice >= 0 && choice < kNumTypes && stim >= 0 && stim < kNumTypes,
             @"LLChoiceBias:addChoice -- Invalid choice or stimulus");
    choiceHistory[numTrials % kBiasBufferLength] = choice;
    stimHistory[numTrials++ % kBiasBufferLength] = stim;
    
    long numChoices[kNumTypes] = {0, 0};
    long numStim[kNumTypes] = {0, 0};
    for (long t = 0; t < numTrials && t < kBiasBufferLength; t++) {
        numStim[stimHistory[t]]++;
        numChoices[stimHistory[t]] += (choiceHistory[t] == stimHistory[t]) ? 1 : 0;
    }
    if (numStim[0] >= kMinBiasTrials && numStim[1] >= kMinBiasTrials) {
        _bias = (float)numChoices[0] / numStim[0] - (float)numChoices[1] / numStim[1];
        _multiplier = exp(log(factor) * self.bias * ((choice == 0) ? -0.5 : 0.5));
        //        NSLog(@"Stim %d: Frac 0 %.2f, Frac 1 %.2f, Bias %.2f, sqrt(factor) %.2f multiplier %.2f", choice,
        //              (float)numChoices[0] / numStim[0], (float)numChoices[1] / numStim[1], self.bias, sqrt(factor), multiplier);
   }
    else {
        _bias = NAN;
        _multiplier = 1.0;
    }
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        numTrials = 0;
    }
    return self;
}

@end
