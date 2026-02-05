//
// LLIntToTextTransformer.m
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//
// Report whether a value is greater than or equal to a set value

#import <Lablib/LLIntToTextTransformer.h>

@implementation LLIntToTextTransformer

+ (BOOL)allowsReverseTransformation;
{
    return NO;
}

+ (Class)transformedValueClass;
{
    return [NSString class];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _format = @"%d";
    }
    return self;
}

- (id)transformedValue:(id)value;
{
    int inputValue;

    if (value == nil) {
        return nil;
    }
    if ([value respondsToSelector: @selector(intValue)]) {
        inputValue = [value intValue];         // handles NSString and NSNumber
    }
    else {
        [NSException raise: NSInternalInconsistencyException
                format:@"LLIntToTextTransformer: Value (%@) does not respond to -intValue.", [value class]];
        return nil;
    }
    return [NSString stringWithFormat:self.format, inputValue];
}

@end
