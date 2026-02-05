//
//  MTANCueState.h
//  MTAttendNorm
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "MTANStateSystem.h"

@interface MTANCueState : NSObject {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
