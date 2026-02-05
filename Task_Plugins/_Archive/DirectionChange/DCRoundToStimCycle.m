//
//  untitled.m
//  DirectionChange
//
//  Created by Incheol Kang on 3/6/07.
//  Copyright 2007 __MyCompanyName__. All rights reserved.
//

#import "DC.h"
#import "DCRoundToStimCycle.h"

@implementation DCRoundToStimCycle

+ (Class)transformedValueClass { return [NSNumber class]; }

+ (BOOL)allowsReverseTransformation { return YES; }

- (id)reverseTransformedValue:(id)value;
{
	long stimulusMS, interstimMS;
	float output;
	
	stimulusMS = [[task defaults] integerForKey:DCStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:DCInterstimMSKey];
	
	output = round((float)[value longValue] / (stimulusMS + interstimMS)) * (stimulusMS + interstimMS);
    return [NSNumber numberWithLong: output];
}

- (id)transformedValue:(id)value {
	long output;
	output = [value longValue];
   return [NSNumber numberWithLong: output];
}

@end
