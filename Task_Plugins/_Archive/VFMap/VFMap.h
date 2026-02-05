//
//  VFMap.h
//  VFMap
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VF.h"
#import "VFStateSystem.h"
#import <Lablib/LLTaskPlugin.h>
#import <Lablib/LLDigitalOut.h>

@class VFMapStimTable;

@interface VFMap:LLTaskPlugIn {

    NSPoint                 currentEyesUnits[kEyes];
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

@property (readonly, strong) LLDigitalOut *digitalOut;
@property (strong) NSArray *observerKeyArray;
@property (strong) VFStimuli *stimuli;
@property (readonly, strong) VFMapStimTable *mapStimTable;

@end

