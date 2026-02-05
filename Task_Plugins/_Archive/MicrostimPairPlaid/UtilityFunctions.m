//
//  UtilityFunctions.m
//  Experiment
//
//  Created by John Maunsell on Fri Apr 04 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPP.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.4
#define kDrivenRate			40.0
#define kSpontRate			5.0

void announceEvents(void) {

    long lValue;
	float fValue;
	char *idString = "MicrostimPairPlaid Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
 	[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]];

    lValue = [[task defaults] integerForKey:MSPPStimTypeKey];
	[[task dataDoc] putEvent:@"stimulusType" withData:&lValue];
	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams(kVisualStimulus)];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
	[[task dataDoc] putEvent:@"currentStimParams" withData:(Ptr)getStimParams(kElectricalStimulus)];
    fValue = [stimTrainDevice samplePeriodUS];
	[[task dataDoc] putEvent:@"stimSamplePeriodUS" withData:(Ptr)&fValue];
    fValue = [[task defaults] floatForKey:MSPPFrequencyHzKey];
	[[task dataDoc] putEvent:@"frequencyHz" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSPPPulseWidthUSKey];
	[[task dataDoc] putEvent:@"pulseWidthUS" withData:&lValue];
    lValue = [[task defaults] integerForKey:MSPPUAPerVKey];
	[[task dataDoc] putEvent:@"uAPerV" withData:&lValue];
    fValue = kLLITC18DAVoltageRangeV;
	[[task dataDoc] putEvent:@"voltageRangeV" withData:(Ptr)&fValue];
    lValue = [[task defaults] integerForKey:MSPPPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPIntervalMSKey];
	[[task dataDoc] putEvent:@"intervalMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPGapMSKey];
	[[task dataDoc] putEvent:@"gapMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPPostintervalMSKey];
	[[task dataDoc] putEvent:@"postStimuliMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSPPBlockLimitKey];
	[[task dataDoc] putEvent:@"blockLimit" withData:(Ptr)&lValue];
}

StimParams *getStimParams(long stimType) {

	static StimParams params[kMaxStim];
	
	switch (stimType) {
	case kVisualStimulus:
		params[0].levels = [[task defaults] integerForKey:MSPP0ContrastsKey];
		params[0].maxValue = [[task defaults] floatForKey:MSPP0MaxContrastKey];
		params[0].factor = [[task defaults] floatForKey:MSPP0ContrastFactorKey];
		params[1].levels = [[task defaults] integerForKey:MSPP1ContrastsKey];
		params[1].maxValue = [[task defaults] floatForKey:MSPP1MaxContrastKey];
		params[1].factor = [[task defaults] floatForKey:MSPP1ContrastFactorKey];
		break;
	case kElectricalStimulus:
		params[0].levels = [[task defaults] integerForKey:MSPP0CurrentsKey];
		params[0].maxValue = [[task defaults] floatForKey:MSPP0MaxCurrentKey];
		params[0].factor = [[task defaults] floatForKey:MSPP0CurrentFactorKey];
		params[1].levels = [[task defaults] integerForKey:MSPP1CurrentsKey];
		params[1].maxValue = [[task defaults] floatForKey:MSPP1MaxCurrentKey];
		params[1].factor = [[task defaults] floatForKey:MSPP1CurrentFactorKey];
		break;
	}
	return params;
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

PulseTrainData *stimTrainParameters(long channel, double amplitude) {
	
	static PulseTrainData data;
	long stimType = [[task defaults] integerForKey:MSPPStimTypeKey];
	
	switch (stimType) {
		case kElectricalStimulus:
			data.pulseType = kCurrentPulses;
			data.amplitude = -fabs(amplitude);			// force biphasic, negative phase first
			data.DAChannel = [[task defaults] integerForKey:(channel == 0) ? MSPP0DAChannelKey : MSPP1DAChannelKey];
			data.doGate = [[task defaults] boolForKey:MSPPDoGateKey];
			data.doPulseMarkers = [[task defaults] boolForKey:MSPPDoMarkerPulsesKey];
			data.durationMS = [[task defaults] integerForKey:MSPPIntervalMSKey];
			data.frequencyHZ = [[task defaults] floatForKey:MSPPFrequencyHzKey];
			data.fullRangeV = kLLITC18DAVoltageRangeV;
			data.gateBit = [[task defaults] integerForKey:MSPPGateBitKey];
			data.gatePorchMS = 5.0;
			data.pulseBiphasic = YES;
			data.pulseMarkerBit = [[task defaults] integerForKey:MSPPMarkerPulseBitKey];
			data.pulseWidthUS = [[task defaults] integerForKey:MSPPPulseWidthUSKey];
			data.UAPerV = [[task defaults] integerForKey:MSPPUAPerVKey];
			break;
/*		case kOpticalStimulus:
			data.pulseType = kVoltagePulses;
			data.amplitude = fabs(amplitude);			// force positive voltage, monophasic
			data.pulseBiphasic = NO;
			data.fullRangeV = kLLITC18DAVoltageRangeV;
			data.durationMS = [[task defaults] integerForKey:OSIntervalMSKey];
			data.UAPerV = 0;
			data.DAChannel = [[task defaults] integerForKey:OSOptDAChannelKey];
			data.doGate = [[task defaults] boolForKey:OSOptDoGateKey];
			data.doPulseMarkers = [[task defaults] boolForKey:OSOptDoMarkerPulsesKey];
			data.frequencyHZ = [[task defaults] floatForKey:OSOptFrequencyHzKey];
			data.gateBit = [[task defaults] integerForKey:OSOptGateBitKey];
			data.pulseMarkerBit = [[task defaults] integerForKey:OSOptMarkerPulseBitKey];
			data.pulseWidthUS = [[task defaults] integerForKey:OSOptPulseWidthUSKey];
			break;*/
		case kVisualStimulus:
		default:
			break;
	}
	return &data;
}

// If there is only one level, return the maximum value.  Otherwise, calculate the value but always
// return 0.0 for index 0.

double valueFromIndex(long levelIndex, StimParams *pStimParams) {

	if (levelIndex < 0 || levelIndex >= pStimParams->levels) {
		return 0.0;
	}
	if (pStimParams->levels == 1) {
		return pStimParams->maxValue;
	}
	if (levelIndex == 0) {
		return 0.0;
	}
	return	exp(log(pStimParams->maxValue) + log(pStimParams->factor) * 
									(pStimParams->levels - levelIndex - 1));
}
