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
 	//[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]]; sma compared to gaborRFMap and thus commented

//	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams(kVisualStimulus)];  //cleaNed
	//[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[stimuli->gabor gaborData]]; //cleaNed
	[[task dataDoc] putEvent:@"SOADesc" withData:&SOADescription];  //Added in cleaNed


//	[[task dataDoc] putEvent:@"currentStimParams" withData:(Ptr)getStimParams(kElectricalStimulus)]; //cleaNed
   // fValue = [[task defaults] floatForKey:MSFrequencyHzKey]; //cleaNed
	//[[task dataDoc] putEvent:@"frequencyHz" withData:(Ptr)&fValue]; //cleaNed
   // lValue = [[task defaults] integerForKey:MSPulseWidthUSKey]; //cleaNed
	//[[task dataDoc] putEvent:@"pulseWidthUS" withData:&lValue]; //cleaNed
  //  lValue = [[task defaults] integerForKey:MSUAPerVKey]; //cleaNed
	//[[task dataDoc] putEvent:@"uAPerV" withData:&lValue]; //cleaNed
  //  fValue = kLLITC18DAVoltageRangeV; //cleaNed
	//[[task dataDoc] putEvent:@"voltageRangeV" withData:(Ptr)&fValue];  //cleaNed
    lValue = [[task defaults] integerForKey:MSPreintervalMSKey];
	[[task dataDoc] putEvent:@"preIntervalMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSMaxPreintervalJitterMSKey];
	[[task dataDoc] putEvent:@"maxPreintervalJitterMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSMaxFirstGreenOnJitterMSKey];
	[[task dataDoc] putEvent:@"maxFirstGreenOnJitterMS" withData:(Ptr)&lValue];
	
    lValue = [[task defaults] integerForKey:MSIntervalMSKey];
	[[task dataDoc] putEvent:@"intervalMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSPostintervalMSKey];
	[[task dataDoc] putEvent:@"postintervalMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSSecondPairOnDurMSKey];
	[[task dataDoc] putEvent:@"secondPairOnDurMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSMaxSecondPairOnJitterMSKey];
	[[task dataDoc] putEvent:@"maxSecondPairOnJitterMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSLeverTarget1DurMSKey];
	[[task dataDoc] putEvent:@"leverTarget1DurMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSLeverTarget2DurMSKey];
	[[task dataDoc] putEvent:@"leverTarget2DurMS" withData:(Ptr)&lValue];
	
	fValue = [[task defaults] floatForKey:MSStimRadiusDegKey];
	[[task dataDoc] putEvent:@"stimRadiusDeg" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSDistDegKey];
	[[task dataDoc] putEvent:@"distDeg" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimCenterAzimuthDegKey];
	[[task dataDoc] putEvent:@"stimCenterAzimuthDeg" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimCenterElevDegKey];
	[[task dataDoc] putEvent:@"stimCenterElevDeg" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimTiltDegKey];
	[[task dataDoc] putEvent:@"stimTiltDeg" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimColWhiteFractKey];
	[[task dataDoc] putEvent:@"stimColWhiteFract" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimColDimBackGroundFractKey];
	[[task dataDoc] putEvent:@"stimColDimBackGroundFract" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimColGreenFractKey];
	[[task dataDoc] putEvent:@"stimColGreenFract" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSStimColDimGreenFractKey];
	[[task dataDoc] putEvent:@"stimColDimGreenFract" withData:(Ptr)&fValue];
	
	fValue = [[task defaults] floatForKey:MSGrayBackGroundFractKey];
	[[task dataDoc] putEvent:@"grayBackGroundFract" withData:(Ptr)&fValue];
		
	//fixWindowWidthDeg
	fValue = [[task defaults] floatForKey:MSFixWindowWidthDegKey];
	[[task dataDoc] putEvent:@"fixWindowWidthDeg" withData:(Ptr)&fValue];
	
//	lValue=[[task defaults] integerForKey:MSUsePiFourthRotatedStimulusPairKey]
//	[[task dataDoc] putEvent:@"usePiFourthRotatedStimulusPair" withData:(Ptr)&lValue];
	
	//lValue = [[task defaults] integerForKey:MSGapMSKey];//shown as interInterval key on the Stimulus Setting window in knot
	//[[task dataDoc] putEvent:@"gapMS" withData:(Ptr)&lValue];
	
//	lValue = [[task defaults] integerForKey:MSSOARawCountKey];
//	[[task dataDoc] putEvent:@"SOARawCount" withData:(Ptr)&lValue];
	
		
	lValue = [[task defaults] integerForKey:MSSOAMinMSKey];
	[[task dataDoc] putEvent:@"SOAMinMS" withData:(Ptr)&lValue];
	
	lValue = [[task defaults] integerForKey:MSSOAMaxMSKey];
	[[task dataDoc] putEvent:@"SOAMaxMS" withData:(Ptr)&lValue];
	
	//Log_Lin spacing fall fown button
	
	// 8 click buttons

// Behavior Settings data is saved to file here  
//	lValue = [[task defaults] integerForKey:MSTriesKey];
//	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MSBlockLimitKey];
	[[task dataDoc] putEvent:@"blockLimit" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSRepetitionsPerBlockKey];
	[[task dataDoc] putEvent:@"repetitionsPerBlock" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSRewardJitterPCKey];
	[[task dataDoc] putEvent:@"rewardJitterPC" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSRewardMSKey];
	[[task dataDoc] putEvent:@"rewardMS" withData:(Ptr)&lValue];
		//fValue = [[task defaults] floatForKey:MSrewardFactorKey];
	//[[task dataDoc] putEvent:@"rewardFactor" withData:(Ptr)&fValue];
	lValue = [[task defaults] integerForKey:MSIntertrialMSKey];
	[[task dataDoc] putEvent:@"intertrialMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSAcquireMSKey];
	[[task dataDoc] putEvent:@"acquireMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSFixGraceMSKey];
	[[task dataDoc] putEvent:@"fixGraceMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSBreakPunishMSKey];
	[[task dataDoc] putEvent:@"breakPunishMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
	//missing saccade: ok since I dont use it at all
	
	lValue = [[task defaults] integerForKey:MSPostRewardFixPointOnMSKey];
	[[task dataDoc] putEvent:@"postRewardFixPointOnMS" withData:(Ptr)&lValue];

	lValue = [[task defaults] integerForKey:MSPostResponseFixPointHoldMSKey];
	[[task dataDoc] putEvent:@"postResponseFixPointHoldMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSLeverTooFastMSKey];
	[[task dataDoc] putEvent:@"leverTooFastMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSLeverAcquireMSKey];
	[[task dataDoc] putEvent:@"leverAcquireMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSLeverBreakPunishMSKey];
	[[task dataDoc] putEvent:@"leverBreakPunishMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MSLeverReleaseTimeWindowMSKey];
	[[task dataDoc] putEvent:@"leverReleaseTimeWindowMS" withData:(Ptr)&lValue];
	fValue = [[task defaults] floatForKey:MSFixSpotSizeDegKey];
	[[task dataDoc] putEvent:@"fixSpotSizeDeg" withData:(Ptr)&fValue];
	fValue = [[task defaults] floatForKey:MSFixWindowWidthDegKey];
	[[task dataDoc] putEvent:@"fixWindowWidthDeg" withData:(Ptr)&fValue];
	// a few missing related to response target (saccade) window not used at all
//	lValue = [[task defaults] integerForKey:MSNontargetContrastPCKey];
//	[[task dataDoc] putEvent:@"nontargetContrastPC" withData:(Ptr)&lValue];
//	lValue = [[task defaults] integerForKey:MSColorCuePCKey];
//	[[task dataDoc] putEvent:@"colorCuePC" withData:(Ptr)&lValue];
	// 3 cheeck buttons to be added 
	

}

StimParams *getStimParams(long stimType) {

	static StimParams params;
   	switch (stimType) {
	case kVisualStimulus:
	//sma: if myParameters has not been defined when control reaches here, you would have the same problem as levels being assigned to 0
	    params.SOARawCount=[[task defaults] integerForKey:MSSOARawCountKey];
		params.levels=  params.SOARawCount * ([[task defaults] integerForKey:MSTiltAnglePairFirstOrSecondKey] +1)  + [[task defaults] integerForKey:MSSOAUseZeroKey];//sma: calculates the SOACount
		params.maxValue = [[task defaults] floatForKey:MSMaxContrastKey];
		params.factor = [[task defaults] floatForKey:MSContrastFactorKey];
		params.minimumSOA= [[task defaults] floatForKey:MSSOAMinMSKey];
		params.maximumSOA= [[task defaults] floatForKey:MSSOAMaxMSKey];
		params.linearSOASpacing = (params.maximumSOA - params.minimumSOA)/ (params.SOARawCount - 1);
		params.logSOASpacing= pow(params.maximumSOA/ params.minimumSOA,((float)1/(params.SOARawCount-1)));
	//	params.spacingType=[[task defaults] floatForKey:MSSOASpacingTypeKey];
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
double returnValue,returnValue2;

if (index < 0 || index >= pStimParams->levels) {
	return 0.0;
}
//	return	exp(log(pStimParams->maxValue) + log(pStimParams->factor) * 
//									(pStimParams->levels - index - 1));//sma temporarily commented

if  ([[task defaults] integerForKey:MSSOASpacingTypeKey]==0) {//LINEAR SPACING
	if ([[task defaults] boolForKey:MSTiltAnglePairFirstOrSecondKey]==NO) { //only positive OR negative SOAs used
		if ([[task defaults] boolForKey:MSSOAUseZeroKey]==YES) {
			returnValue = (index == 0) ? 0 : ((pStimParams->minimumSOA) + (pStimParams->linearSOASpacing)*(index-1));
		}
		else returnValue=  (pStimParams->minimumSOA) + (pStimParams->linearSOASpacing)*index;
	}
	//now for the conditions of BOTH positive and negative SOAs
	else if ([[task defaults] boolForKey:MSSOAUseZeroKey]==NO) {
		returnValue = (floor(index/(pStimParams->SOARawCount))*2 -1) *((index < pStimParams->SOARawCount) ? (pStimParams->maximumSOA)  : (pStimParams->minimumSOA)) + (index % pStimParams->SOARawCount ) * (pStimParams->linearSOASpacing); 
	//	else { //both positive and negative SOAs used
	}
	else {
		returnValue2= (floor(index/(pStimParams->SOARawCount + 0.001))*2 -1) *((index < pStimParams->SOARawCount) ? (pStimParams->maximumSOA)  : (pStimParams->minimumSOA)) +((index < pStimParams->SOARawCount) ? (index % pStimParams->SOARawCount) : (index-pStimParams->SOARawCount-1)) * (pStimParams->linearSOASpacing);
		returnValue= (index==pStimParams->SOARawCount) ? 0 : returnValue2;
	}
	return returnValue;
}

else { // ie stimSpacingType==1, ****LOG SPACING***
	 if ([[task defaults] boolForKey:MSTiltAnglePairFirstOrSecondKey]==NO) { //only positive OR negative SOAs used
		if ([[task defaults] boolForKey:MSSOAUseZeroKey]==YES) {
			returnValue = (index == 0) ? 0 : ((pStimParams->minimumSOA) * pow(pStimParams->logSOASpacing,(index-1)));
		}
		else returnValue=  (pStimParams->minimumSOA) * pow(pStimParams->logSOASpacing,index);
	}
	//here i have chosen to use BOTH positive and negative SOAs
	else if ([[task defaults] boolForKey:MSSOAUseZeroKey]==NO) {
	returnValue = (floor(index/(pStimParams->SOARawCount))*2 -1) *((index < pStimParams->SOARawCount) ? (pStimParams->maximumSOA)  : (pStimParams->minimumSOA))  * pow(pStimParams->logSOASpacing,((index % pStimParams->SOARawCount) * ((index < pStimParams->SOARawCount)?(-1):(+1)))); 
	 //both positive and negative SOAs used
	}
	else {
		returnValue2 = (floor(index/(pStimParams->SOARawCount+ 0.001))*2 -1) *((index < pStimParams->SOARawCount) ? (pStimParams->maximumSOA)  : (pStimParams->minimumSOA))  * pow(pStimParams->logSOASpacing,((index % (pStimParams->SOARawCount+1)) * ((index < pStimParams->SOARawCount)?(-1):(+1)))); 
		returnValue= (index==pStimParams->SOARawCount) ? 0 : returnValue2;

	}
	return returnValue;
}


}

