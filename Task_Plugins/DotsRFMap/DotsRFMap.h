//
// DotsRFMap.h
// DotsRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRF.h"
#import "DRFStimuli.h"
#import "DRFStateSystem.h"
#import "DRFSpikeController.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@class DRFMapStimTable;

@interface DotsRFMap:LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    LLEyeXYController       *eyeXYController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (readonly, strong) DRFMapStimTable *mapStimTable;
@property BlockStatus *pBS;
@property BOOL resetFlag;
@property (readonly, strong) DRFStimuli *stimuli;
@property TrialDesc trial;

- (IBAction)doFixSettings:(id)sender;

@end

