//
// LLMultiplierTransformer.m
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//
// Transform a value by a multiplier

#import <AppKit/AppKit.h>
#import <Lablib/LLMultiplierTransformer.h>

@implementation LLMultiplierTransformer

+ (BOOL)allowsReverseTransformation;
{
    return YES;   
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _multiplier = 100.0;
    }
    return self;
}
         
- (id)reverseTransformedValue:(id)value;
{
    float outputValue;
    
    if (value == nil) {
        return nil;
    }
    
// Attempt to get a reasonable value from the value object.

    if ([value respondsToSelector: @selector(floatValue)]) {
        outputValue = [value floatValue];              // handles NSString and NSNumber
    } 
    else {
        [NSException raise: NSInternalInconsistencyException
                format: @"LLMultiplierTransformer: Value (%@) does not respond to -floatValue.",
                [value class]];
        return nil;
    }
    return @(outputValue / self.multiplier);
}

- (id)transformedValue:(id)value;
{
    float inputValue;

    if (value == nil) {
        return nil;
    }

// Attempt to get a reasonable value from the value object.

    if ([value respondsToSelector: @selector(floatValue)]) {
        inputValue = [value floatValue];         // handles NSString and NSNumber
    } else {
        [NSException raise: NSInternalInconsistencyException
                format: @"LLMultiplierTransformer: Value (%@) does not respond to -floatValue.",
            [value class]];
        return nil;
    }
    
// Compute the steps per octave from the factor

    return @(inputValue * self.multiplier);
}

@end
