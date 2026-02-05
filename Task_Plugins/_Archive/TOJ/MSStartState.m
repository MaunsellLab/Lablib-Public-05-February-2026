//
//  MSStartState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSStartState.h"
#import "UtilityFunctions.h"

@implementation MSStartState

- (void)stateAction {

	long lValue = 0;
	
	announceEvents();
    [[task dataDoc] putEvent:@"reset" withData:&lValue];
	[[task dataDoc] putEvent:@"stimDesc" withData:&stimDesc]; 
	[[task dataDoc] putEvent:@"blockDesc" withData:&blockDesc];


}

- (NSString *)name {

    return @"Start";
}

- (LLState *)nextState {

	return [[task stateSystem] stateNamed:@"Idle"];
}

@end
