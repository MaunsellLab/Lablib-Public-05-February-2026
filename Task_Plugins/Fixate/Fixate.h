//
// Fixate.h
// Fixate
//
// Copyright 2004-2026 All rights reserved.
//

#ifndef Fixate_h
#define Fixate_h

#import "FTStimuli.h"
#import "FTStateSystem.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLEyeXYController.h>

@interface Fixate : LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property (strong) FTStimuli *stimuli;

- (IBAction)doFixSettings:(id)sender;

#ifndef    NoGlobals
extern Fixate   *task;
#endif /* NoGlobals */

@end

#endif /* Fixate_h */
