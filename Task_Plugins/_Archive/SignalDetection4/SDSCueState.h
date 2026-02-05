//
//  SDSCueState.h
//  OrientationChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSCueState : NSObject {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
