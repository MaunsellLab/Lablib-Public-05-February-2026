//
//  DCCueState.h
//  DirectionChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "DCStateSystem.h"

@interface DCCueState : NSObject {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
