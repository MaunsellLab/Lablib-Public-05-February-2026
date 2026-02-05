//
// RFStartState.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFStartState.h"
#import "RFMapUtilityFunctions.h"

@implementation RFStartState

- (void)stateAction {

    long lValue = 0;
    
    putParameterEvents();
    [task.dataDoc putEvent:@"reset" withData:&lValue];
}

- (NSString *)name {

    return @"RFStart";
}

- (LLState *)nextState {

    return [task.stateSystem stateNamed:@"RFIdle"];
}

@end
