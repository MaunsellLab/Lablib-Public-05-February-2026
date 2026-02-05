//
//  DotsRFMap.h
//  DotsRFMap
//
//  Copyright 2006-2023 All rights reserved.
//

#import "DRF.h"
#import "DRFStateSystem.h"
#import "DRFEyeXYController.h"
#import "DRFRoundToStimCycle.h"
#import "DRFStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLDigitalOut.h>

@class DRFMapStimTable;

@interface DotsRFMap:LLTaskPlugIn {

    NSWindowController      *behaviorController;
    NSPoint                 currentEyesUnits[kEyes];
    DRFEyeXYController      *eyeXYController;                // Eye position display
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property BlockStatus blockStatus;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property (readonly, strong) DRFMapStimTable *mapStimTable;
@property BlockStatus *pBS;
@property (strong, readonly) LLEyeWindow *respWindow;
@property (strong) DRFStimuli *stimuli;
@property TrialDesc         trial;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doTaskDotsSettings:(id)sender;


- (void)updateChangeTable;

@end

