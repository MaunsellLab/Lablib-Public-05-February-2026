//
// LLInchToCMTransformer.m
//
// Copyright 2019-2026 All rights reserved.

#import <AppKit/AppKit.h>
#import <Lablib/LLInchToCMTransformer.h>

#define kInchesPerCM 0.393701

@implementation LLInchToCMTransformer

+ (BOOL)allowsReverseTransformation;
{
    return YES;   
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

- (id)checkValue:(id)value;
{
    if (![value respondsToSelector: @selector(floatValue)]) {
        [NSException raise:NSInternalInconsistencyException
                    format:@"LLInchToCMTransformer: Value (%@) does not respond to -floatValue.", [value class]];
        return nil;
    }
    return value;
}

- (id)reverseTransformedValue:(id)value;
{
    if ([self checkValue:value] == nil) {
        return nil;
    }
    return @([value floatValue] / kInchesPerCM);
}

- (id)transformedValue:(id)value;
{
    if ([self checkValue:value] == nil) {
        return nil;
    }
    return @([value floatValue] * kInchesPerCM);
}

@end
