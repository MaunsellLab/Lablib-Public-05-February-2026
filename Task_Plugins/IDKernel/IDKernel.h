//
// IDKernel.h
// IDKernel
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDK.h"
#import "IDKStateSystem.h"
#import "IDKStimuli.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
@class IDKLocBias;

@interface IDKernel:LLTaskPlugIn {
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) IDKLocBias *locBias;
@property BlockStatus *pBS;                                 // We need a pointer to make assignments, using IDKTask.pBS->*
@property (strong, readonly) NSArray<LLEyeWindow *> *respWindows;
@property BOOL resetFlag;
@property (strong) IDKStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;

@end

