//
// LLStateSystem.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLStateSystem.h>
#import <Lablib/LLSystemUtil.h>

@implementation LLStateSystem

- (void)addState:(LLState *)state;
{
    if ([state name] == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className
                    informativeText:@"Attempting to add a state without a valid name"];
        return;
    }
    else if ([[state name] isEqualToString:@"-- unnamed LLState --"]) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className
                    informativeText:@"Attempting to add a state that does not declare its name"];
        return;
    }
    else if (states[[state name]] != nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:[NSString stringWithFormat:
                  @"Attempting to add a second state named %@", [state name]]];
        return;
    }
    states[[state name]] = state;
}

- (instancetype)init;
{
    if ((self = [super init])) {
        states = [[NSMutableDictionary alloc] init];
    }
    return self;
}

- (BOOL)running;
{
    return controller.running;
}

// nil stop state is allowed.

- (void)setStartState:(LLState *)newStart andStopState:(LLState *)newStop;
{
    if (newStart == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className
                                   informativeText:@"Attempting to set a nil start state"];
    }
    else {
        if (controller == nil) {
            controller = [[LLStateSystemController alloc] initWithStartState:newStart stopState:newStop];
        }
        else {
            [controller setStartState:newStart stopState:newStop];
        }
    }
}

// start the system running

- (BOOL)startWithCheckIntervalMS:(double)checkMS;
{
    return [controller startWithCheckIntervalMS:checkMS];
}

- (LLState *)stateNamed:(NSString *)name;
{
    LLState *theState = states[name];
    
    if (theState == nil) {
        NSLog(@"LLStateSystem: Requested state named \"%@\" when none exists with that name", name);
    }
    return theState;
}

// stop the system

- (void)stop;
{
    [controller stop];
}

@end
