//
//  OCCueState.h
//  OrientationChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "OCStateSystem.h"

@interface OCCueState : LLState {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
