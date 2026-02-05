//
// LLStateSystemController.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLState.h>

@interface LLStateSystemController : NSObject {

    double      checkPeriodS;                        // period for checking transitions
    LLState     *currentState;                        // pointer to current state
    BOOL        stopFlag;                            // flag to stop system
}

@property BOOL logging;
@property BOOL running;
@property (strong) LLState *startState;
@property (strong) LLState *stopState;

- (LLStateSystemController *)initWithStartState:(LLState *)start stopState:(LLState *)stop;
- (void)setStartState:(LLState *)start stopState:(LLState *)stop;
- (BOOL) startWithCheckIntervalMS:(double)checkMS;    // start the system running
- (void) stop;                                        // stop the system

@end
