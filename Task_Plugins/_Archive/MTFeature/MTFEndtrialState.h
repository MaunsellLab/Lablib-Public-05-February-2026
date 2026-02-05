//
//  MTFEndtrialState.h
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFStateSystem.h"

@interface MTFEndtrialState : LLState {

	NSTimeInterval	expireTime;
}

- (void)updateTrial:(BOOL)correct certificate:(long)trialCertify;

@end
