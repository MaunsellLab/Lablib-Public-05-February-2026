//
//  PDFixateState.h
//  PrefrontalDetection
//	
//  PDPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from PDPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006 All rights reserved.
//

#import "PDStateSystem.h"

@interface PDFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
