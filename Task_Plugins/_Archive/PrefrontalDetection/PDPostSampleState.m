//
//  PDPostSample
//  PrefrontalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "PDPostSampleState.h"
#import "PDUtilities.h"

@implementation PDPostSampleState

- (void)stateAction;
{
    long interstim1MS, jitterPC;
    
	[[task dataDoc] putEvent:@"postSample"];
    
    interstim1MS = [[task defaults] integerForKey:PDInterstim1MSKey];

    jitterPC = [[task defaults] integerForKey:PDInterstim1JitterPCKey];
    if (jitterPC > 0) {
//        interstim1MS *= 1.0 + (rand() % (jitterPC+1)) / 100.0;
        interstim1MS *= 1 + (rand() % 4) * jitterPC / 3 / 100.0;
    }
	expireTime = [LLSystemUtil timeFromNow:interstim1MS];
}

- (NSString *)name;
{
    return @"PDPostSample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([[task defaults] boolForKey:PDFixateKey]) {
        if (![PDUtilities inWindow:fixWindow]) {
//            eotCode = kEOTBroke;
//            return [[task stateSystem] stateNamed:@"PDEndtrial"];
            isSaccadeEarly = YES;
            NSLog(@"isSaccadeEarly = YES");
            return [[task stateSystem] stateNamed:@"PDSaccade"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"PDEndtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"PDTest1"];;
	}
	else {
		return nil;
    }
}

@end
