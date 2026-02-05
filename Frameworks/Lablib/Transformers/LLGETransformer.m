//
// LLGETransformer.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//
// Report whether a value is greater than or equal to a set value

#import <Lablib/LLGETransformer.h>

@implementation LLGETransformer

+ (BOOL)allowsReverseTransformation;
{
    return NO;
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _value = 0.0;
    }
    return self;
}

- (id)transformedValue:(id)v;
{
    float inputValue;

    if (v == nil) {
        return nil;
    }
    if ([v respondsToSelector: @selector(floatValue)]) {
        inputValue = [v floatValue];         // handles NSString and NSNumber
    }
    else {
        [NSException raise: NSInternalInconsistencyException
                format: @"LLGETransformer: Value (%@) does not respond to -floatValue.", [v class]];
        return nil;
    }
    
// Compute the steps per octave from the factor

    return [NSNumber numberWithBool:(inputValue >= self.value)];
}

@end
