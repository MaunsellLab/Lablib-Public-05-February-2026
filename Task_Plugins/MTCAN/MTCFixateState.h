//
//  MTCFixateState.h
//  MTCAN
//	
//  MTCPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from MTCPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCStateSystem.h"

@interface MTCFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
