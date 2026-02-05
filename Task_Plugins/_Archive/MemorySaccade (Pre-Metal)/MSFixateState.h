//
//  MSFixateState.h
//  MemorySaccade
//	
//  MSPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from MSPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006-2020All rights reserved.
//

#import "MSStateSystem.h"

@interface MSFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
