//
//  SDTFixateState.h
//  SignalDetection2
//	
//  SDTPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from SDTPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006 All rights reserved.
//

#import "SDTStateSystem.h"

@interface SDTFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
