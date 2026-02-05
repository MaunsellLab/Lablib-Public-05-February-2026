//
//  DCTUNIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCTUNIntertrialState.h"
#import "UtilityFunctions.h"

@implementation DCTUNIntertrialState

- (void)stateAction;
{
	long index;
	BOOL done;

// Increment the block counter and count the number of trials done in the last block;

	blockStatus.blockLimit = [[task defaults] integerForKey:DCTUNBlockLimitKey];
	done = NO;
	do {
		for (index = blockStatus.stimDoneThisBlock = 0; index < testParams.steps; index++) {
			if (stimDone[index] > blockStatus.blocksDone) {
				blockStatus.stimDoneThisBlock++;
			}
		}
		if (blockStatus.stimDoneThisBlock == testParams.steps) {
			blockStatus.blocksDone++;
		}
		else {
			done = YES;
		}
	} while (!done);
	
	if (blockStatus.blocksDone >= blockStatus.blockLimit) {		// all blocks have been done
		[task setMode:kTaskIdle];
		return;
	}

	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:DCTUNIntertrialMSKey]];
	eotCode = kEOTCorrect;							// default eot code is correct
	trial.stimPerTrial = [[task defaults] integerForKey:DCTUNStimPerTrialKey];
	
	[stimuli doDirectSetGabor];
	[stimuli makeStimList:&trial];
	[stimuli dumpStimList];
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"StartTrial"];
    }
    return nil;
}

@end
