//
//  MRRoundToStimCycle.m
//  MicrostimRecord
//
//  Created by Incheol Kang on 3/6/07.
//  Copyright 2007. All rights reserved.
//

#import "MR.h"
#import "MRRoundToStimCycle.h"

@implementation MRRoundToStimCycle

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
	long stimulusMS;
	float output;
	
	stimulusMS = [[task defaults] integerForKey:MRStimDurationMSKey]; 
	
	output = round((float)[value longValue] / stimulusMS) * stimulusMS;
    return [NSNumber numberWithLong:output];
}

- (id)transformedValue:(id)value;
{
	long output;
	output = [value longValue];
	return [NSNumber numberWithLong:output];
}

@end
