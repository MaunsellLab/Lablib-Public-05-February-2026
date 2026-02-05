//
//  SDFixateState.h
//  SignalDetection
//	
//  SDPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from SDPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006 All rights reserved.
//

#import "SDStateSystem.h"

@interface SDFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
