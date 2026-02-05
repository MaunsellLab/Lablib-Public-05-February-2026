//
//  PDSample.m
//  PrefrontalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDSampleState.h" 
#import "PDUtilities.h"

@implementation PDSampleState

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kSampleStim)];
}

- (NSString *)name {

    return @"PDSample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"PDPostSample"];
	}
	if ([[task defaults] boolForKey:PDFixateKey]) {
        if (![PDUtilities inWindow:fixWindow]) {
            isSaccadeEarly = YES;
            NSLog(@"isSaccadeEarly = YES");
            return [[task stateSystem] stateNamed:@"PDSaccade"];
//            eotCode = kEOTBroke;
//            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kBreak;
        return [[task stateSystem] stateNamed:@"PDEndtrial"];
    }
    return nil;
}


@end
