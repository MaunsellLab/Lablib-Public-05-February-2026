//
// IDReadout.h
// IDReadout
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDR.h"
#import "IDRStateSystem.h"
#import "IDRStimuli.h"
#import "IDRCohViolations.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@class IDRLocBias;

@interface IDReadout:LLTaskPlugIn {
}

@property (readonly, strong) IDRCohViolations *decViolations;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (readonly, strong) IDRCohViolations *incViolations;
@property (strong) IDRLocBias *locBias;
@property BlockStatus *pBS;                                 // We need a pointer to make assignments, using IDRTask.pBS->*
@property (strong, readonly) NSArray<LLEyeWindow *> *respWindows;
@property BOOL resetFlag;
@property (strong) IDRStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;

@end

