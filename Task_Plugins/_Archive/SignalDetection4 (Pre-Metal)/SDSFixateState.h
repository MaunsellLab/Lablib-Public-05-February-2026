//
//  SDSFixateState.h
//  SignalDetection4
//	
//  SDSPreCueState.h
//	Created by John Maunsell on 2/25/06.
//	modified from SDSPreCueState.h by Incheol Kang on 12/8/06
//  Copyright 2006-2020 All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSFixateState : LLState {

	NSTimeInterval	expireTime;
}

@end
