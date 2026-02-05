//
// MTNC.h
// MTNC
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTO.h"
#import "MTOStateSystem.h"
#import "MTODiagnosticsController.h"
#import "MTOStateSystem.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import <Lablib/LLEyeXYController.h>

@interface MTNC:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    LLEyeXYController       *eyeXYController;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property BlockStatus blockStatus;
@property (readonly, strong) MTODiagnosticsController *diagnosticsController;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong, readonly) NSArray *respWindows;
@property Quest *q;
@property (strong) MTOStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;
// We need a pointer to make assignments, using task.pBS->*
@property BlockStatus *pBS;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doRFGaborSettings:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

@end

