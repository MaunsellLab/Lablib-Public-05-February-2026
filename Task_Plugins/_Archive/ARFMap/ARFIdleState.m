//
// ARFIdleState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFIdleState.h"

@implementation ARFIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [stimTrainDevice outputDigitalEvent:0x0000 withData: 0x0000];
}

- (NSString *)name {

    return @"ARFIdle";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"ARFStop"];
    }
	if ([task mode] != kTaskIdle) {
		return [[task stateSystem] stateNamed:@"ARFIntertrial"];
    }
	else {
        return nil;
    }
}

@end
