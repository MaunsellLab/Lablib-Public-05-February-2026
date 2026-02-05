//
//  OCRoundToStimCycle.m
//  OrientationChange
//
//  Created by Incheol Kang on 3/6/07.
//  Copyright 2007. All rights reserved.
//

#import "OC.h"
#import "OCRoundToStimCycle.h"

@implementation OCRoundToStimCycle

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
	long stimulusPeriodMS = (long)(1000.0 / [[task defaults] floatForKey:OCTemporalFreqHzKey]);
    long output = MAX(1, [value longValue] / stimulusPeriodMS) * stimulusPeriodMS;
    
	return [NSNumber numberWithLong:output];
}

- (id)transformedValue:(id)value;
{
    return [NSNumber numberWithLong:[value longValue]];
}

@end
