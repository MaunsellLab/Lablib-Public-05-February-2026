//
//  CUCueState.h
//  CuedUncued
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "CUStateSystem.h"

@interface CUCueState : LLState {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
