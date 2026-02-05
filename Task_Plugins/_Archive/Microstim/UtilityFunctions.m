//
//  UtilityFunctions.m
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MS.h"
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

    lValue = [[task defaults] integerForKey:MSStimTypeKey];
	[[task dataDoc] putEvent:@"stimulusType" withData:&lValue];
	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams(kVisualStimulus)];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[stimuli->gabor gaborData]];
	[[task dataDoc] putEvent:@"currentStimParams" withData:(Ptr)getStimParams(kElectricalStimulus)];
    fValue = [[task defaults] floatForKey:MSFrequencyHzKey];
	[[task dataDoc] putEvent:@"frequencyHz" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSPulseWidthUSKey];
	[[task dataDoc] putEvent:@"pulseWidthUS" withData:&lValue];
    lValue = [[task defaults] integerForKey:MSUAPerVKey];
	[[task dataDoc] putEvent:@"uAPerV" withData:&lValue];
    fValue = kLLITC18DAVoltageRangeV;
	[[task dataDoc] putEvent:@"voltageRangeV" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSIntervalMSKey];
	[[task dataDoc] putEvent:@"intervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSGapMSKey];
	[[task dataDoc] putEvent:@"gapMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPostintervalMSKey];
	[[task dataDoc] putEvent:@"postStimuliMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSBlockLimitKey];
	[[task dataDoc] putEvent:@"blockLimit" withData:(Ptr)&lValue];
}

StimParams *getStimParams(long stimType) {

	static StimParams params;
	
	switch (stimType) {
	case kVisualStimulus:
		params.levels = [[task defaults] integerForKey:MSContrastsKey];
		params.maxValue = [[task defaults] floatForKey:MSMaxContrastKey];
		params.factor = [[task defaults] floatForKey:MSContrastFactorKey];
		break;
	case kElectricalStimulus:
		params.levels = [[task defaults] integerForKey:MSCurrentsKey];
		params.maxValue = [[task defaults] floatForKey:MSMaxCurrentKey];
		params.factor = [[task defaults] floatForKey:MSCurrentFactorKey];
		break;
	}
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

StimTrainData *stimTrainParameters(double amplitudeUA) {

	static StimTrainData data;
	
	data.amplitudeUA = amplitudeUA;
	data.DAChannel = [[task defaults] integerForKey:MSDAChannelKey];
	data.doGate = [[task defaults] boolForKey:MSDoGateKey];
	data.doPulseMarkers = [[task defaults] boolForKey:MSDoMarkerPulsesKey];
	data.durationMS = [[task defaults] integerForKey:MSIntervalMSKey];
	data.frequencyHZ = [[task defaults] floatForKey:MSFrequencyHzKey];
	data.fullRangeV = kLLITC18DAVoltageRangeV;
	data.gateBit = [[task defaults] integerForKey:MSGateBitKey];
	data.pulseMarkerBit = [[task defaults] integerForKey:MSMarkerPulseBitKey];
	data.pulseWidthUS = [[task defaults] integerForKey:MSPulseWidthUSKey];
	data.UAPerV = [[task defaults] integerForKey:MSUAPerVKey];
	
	return &data;
}

double valueFromIndex(long index, StimParams *pStimParams) {

	if (index < 0 || index >= pStimParams->levels) {
		return 0.0;
	}
	return	exp(log(pStimParams->maxValue) + log(pStimParams->factor) * 
									(pStimParams->levels - index - 1));
}
