//
//  MTNAN.h
//  MTNAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTN.h"
#import "MTNStateSystem.h"
#import "MTNDiagnosticsController.h"
#import "MTNEyeXYController.h"
#import "MTNStateSystem.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@interface MTNAN:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    MTNEyeXYController      *eyeXYController;                // Eye position display
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property BlockStatus blockStatus;
@property (readonly, strong) MTNDiagnosticsController *diagnosticsController;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong, readonly) NSArray *respWindows;
@property Quest *q;
@property (strong) MTNStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;
// We need a pointer to make assignments, using task.pBS->*
@property BlockStatus *pBS;


- (IBAction)doFixSettings:(id)sender;
- (IBAction)doRFGaborSettings:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

@end

