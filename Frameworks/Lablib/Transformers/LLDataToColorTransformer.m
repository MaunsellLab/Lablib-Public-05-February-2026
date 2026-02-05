//
// LLDataToColorTransformer.m
//
// Copyright 2019-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLDataToColorTransformer.h>

@implementation LLDataToColorTransformer

- (id)reverseTransformedValue:(id)value;
{
    NSError *error;

    NSData *theData = [NSKeyedArchiver archivedDataWithRootObject:value requiringSecureCoding:YES error:&error];
    return theData;
}

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

- (id)transformedValue:(id)value;
{
    NSError *error;

    NSColor *theColor = (NSColor *)[NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:value
                                                                       error:&error];
    return theColor;
}
@end
