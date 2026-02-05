//
//  MSEndtrialState.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSStateSystem.h"

@interface MSEndtrialState : LLState {

	NSTimeInterval	expireTime;
@private
	long			intervalCorrects[kIntervals][kMaxLevels];
	long			intervalTotals[kIntervals][kMaxLevels];
	long            myIntervalCorrects[kMaxSOAs][2];
	long            myIntervalTotals[kMaxSOAs][2];
}

- (void)reset;

@end
