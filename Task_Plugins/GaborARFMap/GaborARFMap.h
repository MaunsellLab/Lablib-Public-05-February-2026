//
// GaborARFMap.h
// GaborARFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARF.h"
#import "GARFStateSystem.h"
#import "GARFRoundToStimCycle.h"
#import "GARFStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>
#import "GARFMatlabController.h"

@class GARFMapStimTable;

@interface GaborARFMap:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
    GARFMatlabController      *matlabController;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (readonly, strong) GARFMapStimTable *mapStimTable0;
@property (readonly, strong) GARFMapStimTable *mapStimTable1;
@property (strong, readonly) LLEyeWindow *respWindow;
@property (strong) GARFStimuli *stimuli;
@property TrialDesc         trial;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doTaskGaborSettings:(id)sender;

- (void)updateChangeTable;

@end

