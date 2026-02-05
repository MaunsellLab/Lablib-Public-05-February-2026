//
// RFMap.h
// RFMap
//
// Copyright 2004-2026 All rights reserved.
//

#ifndef RFMap_h
#define RFMap_h

#import "RF.h"
#import "RFSummaryController.h"
#import "RFStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>

@interface RFMap:LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    NSTimer                 *displayTimer;
    RFSummaryController     *summaryController;
    NSArray                 *topLevelObjects;
}

- (void)displayPosition:(NSTimer*)theTimer;

@property (readonly, strong) RFMapStimuli *stimuli;

- (IBAction)doFixSettings:(id)sender;
- (IBAction)doStimSettings:(id)sender;
- (IBAction)postPosition:(id)sender;

@end

#endif
