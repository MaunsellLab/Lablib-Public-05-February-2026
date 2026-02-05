//
// GaborRFMap.h
// GaborRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRF.h"
#import "GRFStateSystem.h"
#import "GRFRoundToStimCycle.h"
#import "GRFStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@class GRFMapStimTable;

@interface GaborRFMap:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (readonly, strong) GRFMapStimTable *mapStimTable0;
@property (readonly, strong) GRFMapStimTable *mapStimTable1;
@property (strong, readonly) LLEyeWindow *respWindow;
@property (strong) GRFStimuli *stimuli;
@property TrialDesc         trial;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

- (void)updateChangeTable;

@end

