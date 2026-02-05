//
//  ASTCueState.h
//  OrientationChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "ASTStateSystem.h"

@interface ASTCueState : NSObject {

	long			cueMS;
	NSTimeInterval	expireTime;
}

@end
