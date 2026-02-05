//
// LLNumberNonMatchTransformer.m
// Lablib
//
// Copyright 2007-2026 All rights reserved.
//

#import <Lablib/LLNumberNonMatchTransformer.h>

@implementation LLNumberNonMatchTransformer

- (id)transformedValue:(id)number;
{
	return [NSNumber numberWithBool:([[super transformedValue:number] boolValue] ? NO : YES)];
}

@end
