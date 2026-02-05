//
//  UtilityFunctions.m
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HA.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.4
#define kDrivenRate			40.0
#define kSpontRate			5.0

void announceEvents(void) {

    long lValue;
	float fValue;
	char *idString = "Experiment Version 1.1";
	NSString *channelName;
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
 	[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]];
	
	lValue = [[task defaults] integerForKey:HAStimTypeKey];
	[[task dataDoc] putEvent:@"stimulusType" withData:&lValue];
	[[task dataDoc] putEvent:@"imageStimParams" withData:(Ptr)getStimParams()];
	//[[task dataDoc] putEvent:@"image" withData:(Ptr)[stimuli->imageStim imageStimData]];
	lValue = [[task defaults] integerForKey:HAPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:HAPostintervalMSKey];
	//[[task dataDoc] putEvent:@"postStimuliMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:HARespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:HATooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:HATriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:HABlockLimitKey];
	[[task dataDoc] putEvent:@"blockLimit" withData:(Ptr)&lValue];
	
	// To add new event
	fValue = [[task defaults] floatForKey:HASensitivityKey];
	[[task dataDoc] putEvent:@"sensitivity" withData:(Ptr)&fValue];
    
	/*increment = getMapStimLocationInc(getMappingParams());
	[[task defaults] setFloat:increment.x forKey:HAAzimuthIncrementKey];
	[[task defaults] setFloat:increment.y forKey:HAElevationIncrementKey];
	[[task dataDoc] putEvent:@"mapStimLocationInc" withData:&increment];*/
		
	/*[[task dataDoc] putEvent:@"channelDesc1" withData:(Ptr)getChannel1Desc()];
	[[task dataDoc] putEvent:@"channelDesc2" withData:(Ptr)getChannel2Desc()];		
	[[task dataDoc] putEvent:@"channelDesc3" withData:(Ptr)getChannel3Desc()];		
	[[task dataDoc] putEvent:@"channelDesc4" withData:(Ptr)getChannel4Desc()];		
	[[task dataDoc] putEvent:@"channelDesc5" withData:(Ptr)getChannel5Desc()];		
	[[task dataDoc] putEvent:@"channelDesc6" withData:(Ptr)getChannel6Desc()];		
	[[task dataDoc] putEvent:@"channelDesc7" withData:(Ptr)getChannel7Desc()];		
	[[task dataDoc] putEvent:@"channelDesc8" withData:(Ptr)getChannel8Desc()];*/
	channelName = [[task defaults] stringForKey:HAChannel1DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc1" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel2DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc2" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel3DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc3" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel4DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc4" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel5DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc5" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel6DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc6" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel7DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc7" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel8DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc8" withData:idString lengthBytes:strlen(idString)];
	
	channelName = [[task defaults] stringForKey:HAChannel9DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc9" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel10DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc10" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel11DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc11" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel12DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc12" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel13DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc13" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel14DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc14" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel15DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc15" withData:idString lengthBytes:strlen(idString)];
	channelName = [[task defaults] stringForKey:HAChannel16DescKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"channelDesc16" withData:idString lengthBytes:strlen(idString)];
	
	channelName = [[task defaults] stringForKey:HAMessageNoteKey];
	idString = (char *)[channelName cString];
	[[task dataDoc] putEvent:@"messageNote" withData:idString lengthBytes:strlen(idString)];
	
//	[[task dataDoc] putEvent:@"stimulation" withData:(Ptr)[stimuli->imageStim stimulationData]];
    fValue = [[task defaults] floatForKey:HAStimulationHzKey];
	[[task dataDoc] putEvent:@"imageStimRateHz" withData:(Ptr)&fValue];
	lValue = [[task defaults] integerForKey:HAStimulationDutyKey];
	[[task dataDoc] putEvent:@"imageStimDuty" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:HAMinTargetMSKey];
	[[task dataDoc] putEvent:@"minTargetMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:HAMaxTargetMSKey];
	[[task dataDoc] putEvent:@"maxTargetMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:HAMeanTargetMSKey];
	[[task dataDoc] putEvent:@"meanTargetMS" withData:(Ptr)&lValue];    
}


ImageParams *getImageParams(void) {
	
	static ImageParams params;
	
	params.azimuthDeg = [[task defaults] floatForKey:HAAzimuthDegKey];
	params.elevationDeg = [[task defaults] floatForKey:HAElevationDegKey];
	params.sizeDeg = [[task defaults] floatForKey:HASizeDegKey];
	params.directionDeg = [[task defaults] floatForKey:HADirectionDegKey];
	return &params;
}


StimParams *getStimParams(void) {

	static StimParams params;
	
	params.testImages = [[task defaults] integerForKey:HATestImagesKey];
	params.levels = (params.testImages + 1) * params.testImages;
	params.controlImages = [[task defaults] integerForKey:HAControlImagesKey];
	params.targets = [[task defaults] integerForKey:HAImageTargetsKey];
	params.azimuths = 1;
	params.minAzimuthDeg = [[task defaults] floatForKey:HAAzimuthDegKey];
	params.maxAzimuthDeg = [[task defaults] floatForKey:HAAzimuthDegKey];
		
	params.elevations = 1;
	params.minElevationDeg = [[task defaults] floatForKey:HAElevationDegKey];
	params.maxElevationDeg = [[task defaults] floatForKey:HAElevationDegKey];
		
	params.sizes = 1;
	params.minSizeDeg = [[task defaults] floatForKey:HASizeDegKey];
	params.maxSizeDeg = [[task defaults] floatForKey:HASizeDegKey];
		
	params.directions = 1;
	params.minDirectionDeg = 0;
	params.maxDirectionDeg = 0;
	
	return &params;
}


void requestReset(void) {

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

double spikeRateFromStimValue(double normalizedValue) {

	double vSquared;
	
	vSquared = normalizedValue * normalizedValue;
	return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}


NSPoint valueFromIndex(short aziIndex, short sizeIndex, StimParams *pImageParams) {

	static NSPoint pos;

	if (aziIndex < 0 || aziIndex >= pImageParams->azimuths || 
			sizeIndex < 0 || sizeIndex >= pImageParams->sizes ) {
			pos.x = 0.0;
			pos.y = 0.0;
	}
	pos.x = pImageParams->minAzimuthDeg + 
		aziIndex * (pImageParams->maxAzimuthDeg - pImageParams->minAzimuthDeg) / (((pImageParams->azimuths - 1) > 0) ? (pImageParams->azimuths - 1) : 1);
	pos.y = pImageParams->minSizeDeg + 
		sizeIndex * (pImageParams->maxSizeDeg - pImageParams->minSizeDeg) / (((pImageParams->sizes - 1) > 0) ? (pImageParams->sizes - 1) : 1);
	
	return pos;
}

