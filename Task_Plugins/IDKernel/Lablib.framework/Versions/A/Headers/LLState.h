//
//  LLState.h
//  Lablib
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;

@interface LLState : NSObject {

    BOOL warned;
    NSTimeInterval    expireTime;
}

@property (readonly, copy) NSString *name;
@property (readonly, strong) LLState *nextState;

- (void)stateAction;

@end
