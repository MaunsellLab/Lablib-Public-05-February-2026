//
//  MTANBCueState.h
//  MTAttendNormB
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "MTANBStateSystem.h"

@interface MTANBCueState : LLState {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
