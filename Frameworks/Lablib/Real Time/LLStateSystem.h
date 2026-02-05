//
// LLStateSystem.h
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLState.h>
#import <Lablib/LLStateSystemController.h>

@interface LLStateSystem : NSObject {

    LLStateSystemController *controller;
    NSMutableDictionary        *states;
}

@property (readonly) BOOL running;

- (void)addState:(LLState *)state;
- (void)setStartState:(LLState *)start andStopState:(LLState *)stop;
- (BOOL)startWithCheckIntervalMS:(double)checkMS;
- (LLState *)stateNamed:(NSString *)name;
- (void)stop;

@end
