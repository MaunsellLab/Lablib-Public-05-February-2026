//
//  RFBlockedState.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2004-2022 All rights reserved.
//

#import "RFStateSystem.h"

@interface RFBlockedState : LLState {

	NSTimeInterval expireTime;
}

@end
