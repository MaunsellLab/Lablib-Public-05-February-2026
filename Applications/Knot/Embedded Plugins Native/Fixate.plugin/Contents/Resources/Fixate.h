//
//  Fixate.h
//  Fixate
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2004-2023 All rights reserved.
//

#ifndef Fixate_h
#define Fixate_h

#import "FTStimuli.h"
#import "FTStateSystem.h"
#import "FTEyeXYController.h"
#import <Lablib/LLTaskPlugIn.h>
#import <Lablib/LLScheduleController.h>

@interface Fixate : LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    FTEyeXYController       *eyeXYController;                // Eye position display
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
