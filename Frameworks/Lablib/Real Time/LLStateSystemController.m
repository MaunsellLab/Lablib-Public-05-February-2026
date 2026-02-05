//
// LLStateSystem.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLStateSystemController.h>

#define kAutoreleaseIntervalS   10
#define kLogStatesKey           @"values.LLLogStates"

@implementation LLStateSystemController

- (void)dealloc;
{
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:kLogStatesKey];
}

- (void)runStateSystem {                            // check the state system for a transition

    LLState *pState;
    NSDate *sleepDate;

    if (self.startState == nil) {                        // no start state defined
        return;
    }
    @autoreleasepool {
        self.running = YES;
        currentState = self.startState;                        // set the current state to start state
        for (;;) {
            if (self.logging) {
                NSLog(@"Running state \"%@\"", [currentState name]);
            }
            [currentState stateAction];                     // run the action function for current state
            if (currentState == self.stopState) {                // stop the system if this is the stop state
                break;
            }
            for (;;) {
                pState = [currentState nextState];          // get the next state to run
                if (pState != nil) {
                    currentState = pState;                  // make next state active
                    break;
                }
                sleepDate = [[NSDate alloc] initWithTimeIntervalSinceNow:checkPeriodS];
                [NSThread sleepUntilDate:sleepDate];
                if (stopFlag) {                             // command to terminate the system
                    break;
                }
            }
            if (stopFlag) {                                 // we were terminated
                if (self.stopState != nil) {                // run stop action function if there is one
                    [self.stopState stateAction];
                }
                break;                                      // break out of the run loop
            }
        }
        currentState = nil;                                 // mark system stopped
        self.running = NO;
    }
}

- (instancetype)initWithStartState:(LLState *)start stopState:(LLState *)stop;
{
    if ((self = [super init]) != nil) {
        _startState = start;
        _stopState = stop;
        _running = NO;
        _logging = [[NSUserDefaults standardUserDefaults] boolForKey:kLogStatesKey.pathExtension];
        currentState = nil;
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
              forKeyPath:kLogStatesKey options:NSKeyValueObservingOptionNew context:nil];
    }
    return self;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    if ([keyPath isEqualToString:kLogStatesKey]) {
        _logging = [[NSUserDefaults standardUserDefaults] boolForKey:keyPath.pathExtension];
    }
}

- (void)setStartState:(LLState *)start stopState:(LLState *)stop;
{
    self.startState = start;
    self.stopState = stop;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS {          // start the system running

    checkPeriodS = checkMS / 1000.0;
    if (currentState != nil) {                               // don't activate an active system
        return NO;
    }
    else {
        stopFlag = NO;
        [NSThread detachNewThreadSelector:@selector(runStateSystem) toTarget:self withObject:nil];
    }
    return YES;
}

- (void)stop;
{                                        // stop the system
    stopFlag = YES;
}

@end
