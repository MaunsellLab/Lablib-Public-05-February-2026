//
// MemorySaccade.h
// MemorySaccade
//
// Copyright 2006-2024. All rights reserved.
//

#import "MS.h"
#import "MSStimuli.h"
#import "MSStateSystem.h"
#import "MSMatlabController.h"

@interface MemorySaccade:LLTaskPlugIn {

    NSWindowController      *signalController;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    MSMatlabController      *matlabController;
}

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doGoalSettings:(id)sender;
- (IBAction)doReset:(id)sender;

@property (readonly, strong) LLDigitalOut *digitalOut;
//@property (readonly, assign) short keyCode;
@property (readonly, assign) BlockStatus *pBS;
@property (readonly, assign) TrialDesc *pT;
@property (assign) BOOL resetFlag;
@property (strong, readonly) LLEyeWindow *respWindow;
@property (readonly, strong) MSStimuli *stimuli;
@property (assign) long trialCounter;

@end
