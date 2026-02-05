//
// GRFRoundToStimCycle.m
// GaborRFMap
//
// Copyright 2007-2026 All rights reserved.
//

#import "GRF.h"
#import "GRFRoundToStimCycle.h"

@implementation GRFRoundToStimCycle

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
    
    stimulusMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFStimDurationMSKey]; 
    interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFInterstimMSKey];
    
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
