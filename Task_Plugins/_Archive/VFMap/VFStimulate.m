//
//  VFStimulate.m
//  VFMap
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VFStimulate.h" 
#import "VFUtilities.h"

//#define kCameraTriggerBit   0x40
#define kCameraTriggerBit   0xff

@implementation VFStimulate

- (void)stateAction;
{
    [task.dataController digitalOutputBitsOff:kCameraTriggerBit];
    [task.dataController digitalOutputBitsOn:kCameraTriggerBit];
    [task.dataController digitalOutputBitsOff:kCameraTriggerBit];
    [task.stimuli startStimSequence];
}

- (NSString *)name {

    return @"VFStimulate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if (![task.stimuli stimulusOn]) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    return nil;
}


@end
