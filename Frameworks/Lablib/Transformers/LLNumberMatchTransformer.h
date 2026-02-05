//
// LLNumberMatchTransformer.h
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLNumberMatchTransformer : NSValueTransformer {

	NSMutableArray	*numbers;
}

- (void)addNumber:(NSValue *)newNumber;

@end
