//
//  CPCueState.h
//  ChangeProbability
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "CPStateSystem.h"

@interface CPCueState : LLState {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
