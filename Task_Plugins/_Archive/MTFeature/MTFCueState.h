//
//  MTFCueState.h
//  MTFeature
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "MTFStateSystem.h"

@interface MTFCueState : NSObject {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
