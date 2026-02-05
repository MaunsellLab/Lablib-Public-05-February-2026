//
//  IDLeverDownState.h
//  Experiment
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "IDStateSystem.h"

@interface IDLeverDownState : LLState {

	NSTimeInterval	expireTime;
}

//@property BOOL nidaqReady;

//- (void)updateNidaq:(NSTimer *)timer;

@end
