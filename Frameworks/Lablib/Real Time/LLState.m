//
// LLState.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLState.h>

@implementation LLState

- (void)stateAction {

}

- (NSString *)name {

    return @"-- unnamed LLState --";
}

- (LLState *)nextState {
    
    if (!warned) {
        NSLog(@"LLState named \"%@\" fails to override its nextState method.", [self name]);
        warned = YES;
    }
	return nil;
}

@end
