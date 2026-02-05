//
// GARFRoundToStimCycle.m
// GaborARFMap
//
// Copyright 2007-2026 All rights reserved.
//

#import "GARF.h"
#import "GARFRoundToStimCycle.h"

@implementation GARFRoundToStimCycle

+ (Class)transformedValueClass;
{ 
    return [NSNumber class]; 
}

+ (BOOL)allowsReverseTransformation;
{
    return YES;
}

- (id)reverseTransformedValue:(id)value;
{
    long stimulusMS, interstimMS;
    float output;
    
    stimulusMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFStimDurationMSKey]; 
    interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFInterstimMSKey];
    
    output = round((float)[value longValue] / (stimulusMS + interstimMS)) * (stimulusMS + interstimMS);
    return [NSNumber numberWithLong:output];
}

- (id)transformedValue:(id)value;
{
    long output;
    output = [value longValue];
    return @(output);
}

@end
