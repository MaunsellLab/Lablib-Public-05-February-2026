//
// MTND.h
// MTND
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTD.h"
#import "MTDStateSystem.h"
#import "MTDStateSystem.h"
#import "Quest.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import <Lablib/LLEyeXYController.h>

@interface MTND:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    LLEyeXYController      *eyeXYController;                // Eye position display
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property BlockStatus blockStatus;
@property (strong) IBOutlet NSTextField *gaborConfigTextField;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property BOOL resetFlag;
@property (strong, readonly) LLEyeWindow *respWindow;
@property Quest *q;
@property (strong) MTDStimuli *stimuli;
@property TrialDesc trial;
@property long trialCounter;
@property BlockStatus *pBS;     // We need a pointer to make assignments, using task.pBS->*

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doRFGaborSettings:(id)sender;
- (IBAction)doShowOffsets:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

@end
