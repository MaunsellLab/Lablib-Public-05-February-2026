//
//  UtilityFunctions.m
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSS.h"
#import "UtilityFunctions.h"
#import "LLITC18StimTrainDevice.h"

#define kC50Squared			0.4
#define kDrivenRate			40.0
#define kSpontRate			5.0

void announceEvents(void) {

    long lValue;
	float fValue;
	char *idString = "Experiment Version 1.1";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
 	[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]];

    lValue = [[task defaults] integerForKey:MSSStimTypeKey];
	[[task dataDoc] putEvent:@"stimulusType" withData:&lValue];
	fValue = [[task defaults] floatForKey:MSSMaxContrastKey];
	[[task dataDoc] putEvent:@"maxContrast" withData:&fValue];
	fValue = [[task defaults] floatForKey:MSSMinContrastKey];
	[[task dataDoc] putEvent:@"minContrast" withData:&fValue];
	fValue = [[task defaults] floatForKey:MSSMaxCurrentKey];
	[[task dataDoc] putEvent:@"maxCurrent" withData:&fValue];
	fValue = [[task defaults] floatForKey:MSSMinCurrentKey];
	[[task dataDoc] putEvent:@"minCurrent" withData:&fValue];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[stimuli->gabor gaborData]];
    fValue = [[task defaults] floatForKey:MSSFrequencyHzKey];
	[[task dataDoc] putEvent:@"frequencyHz" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSSPulseWidthUSKey];
	[[task dataDoc] putEvent:@"pulseWidthUS" withData:&lValue];
    lValue = [[task defaults] integerForKey:MSSUAPerVKey];
	[[task dataDoc] putEvent:@"uAPerV" withData:&lValue];
    fValue = kLLITC18DAVoltageRangeV;
	[[task dataDoc] putEvent:@"voltageRangeV" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSSPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSIntervalMSKey];
	[[task dataDoc] putEvent:@"intervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSGapMSKey];
	[[task dataDoc] putEvent:@"gapMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSPostintervalMSKey];
	[[task dataDoc] putEvent:@"postStimuliMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSSTrialLimitKey];
	[[task dataDoc] putEvent:@"trialLimit" withData:(Ptr)&lValue];
}
/*
StimParams *getStimParams(long stimType) {

	static StimParams params;
	
	switch (stimType) {
	case kVisualStimulus:
		params.levels = [[task defaults] integerForKey:MSSContrastsKey];
		params.maxValue = [[task defaults] floatForKey:MSSMaxContrastKey];
		params.factor = [[task defaults] floatForKey:MSSContrastFactorKey];
		break;
	case kElectricalStimulus:
		params.levels = [[task defaults] integerForKey:MSSCurrentsKey];
		params.maxValue = [[task defaults] floatForKey:MSSMaxCurrentKey];
		params.factor = [[task defaults] floatForKey:MSSCurrentFactorKey];
		break;
	}
	return &params;
}
*/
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

StimTrainData *stimTrainParameters(double amplitudeUA) {

	static StimTrainData data;
	
	data.amplitudeUA = amplitudeUA;
	data.DAChannel = [[task defaults] integerForKey:MSSDAChannelKey];
	data.doGate = [[task defaults] boolForKey:MSSDoGateKey];
	data.doPulseMarkers = [[task defaults] boolForKey:MSSDoMarkerPulsesKey];
	data.durationMS = [[task defaults] integerForKey:MSSIntervalMSKey];
	data.frequencyHZ = [[task defaults] floatForKey:MSSFrequencyHzKey];
	data.fullRangeV = kLLITC18DAVoltageRangeV;
	data.gateBit = [[task defaults] integerForKey:MSSGateBitKey];
	data.pulseMarkerBit = [[task defaults] integerForKey:MSSMarkerPulseBitKey];
	data.pulseWidthUS = [[task defaults] integerForKey:MSSPulseWidthUSKey];
	data.UAPerV = [[task defaults] integerForKey:MSSUAPerVKey];
	
	return &data;
}

double valueFromIndex(long index, StimParams *pStimParams) {

	if (index < 0 || index >= pStimParams->levels) {
		return 0.0;
	}
	return	exp(log(pStimParams->maxValue) + log(pStimParams->factor) * 
									(pStimParams->levels - index - 1));
}
