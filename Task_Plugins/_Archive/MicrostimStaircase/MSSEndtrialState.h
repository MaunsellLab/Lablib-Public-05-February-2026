//
//  MSSEndtrialState.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSStateSystem.h"

@interface MSSEndtrialState : LLState {

	NSTimeInterval	expireTime;
@private
	long			intervalCorrects[kIntervals];
	long			intervalTotals[kIntervals];
}

- (void)reset;
- (void)updateTrial:(BOOL)correct certificate:(long)certify;

@end
