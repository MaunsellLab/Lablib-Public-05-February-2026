//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCTUN.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.0225
#define kDrivenRate			100.0
#define kSpontRate			15.0

void announceEvents(void) {

    long lValue;
    float floatValue;
	char *idString = "DCTuning Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"testParams" withData:&testParams];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];
	[[task dataDoc] putEvent:@"randomDots" withData:(Ptr)[[stimuli randomDots] dotsData]];
	[[task dataDoc] putEvent:@"testParams" withData:&testParams];
    floatValue = [[task defaults] floatForKey:DCTUNEccentricityDegKey];
	[[task dataDoc] putEvent:@"eccentricityDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:DCTUNPolarAngleDegKey];
	[[task dataDoc] putEvent:@"polarAngleDeg" withData:(Ptr)&floatValue];

    lValue = [[task defaults] integerForKey:DCTUNPreStimMSKey];
	[[task dataDoc] putEvent:@"preStimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:DCTUNStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:DCTUNStimJitterPCKey];
	[[task dataDoc] putEvent:@"stimJitterPC" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:DCTUNInterstimMSKey];
	[[task dataDoc] putEvent:@"interstimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:DCTUNInterstimJitterPCKey];
	[[task dataDoc] putEvent:@"interstimJitterPC" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:DCTUNInterstimMSKey];
	[[task dataDoc] putEvent:@"stimLeadMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:DCTUNStimPerTrialKey];
	[[task dataDoc] putEvent:@"stimRepsPerBlock" withData:(void *)&lValue];
}

NSPoint azimuthAndElevationForStimIndex(long index) 
{
	float polarAngleRad, eccentricityDeg;
	NSPoint aziEle;

	eccentricityDeg = [[task defaults] floatForKey:DCTUNEccentricityDegKey];
	polarAngleRad = [[task defaults] floatForKey:DCTUNPolarAngleDegKey] * kRadiansPerDeg;
	aziEle.x = eccentricityDeg * cos(polarAngleRad);
	aziEle.y = eccentricityDeg * sin(polarAngleRad);
	return aziEle;
}

void requestReset(void)
{

    if ([task mode] == kTaskIdle) {
        reset();
    }
    else {
        resetFlag = YES;
    }
}

void reset(void) {

    long resetType = 0;
    
	[[task dataDoc] putEvent:@"reset" withData:&resetType];
}

float spikeRateFromStimValue(float normalizedValue) {

	double vSquared;
	
	vSquared = normalizedValue * normalizedValue;
	return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}


void updateGaborScaling(void) {

	float factorK, factorX, factorC;
	float eccentricity, sigma, sf, tf;
			
	eccentricity = [[task defaults] floatForKey:DCTUNEccentricityDegKey];

	factorK = 0.075; 
	factorX = 1.0; 
	factorC = 0.75;

	sigma = factorK * pow(eccentricity, factorX);
	sf = factorC / sigma;
	tf = 1000.0/240.0;

	[[task defaults] setFloat: sigma forKey: DCTUNSigmaDegKey];
	[[task defaults] setFloat: sf forKey: DCTUNSpatialFreqCPDKey];
	[[task defaults] setFloat: tf forKey: DCTUNTemporalFreqHzKey];
	
}

	

