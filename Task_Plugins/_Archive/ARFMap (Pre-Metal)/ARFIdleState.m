//
//  ARFIdleState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFIdleState.h"

@implementation ARFIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:@NO];
    [task.dataController stopDevice];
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
