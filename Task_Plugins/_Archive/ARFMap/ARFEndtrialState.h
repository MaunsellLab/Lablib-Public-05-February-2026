//
// ARFEndtrialState.h
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFStateSystem.h"

@interface ARFEndtrialState : LLState {
    NSTimeInterval      expireTime;

}

- (void)doJuiceOff;

@end
