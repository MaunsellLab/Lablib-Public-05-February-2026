//
//  UtilityFunctions.m
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OS.h"
#import "UtilityFunctions.h"
#import "LLITC18PulseTrainDevice.h"

#define kC50Squared			0.4
#define kDrivenRate			40.0
#define kSpontRate			5.0

void announceEvents(void) {

    long stimType, lValue;
	float fValue;
	char *idString = "Experiment Version 1.1";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
 	[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]];

    stimType = [[task defaults] integerForKey:OSStimTypeKey];
	[[task dataDoc] putEvent:@"stimulusType" withData:&stimType];
	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams(kVisualStimulus)];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[stimuli->gabor gaborData]];
	[[task dataDoc] putEvent:@"currentStimParams" withData:(Ptr)getStimParams(kElectricalStimulus)];
	[[task dataDoc] putEvent:@"opticalStimParams" withData:(Ptr)getStimParams(kOpticalStimulus)];
	[[task dataDoc] putEvent:@"frequencyHz" withData:(Ptr)getFrequencyHz(stimType)];
	[[task dataDoc] putEvent:@"pulseWidthUS" withData:(Ptr)getPulseWidthUS(stimType)];
    fValue = [stimTrainDevice samplePeriodUS];
	[[task dataDoc] putEvent:@"stimSamplePeriodUS" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:OSUAPerVKey];
	[[task dataDoc] putEvent:@"uAPerV" withData:&lValue];
	fValue = kLLITC18DAVoltageRangeV;
	[[task dataDoc] putEvent:@"voltageRangeV" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:OSPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSIntervalMSKey];
	[[task dataDoc] putEvent:@"intervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSGapMSKey];
	[[task dataDoc] putEvent:@"gapMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSPostintervalMSKey];
	[[task dataDoc] putEvent:@"postStimuliMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:OSBlockLimitKey];
	[[task dataDoc] putEvent:@"blockLimit" withData:(Ptr)&lValue];
}

// Load a struct with data appropriate to the current stimulus

PulseTrainData *currentTrainParameters(float amplitude) {
	
	static PulseTrainData data;
	
	data.pulseType = kCurrentPulses;
	data.amplitude = -fabs(amplitude);			// force biphasic, negative phase first
	data.pulseBiphasic = YES;
	data.durationMS = [[task defaults] integerForKey:OSIntervalMSKey];
	data.fullRangeV = kLLITC18DAVoltageRangeV;
	data.DAChannel = [[task defaults] integerForKey:OSDAChannelKey];
	data.doGate = [[task defaults] boolForKey:OSDoGateKey];
	data.doPulseMarkers = [[task defaults] boolForKey:OSDoMarkerPulsesKey];
	data.frequencyHZ = [[task defaults] floatForKey:OSFrequencyHzKey];
	data.gateBit = [[task defaults] integerForKey:OSGateBitKey];
	data.pulseMarkerBit = [[task defaults] integerForKey:OSMarkerPulseBitKey];
	data.pulseWidthUS = [[task defaults] integerForKey:OSPulseWidthUSKey];
	data.UAPerV = [[task defaults] integerForKey:OSUAPerVKey];
	return &data;
}

float *getFrequencyHz(long stimType) {
	
	static float frequencyHz;
	
	switch (stimType) {
		case kVisualStimulus:
			frequencyHz = 0.0;
			break;
		case kElectricalStimulus:
			frequencyHz = [[task defaults] floatForKey:OSFrequencyHzKey];
			break;
		case kOpticalStimulus:
			frequencyHz = [[task defaults] floatForKey:OSOptFrequencyHzKey];
			break;
	}
	return &frequencyHz;
}

long *getPulseWidthUS(long stimType) {
	
	static long pulseWidthUS;
	
	switch (stimType) {
		case kVisualStimulus:
			pulseWidthUS = 0.0;
			break;
		case kElectricalStimulus:
			pulseWidthUS = [[task defaults] floatForKey:OSPulseWidthUSKey];
			break;
		case kOpticalStimulus:
			pulseWidthUS = [[task defaults] floatForKey:OSOptPulseWidthUSKey];
			break;
	}
	return &pulseWidthUS;
}

StimParams *getStimParams(long stimType) {

	static StimParams params;
	
	switch (stimType) {
		case kVisualStimulus:
			params.levels = [[task defaults] integerForKey:OSContrastsKey];
			params.maxValue = [[task defaults] floatForKey:OSMaxContrastKey];
			params.factor = [[task defaults] floatForKey:OSContrastFactorKey];
			break;
		case kElectricalStimulus:
			params.levels = [[task defaults] integerForKey:OSCurrentsKey];
			params.maxValue = [[task defaults] floatForKey:OSMaxCurrentKey];
			params.factor = [[task defaults] floatForKey:OSCurrentFactorKey];
			break;
		case kOpticalStimulus:
			params.levels = [[task defaults] integerForKey:OSOptLevelsKey];
			params.maxValue = [[task defaults] floatForKey:OSMaxLevelMWKey];
			params.factor = [[task defaults] floatForKey:OSOptLevelFactorKey];
			break;
	}
	return &params;
}

// Set parameters for optical stimulation.  Force monophasic

PulseTrainData  *opticalTrainParameters(float amplitudeMW) {
	
	static PulseTrainData data;

	data.amplitude = [task calibratedValueFor:amplitudeMW];
	data.DAChannel = [[task defaults] integerForKey:OSOptDAChannelKey];
	data.doGate = [[task defaults] boolForKey:OSOptDoGateKey];
	data.doPulseMarkers = [[task defaults] boolForKey:OSOptDoMarkerPulsesKey];
	data.durationMS = [[task defaults] integerForKey:OSIntervalMSKey];
	data.frequencyHZ = [[task defaults] floatForKey:OSOptFrequencyHzKey];
	data.fullRangeV = kLLITC18DAVoltageRangeV;
	data.gateBit = [[task defaults] integerForKey:OSOptGateBitKey];
	data.gatePorchMS = 25.0;
	data.pulseBiphasic = NO;
	data.pulseMarkerBit = [[task defaults] integerForKey:OSOptMarkerPulseBitKey];
	data.pulseType = kVoltagePulses;
	data.pulseWidthUS = [[task defaults] integerForKey:OSOptPulseWidthUSKey];
	data.UAPerV = 0;
	return &data;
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

double valueFromIndex(long index, StimParams *pStimParams) {

	if (index < 0 || index >= pStimParams->levels) {
		return 0.0;
	}
	return	exp(log(pStimParams->maxValue) + log(pStimParams->factor) * 
									(pStimParams->levels - index - 1));
}
