//
//  SDSIdleState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSIdleState.h"

@implementation SDSIdleState

- (void)stateAction;
{
    [task.dataController setDataEnabled:@NO];
    [task.dataController stopDevice];
    [task.dataController readDataFromDevices];        // flush data buffers
    [stimTrainDevice outputDigitalEvent:0x0000 withData: 0x0000];
}

- (NSString *)name {

    return @"SDSIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"SDSStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"SDSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
