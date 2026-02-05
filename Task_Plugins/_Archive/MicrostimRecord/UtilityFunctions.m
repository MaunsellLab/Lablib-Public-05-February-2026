//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MR.h"
#import "MRStateSystem.h"
#import "UtilityFunctions.h"
#import "MRITC18StimTrainDevice.h"

//#define kC50Squared			0.0225
#define kC50Squared			0.09
#define kDrivenRate			100.0
#define kSpontRate			5.0


void announceEvents(void) {

    long lValue;
	char *idString = "MicrostimRecord Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	postBlockStatus();
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)getBehaviorSetting()];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)getStimSetting()];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];

    lValue = [[task defaults] integerForKey:MRStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:&lValue];
}

float currentFromIndex(long index) {
	
	long numCurrents;
	float maxCurrentUA, minCurrentUA;
	double logMin, logMax;
	float currentUA;
	
	numCurrents = [[task defaults] integerForKey:MRNumCurrentAmpKey];
	maxCurrentUA = [[task defaults] integerForKey:MRMaxCurrentAmpUAKey];
	minCurrentUA = [[task defaults] integerForKey:MRMinCurrentAmpUAKey];
	if (index >= numCurrents) {
		NSLog(@"currentFromIndex(): Error.  Requested index %d when %d is max", index, numCurrents);
		return 0.0;
	}
	switch (numCurrents) {
		case 0:
			currentUA = 0.0;
			break;
		case 1:
			currentUA = maxCurrentUA;
			break;
		case 2:
			currentUA = (index == 0) ? 0.0 : maxCurrentUA;
			break;
		default:
			if (index == 0) {
				currentUA = 0.0;
			}
			else {
				logMin = log(minCurrentUA);
				logMax = log(maxCurrentUA);
				currentUA = exp(logMin + (index - 1) * ((logMax - logMin) / (numCurrents - 2)));
			}
			break;
	}
	NSLog(@"Current Max %.1f Min %.1f Count %d;  Index %d; Value %.1f ",
		  maxCurrentUA, minCurrentUA, numCurrents, index, currentUA);
	return currentUA;
}

float frequencyFromIndex(long pulseIndex) {
	
	long numCycles, maxCycles, minCycles, durationMS;
	double logMin, logMax;
	float cycles;
	
	durationMS = [[task defaults] integerForKey:MRElecDurationMSKey];
	numCycles = [[task defaults] integerForKey:MRNumElecPulsesKey];
	maxCycles = [[task defaults] integerForKey:MRMaxElecPulsesKey];
	minCycles = [[task defaults] integerForKey:MRMinElecPulsesKey];
	if (pulseIndex >= numCycles) {
		NSLog(@"frequencyFromIndex(): Error.  Requested index %d when %d is max", pulseIndex, numCycles);
		return 0.0;
	}
	switch (numCycles) {
		case 0:
			return 0.0;
			break;
		case 1:
			cycles = maxCycles;
			break;
		default:
			logMin = log(minCycles);
			logMax = log(maxCycles);
			cycles = exp(logMin + pulseIndex * ((logMax - logMin) / (numCycles - 1)));
			break;
	}
	NSLog(@"Freq Max %d Min %d Count %d;  Index %d; Value %.1f  FrequencyHz %.1f",
		  maxCycles, minCycles, numCycles, pulseIndex, cycles, 1000.0 / (durationMS / cycles));
	return 1000.0 / (durationMS / cycles);
}

void postBlockStatus(void) {
	
	BlockStatus blockStatus;
	
	blockStatus.numCurrents = [[task defaults] integerForKey:MRNumCurrentAmpKey];
	blockStatus.numPulses = [[task defaults] integerForKey:MRNumElecPulsesKey];
	blockStatus.stimDone = [trialBlock trialsDoneCurrentBlock];
	blockStatus.blocksDone = [trialBlock blocksDone];
	blockStatus.blockLimit = [trialBlock blocks];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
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

float spikeRateFromStimValue(float normalizedValue) {

	double vSquared;
	
	vSquared = normalizedValue * normalizedValue;
	return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}


BehaviorSetting *getBehaviorSetting(void) {

	static BehaviorSetting behaviorSetting;
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:MRBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:MRIntertrialMSKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:MRAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:MRFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:MRFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:MRFixJitterPCKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:MRBreakPunishMSKey];
	behaviorSetting.rewardMS = [[task defaults] integerForKey:MRRewardMSKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:MRFixWindowWidthDegKey];
	
	return &behaviorSetting;
}


StimSetting *getStimSetting(void) {

	static StimSetting stimSetting;
	
	stimSetting.stimDurationMS =  [[task defaults] integerForKey:MRStimDurationMSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:MRStimJitterPCKey];	
	return &stimSetting;
}



// used in randUnitInterval()
#define kIA					16807
#define kIM					2147483647
#define kAM					(1.0 / kIM)
#define kIQ					127773
#define kIR					2836
#define kNTAB				32
#define kNDIV				(1 + (kIM - 1) / kNTAB)
#define kEPS				1.2e-7
#define kRNMX				(1.0 - kEPS)

float randUnitInterval(long *idum) {

	int j;
	long k;
	static long iy = 0;
	static long iv[kNTAB];
	float temp;	
	
	if (*idum <= 0 || !iy) {
		if (-(*idum) < 1)
			*idum = 1;
		else *idum = -(*idum);
		
		for (j = kNTAB + 7; j >= 0; j--) {
			k = (*idum) / kIQ;
			*idum = kIA * (*idum - k * kIQ) - kIR * k;
			if (*idum < 0)
				*idum += kIM;
			if (j < kNTAB)
				iv[j] = *idum;		
		}
		iy = iv[0];	
	}
	k = (*idum) / kIQ;
	*idum = kIA * (*idum - k * kIQ) - kIR *k;
	
	if (*idum < 0)
		*idum += kIM;	
	j = iy / kNDIV;
	iy = iv[j];
	iv[j] = *idum;
	
	temp = kAM * iy;

	if (temp > kRNMX)
		return kRNMX;
	else
		return temp;
}

StimTrainData *stimTrainParameters(void) {
	
	static StimTrainData data;
	
	data.DAChannel = 0;
	data.doGate = YES;
	data.doPulseMarkers = YES;
	data.fullRangeV = kLLITC18DAVoltageRangeV;
	data.gateBit = 0;
	data.pulseMarkerBit = 1;
	data.pulseWidthUS = 200;

	data.UAPerV = [[task defaults] integerForKey:MRUAPerVKey];
	data.durationMS = trial.elecDurationMS;
	data.amplitudeUA = trial.currentUA;
	data.frequencyHZ = trial.frequencyHz;
	
	return &data;
}

