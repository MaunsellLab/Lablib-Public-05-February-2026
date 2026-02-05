//
// PlaidRFMap.h
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFStimuli.h"

@interface PlaidRFMap:LLTaskPlugIn {

    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property (readonly, strong) NSArray *observerKeyArray;
@property (readonly, strong) PRFStimuli *stimuli;
@property (readonly, strong) LLDigitalOut *digitalOut;
@property BlockStatus blockStatus;
@property BOOL resetFlag;
@property long trialCounter;

- (IBAction)doPlaidSettings:(id)sender;

#ifndef    NoGlobals
extern PlaidRFMap            *task;
#endif /* NoGlobals */

@end

