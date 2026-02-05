//
// LLState.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLState : NSObject {

    BOOL warned;
    NSTimeInterval    expireTime;
}

@property (readonly, copy) NSString *name;
@property (readonly, strong) LLState *nextState;

- (void)stateAction;

@end
