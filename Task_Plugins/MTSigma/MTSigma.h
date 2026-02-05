//
// MTSigma.h
// MTSigma
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTS.h"
#import "MTSStateSystem.h"
#import "MTSStimuli.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import <Lablib/LLEyeXYController.h>

@interface MTSigma:LLTaskPlugIn {

}

@property (strong) IBOutlet NSTextField *gaborConfigTextField;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property BOOL resetFlag;
@property (strong, readonly) LLEyeWindow *respWindow;
@property Quest *q;
@property (strong) MTSStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;
@property BlockStatus *pBS;         // We need a pointer to make assignments, using task.pBS->*

@end

