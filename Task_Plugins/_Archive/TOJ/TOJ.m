//
//  Microstim.m
//  Microstim
//
//  Created by John Maunsell on January 21, 2005.
//  Copyright 2005. All rights reserved.
//

#import "MS.h"
#import "TOJ.h"
#import "LLITC18StimTrainDevice.h"
#import "MSSummaryController.h"
#import "MSBehaviorController.h"
#import "MSXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *MSAcquireMSKey = @"MSAcquireMS";
NSString *MSBlankScreenKey = @"MSBlankScreen";
NSString *MSBlockLimitKey = @"MSBlockLimit";
NSString *MSRepetitionsPerBlockKey = @"MSRepetitionsPerBlock"; 
NSString *MSRewardJitterPCKey = @"MSRewardJitterPC";
NSString *MSBreakPunishMSKey = @"MSBreakPunishMS";
NSString *MSColorCuePCKey = @"MSColorCuePC";
NSString *MSCountBreakKey = @"MSCountBreak";
NSString *MSDoSoundsKey = @"MSDoSounds";
NSString *MSFixateKey = @"MSFixate";
NSString *MSFixateMSKey = @"MSFixateMS";
NSString *MSFixGraceMSKey = @"MSFixGraceMS";
NSString *MSFixSpotSizeDegKey = @"MSFixSpotSizeDeg";
NSString *MSFixWindowWidthDegKey = @"MSFixWindowWidthDeg";
NSString *MSIntertrialMSKey = @"MSIntertrialMS";
NSString *MSNontargetContrastPCKey = @"MSNontargetContrastPC";
NSString *MSTaskStatusKey = @"MSTaskStatus";
NSString *MSRespSpotSizeDegKey = @"MSRespSpotSizeDeg";
NSString *MSRespTimeMSKey = @"MSRespTimeMS";
NSString *MSRespWindowWidthDegKey = @"MSRespWindowWidthDeg";
NSString *MSRespWindow0AziKey = @"MSRespWindow0Azi";
NSString *MSRespWindow0EleKey = @"MSRespWindow0Ele";
NSString *MSRespWindow1AziKey = @"MSRespWindow1Azi";
NSString *MSRespWindow1EleKey = @"MSRespWindow1Ele";
NSString *MSRewardMSKey = @"MSRewardMS";
NSString *MSRewardFactorKey = @"MSRewardFactor";
NSString *MSSaccadeTimeMSKey = @"MSSaccadeTimeMS";
NSString *MSTooFastMSKey = @"MSTooFastMS";
NSString *MSTriesKey = @"MSTries";


NSString *MSPostResponseFixPointHoldMSKey = @"MSPostResponseFixPointHoldMS";

NSString *MSPostRewardFixPointOnMSKey = @"MSPostRewardFixPointOnMS";

NSString *MSLeverTooFastMSKey = @"MSLeverTooFastMS";
NSString *MSLeverAcquireMSKey = @"MSLeverAcquireMS";
NSString *MSLeverBreakPunishMSKey = @"MSLeverBreakPunishMS";
NSString *MSLeverReleaseTimeWindowMSKey = @"MSLeverReleaseTimeWindowMS";

// Stimulus Parameters

NSString *MSGapMSKey= @"MSGapMS";
NSString *MSIntervalMSKey= @"MSIntervalMS";
NSString *MSPostintervalMSKey= @"MSPostintervalMS";
NSString *MSPreintervalMSKey= @"MSPreintervalMS";
NSString *MSMaxPreintervalJitterMSKey= @"MSMaxPreintervalJitterMS";
NSString *MSLeverTarget1DurMSKey= @"MSLeverTarget1DurMS";
NSString *MSMaxFirstGreenOnJitterMSKey= @"MSMaxFirstGreenOnJitterMS";


NSString *MSLeverTarget2DurMSKey= @"MSLeverTarget2DurMS";
NSString *MSSecondPairOnDurMSKey= @"MSSecondPairOnDurMS";
NSString *MSMaxSecondPairOnJitterMSKey= @"MSMaxSecondPairOnJitterMS";



// Visual Stimulus Parameters 

NSString *MSContrastFactorKey = @"MSContrastFactor";
NSString *MSContrastsKey = @"MSContrasts";
NSString *MSMaxContrastKey = @"MSMaxContrast";
NSString *MSSOARawCountKey = @"MSSOARawCount";
NSString *MSSOAMaxMSKey = @"MSSOAMaxMS";
NSString *MSSOAMinMSKey = @"MSSOAMinMS";
NSString *MSSOASpacingTypeKey = @"MSSOASpacingType";//logarithmic or linearly spaced SOAs
NSString *MSSOAUseZeroKey = @"MSSOAUseZero";
NSString *MSSOAArrayKey = @"MSSOAArray"; 
NSString *MSSOAStimKey = @"MSSOAStim"; 
NSString *MSAzimuthDegKey = @"MSAzimuthDeg";
NSString *MSDistDegKey = @"MSDistDeg";
NSString *MSElevationDegKey = @"MSElevationDeg";
NSString *MSKdlPhiDegKey = @"MSKdlPhiDeg";
NSString *MSKdlThetaDegKey = @"MSKdlThetaDeg";
NSString *MSDirectionDegKey = @"MSDirectionDeg";
NSString *MSRadiusDegKey = @"MSRadiusDeg";
NSString *MSSigmaDegKey = @"MSSigmaDeg";
NSString *MSSpatialFreqCPDKey = @"MSSpatialFreqCPD";
NSString *MSSpatialPhaseDegKey = @"MSSpatialPhaseDeg";
NSString *MSStimCenterAzimuthDegKey = @"MSStimCenterAzimuthDeg";
NSString *MSStimCenterElevDegKey = @"MSStimCenterElevDeg";

NSString *MSStimColWhiteFractKey= @"MSStimColWhiteFract";
NSString *MSStimColDimBackGroundFractKey= @"MSStimColDimBackGroundFract";
NSString *MSStimColGreenFractKey= @"MSStimColGreenFract";
NSString *MSStimColDimGreenFractKey= @"MSStimColDimGreenFract";

NSString *MSGrayBackGroundFractKey= @"MSGrayBackGroundFract";

NSString *MSStimRadiusDegKey = @"MSStimRadiusDeg";
NSString *MSStimTiltDegKey = @"MSStimTiltDeg";
NSString *MSTemporalFreqHzKey = @"MSTemporalFreqHz";

NSString *MSLeverRequiredKey= @"MSLeverRequired";
NSString *MSTiltAnglePairFirstKey = @"MSTiltAnglePairFirst";
NSString *MSTiltAnglePairSecondKey = @"MSTiltAnglePairSecond";
NSString *MSTiltAnglePairFirstOrSecondKey = @"MSTiltAnglePairFirstOrSecond";
NSString *MSLeverMatchResponseKey = @"MSLeverMatchResponse";
NSString *MSLeverNonMatchResponseKey = @"MSLeverNonMatchResponse";
NSString *MSLeverRandomResponseKey = @"MSLeverRandomResponse";
NSString *MSUsePiFourthRotatedStimulusPairKey = @"MSUsePiFourthRotatedStimulusPair";
NSString *MSRandomFirstMatchOrSecondNonMatchKey = @"MSRandomFirstMatchOrSecondNonMatch";


// Electrical Stimulus Parameters

NSString *MSCurrentsKey = @"MSCurrents";
NSString *MSCurrentFactorKey = @"MSCurrentFactor";
NSString *MSDAChannelKey = @"MSDAChannel";
NSString *MSFrequencyHzKey = @"MSFrequencyHz";
NSString *MSGateBitKey = @"MSGateBit";
NSString *MSDoGateKey = @"MSDoGate";
NSString *MSPulseWidthUSKey = @"MSPulseWidthUS";
NSString *MSMarkerPulseBitKey = @"MSMarkerPulseBit";
NSString *MSDoMarkerPulsesKey = @"MSDoMarkerPulses";
NSString *MSMaxCurrentKey = @"MSMaxCurrent";
NSString *MSUAPerVKey = @"MSUAPerV";

NSString *keyPaths[] = {@"values.MSBlockLimit", @"values.MSRepetitionsPerBlock",@"values.MSRewardJitterPC", @"values.MSResponseTimeMS", 
					@"values.MSIntervalMS", @"values.MSPreintervalMS", @"values.MSMaxPreintervalJitterMS", @"values.MSPostintervalMS",@"values.MSMaxFirstGreenOnJitterMS", 
					@"values.MSContrasts", @"values.MSMaxContrast", @"values.MSContrastFactor", @"values.MSCurrents",
					@"values.MSSOARawCount", @"values.MSSOAMinMS", @"values.MSSOAMaxMS", @"values.MSSOASpacingType", @"values.MSSOAArray",//sma: changed to RawCount
					@"values.MSMaxCurrent", @"values.MSCurrentFactor", @"values.MSTiltAnglePairSecond",
					@"values.MSTiltAnglePairFirst", @"values.MSTiltAnglePairFirstOrSecond", @"values.MSLeverMatchResponse",
					@"values.MSLeverNonMatchResponse", @"values.MSLeverRandomResponse", @"values.MSSOAUseZero",
					@"values.MSUsePiFourthRotatedStimulusPair",
					@"values.MSStimColWhiteFract",@"values.MSStimColDimBackGroundFract", @"values.MSStimColGreenFract", @"values.MSStimColDimGreenFract",
					@"values.MSStimRadiusDeg", @"values.MSDistDeg", @"values.MSStimCenterAzimuthDeg", @"values.MSStimCenterElevDeg",  @"values.MSStimTiltDeg", 
					@"values.MSLeverTooFastMS", @"values.MSLeverAcquireMS", @"values.MSLeverBreakPunishMS", @"values.MSLeverReleaseTimeWindowMS",
					@"values.MSFixSpotSizeDeg",  @"values.MSFixWindowWidthDeg",
					@"values.MSSecondPairOnDurMS", @"values.MSMaxSecondPairOnJitterMS",
					@"values.MSLeverTarget1DurMS", @"values.MSLeverTarget2DurMS", 
					@"values.MSRandomFirstMatchOrSecondNonMatchMS", 
                    @"values.MSFixWindowWidthDeg", @"values.MSGrayBackGroundFract",
                    @"values.MSPostResponseFixPointHoldMS", @"values.MSPostRewardFixPointOnMS",
  



					// @"fixWindowWidthDeg"

					
					nil};

Parameters				myParameters = {};//description of myParameters
SOADesc					SOADescription={};
LLScheduleController	*scheduler = nil;
StimDesc				stimDesc = {};
BlockDesc				blockDesc = {};
StimParams              stimParams={}; //sma added on 02/04/09

MSStimuli				*stimuli = nil;
NSSound					*sound200Hz100msSq = nil;
NSSound					*sound200Hz200msSq = nil;
NSSound					*sound200Hz300msSq = nil;
NSSound					*sound200Hz400msSq = nil;
NSSound					*sound200Hz500msSq = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef stimParamsDef[] = {
//	{@"long",	@"levels", 1, offsetof(StimParams, levels)},
//	{@"float",	@"maxValue", 1, offsetof(StimParams, maxValue)},
//	{@"float",	@"factor", 1, offsetof(StimParams, factor)},
//{@"long", @"SOARawCount", 1, offsetof(StimParams, SOARawCount)},
//	{@"float",	@"linearSOASpacing", 1, offsetof(StimParams, linearSOASpacing)},
/*
	long	SOARawCount;        //number of SOAs without any further math (NOT considering +/- or addZero)
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
	float	minimumSOA;			//sma added
	float	maximumSOA;			//sma added
	float	linearSOASpacing;  //sma added
	float	logSOASpacing;		//sma added
 
*/
//long   SOACount;
//long    SOADescription.SOAValuesMS; 
	{nil}};

LLDataDef soaDescriptStructDef[]= {
   {@"long",	@"SOACount", 1, offsetof(SOADesc, SOACount)},
   {@"long",	@"SOAValuesMS", kMaxSOAs, offsetof(SOADesc, SOAValuesMS)},
   {@"long",	@"useZeroLong", 1, offsetof(SOADesc, useZeroLong)},

//useZeroLong

	{nil}};

LLDataDef trialDescDef[] = {
	//{@"long",	@"stimulusType", 1, offsetof(TrialDesc, stimulusType)},  //sma:I dont use
	//{@"long",	@"stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)}, //sma:I dont use
	//{@"float",	@"stimulusValue", 1, offsetof(TrialDesc, stimulusValue)}, //sma:I dont use
	//{@"long",	@"stimulusInterval", 1, offsetof(TrialDesc, stimulusInterval)}, //sma:I dont use
	{@"long",	@"tiltAnglePairFirstLong", 1, offsetof(TrialDesc, tiltAnglePairFirstLong)},
	{@"long",	@"leverMatchLong", 1, offsetof(TrialDesc, leverMatchLong)},
	//{@"long",	@"randomFirstMatchOrSecondNonMatchLong", 1, offsetof(TrialDesc, randomFirstMatchOrSecondNonMatchLong)},
	//{@"float",  @"tiltRadian", 1,  offsetof(TrialDesc, tiltRadian)},
//	{@"float",	@"stimRadiusDeg", 1, offsetof(StimDesc, stimRadiusDeg)},

   // {@"long",	@"whichTilt", 1, offsetof(TrialDesc, whichTilt)},
	{@"long",	@"SOAMS", 1, offsetof(TrialDesc, SOAMS)},
	//{@"long",	@"randomNumber", 1, offsetof(TrialDesc, randomNumber)},
	//{@"long",	@"SOAIndex", 1, offsetof(TrialDesc, SOAIndex)},
    {@"long",	@"whichTiltIndex", 1, offsetof(TrialDesc, whichTiltIndex)}, //the tilt for this trial saved in blockList[][][]
  //  {@"long",	@"blockIndex", 1, offsetof(TrialDesc, blockIndex)},
//	{@"float",	@"colorWhiteFloat", 1, offsetof(TrialDesc, colorWhiteFloat)},
//	{@"float",	@"colorDimBackGroundFloat", 1, offsetof(TrialDesc, colorDimBackGroundFloat)},
//	{@"float",	@"colorGreenFloat", 1, offsetof(TrialDesc, colorGreenFloat)},
//	{@"float",	@"colorDimGreenFloat", 1, offsetof(TrialDesc, colorDimGreenFloat)},
//	{@"long",	@"juicemSec", 1, offsetof(TrialDesc, juicemSec)},
	{@"long",	@"juiceInThisTrial", 1, offsetof(TrialDesc, juiceInThisTrial)},
 //   {@"float",	@"errorRatio", 1, offsetof(TrialDesc, errorRatio)},
//	{@"boolean",	@"useZero", 1, offsetof(TrialDesc, useZero)},
//	{@"long",	@"eotCode", 1, offsetof(TrialDesc, eotCode)},//sma added 11 feb 09

	{nil}};
	
		
LLDataDef stimDescDef[] = {	
//	{@"float",	@"stimRadiusDeg", 1, offsetof(StimDesc, stimRadiusDeg)},
//	{@"float",	@"distDeg", 1, offsetof(StimDesc, distDeg)},
//	{@"float",	@"stimCenterAzimuthDeg", 1, offsetof(StimDesc, stimCenterAzimuthDeg)},
//	{@"float",	@"stimCenterElevDeg", 1, offsetof(StimDesc, stimCenterElevDeg)},
//	{@"float",	@"stimTiltDeg", 1, offsetof(StimDesc, stimTiltDeg)},
//	{@"float",	@"stimColWhiteFract", 1, offsetof(StimDesc, stimColWhiteFract)},
//	{@"float",	@"stimColDimBackGroundFract", 1, offsetof(StimDesc, stimColDimBackGroundFract)},
//	{@"float",	@"stimColGreenFract", 1, offsetof(StimDesc, stimColGreenFract)},
//	{@"float",	@"StimColDimGreenFract", 1, offsetof(StimDesc, stimColDimGreenFract)},
//	{@"long",	@"usePiFourthRotatedStimulusPair", 1, offsetof(StimDesc, usePiFourthRotatedStimulusPair)},
	{nil}};
	
	
			
LLDataDef blockDescDef[] = {	//sma added
//	{@"long",	@"blockLimit", 1, offsetof(BlockDesc, blockLimit)},
//	{@"long",	@"repetitionsPerBlock", 1, offsetof(BlockDesc, repetitionsPerBlock)},
//	{@"long",	@"rewardJitterPC", 1, offsetof(BlockDesc, rewardJitterPC)},
//	{@"float",	@"rewardFactor", 1, offsetof(BlockDesc, rewardFactor)},
//	{@"long",	@"rewardMS", 1, offsetof(BlockDesc, rewardMS)},
//	{@"long",	@"intertrialMS", 1, offsetof(BlockDesc, intertrialMS)},
//	{@"long",	@"acquireMS", 1, offsetof(BlockDesc, acquireMS)},
//	{@"long",	@"fixGraceMS", 1, offsetof(BlockDesc, fixGraceMS)},
//	{@"long",	@"breakPunishMS", 1, offsetof(BlockDesc, breakPunishMS)},
//	{@"long",	@"leverTooFastMS", 1, offsetof(BlockDesc, leverTooFastMS)},
//	{@"long",	@"leverAcquireMS", 1, offsetof(BlockDesc, leverAcquireMS)},
//	{@"long",	@"leverBreakPunishMS", 1, offsetof(BlockDesc, leverBreakPunishMS)},
//	{@"long",	@"leverReleaseTimeWindowMS", 1, offsetof(BlockDesc, leverReleaseTimeWindowMS)},
//	{@"float",	@"fixSpotSizeDeg", 1, offsetof(BlockDesc, fixSpotSizeDeg)},
//	{@"float",	@"fixWindowWidthDeg", 1, offsetof(BlockDesc, fixWindowWidthDeg)},
//	{@"long",	@"nontargetContrastPC", 1, offsetof(BlockDesc, nontargetContrastPC)},
//	{@"long",	@"colorCuePC", 1, offsetof(BlockDesc, colorCuePC)},

   {@"long",	@"SOAMinMS", 1, offsetof(BlockDesc, SOAMinMS)},
    {@"long",	@"SOAMaxMS", 1, offsetof(BlockDesc, SOAMaxMS)},
//{@"SOAMinMS",		    sizeof(long),	 		{@"long"}},
//{@"SOAMaxMS",		    sizeof(long),	 		{@"long"}},
	{nil}};
	
	
LLDataDef parameterDescDef[] = {
//	{@"long",	@"tiltsUsed", 1, offsetof(Parameters, tiltsUsed)},
//	{@"long",	@"conditionsPerBlock", 1, offsetof(Parameters, conditionsPerBlock)},
//	{@"long",	@"repetitionsPerBlock", 1, offsetof(Parameters, repetitionsPerBlock)},
//	{@"long",	@"blockLimit", 1, offsetof(Parameters, blockLimit)},
//	{@"long",	@"blocksDone", 1, offsetof(Parameters, blocksDone)},
//	{@"long",	@"totalTrialsInAllBlocks", 1, offsetof(Parameters, totalTrialsInAllBlocks)},
//	{@"long",	@"trialsPerBlock", 1, offsetof(Parameters, trialsPerBlock)},
	{@"long",	@"SOACount", 1, offsetof(Parameters, SOACount)},
//	{@"long",	@"arrayLength", 1, offsetof(Parameters, arrayLength)},
//	{@"long",	@"oldTruncatedArray", 2*kMaxSOAs, offsetof(Parameters, oldTruncatedArray)},
//	{@"long",	@"newTruncatedArray", 2*kMaxSOAs, offsetof(Parameters, newTruncatedArray)},
//	{@"long",	@"conditionsArray", 2*kMaxSOAs, offsetof(Parameters, conditionsArray)},
//	{@"long",	@"blockList", kMaxSOAs*kMaxTilts*kMaxBlocks, offsetof(Parameters, blockList)},
//	{@"float",	@"tiltArray", 2, offsetof(Parameters, tiltArray)},
	{@"float",	@"linearSOAInterval", 1, offsetof(Parameters, linearSOAInterval)},
	{@"float",	@"logSOAInterval", 1, offsetof(Parameters, logSOAInterval)},
	{nil}};

//DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
//									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
//DataAssignment leverDataAssignment = {@"leverData",	@"Synthetic", kLeverBit, 1};	//smaJHRM
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
	
EventDefinition MSEvents[] = {
// recorded at start of file
	{@"stimulusType",		sizeof(long),			{@"long"}},
//	{@"contrastStimParams", sizeof(StimParams),		{@"struct", @"contrastStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},  //cleaNed
//	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}}, //cleaNed          
//	{@"currentStimParams",  sizeof(StimParams),		{@"struct", @"currentStimParams", 1, 0, sizeof(StimParams), stimParamsDef}},  //cleaNed
//	{@"frequencyHz",		sizeof(float),			{@"float"}},  //cleaNed
//	{@"pulseWidthUS",		sizeof(long),			{@"long"}},  // cleaNed
//	{@"uAPerV",				sizeof(long),			{@"long"}},   //cleaNed
//	{@"voltageRangeV",		sizeof(float),			{@"float"}},  //cleaNed
//   {@"SOADesc",           sizeof(SOADesc),        {@"long"}}, //Added in cleaNed
	{@"SOADesc",            sizeof(SOADesc),	    {@"struct", @"SOADesc", 1, 0, sizeof(SOADesc), soaDescriptStructDef}},  //Added in cleaNed



// timing parameters 
	{@"preIntervalMS",		sizeof(long),			{@"long"}},
    {@"maxPreintervalJitterMS",	sizeof(long),		{@"long"}},
    {@"maxFirstGreenOnJitterMS", sizeof(long),		{@"long"}},



	{@"intervalMS",			sizeof(long),			{@"long"}},
	{@"postintervalMS",		sizeof(long),			{@"long"}},
	{@"gapMS",				sizeof(long),			{@"long"}},
	
	{@"secondPairOnDurMS",	sizeof(long),			{@"long"}},
	{@"maxSecondPairOnJitterMS",	sizeof(long),			{@"long"}},
	
	{@"leverTarget1DurMS",	sizeof(long),			{@"long"}},
	{@"leverTarget2DurMS",	sizeof(long),			{@"long"}},
//	{@"gapMS",				sizeof(long),			{@"long"}}, //sma: not used in my code
    {@"tiltPair",    		sizeof(long),			{@"long"}},

   
	{@"stimRadiusDeg",		sizeof(float),			{@"float"}},
	{@"distDeg",	    	sizeof(float),			{@"float"}},
	{@"stimCenterAzimuthDeg",sizeof(float),			{@"float"}},
	{@"stimCenterElevDeg",	sizeof(float),			{@"float"}},
	{@"stimTiltDeg",		sizeof(float),			{@"float"}},

	
//	{@"postStimuliMS",		sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}}, //sma: saccade-specific not used in my code
	{@"rewardMS",			sizeof(long),			{@"long"}},
	{@"intertrialMS",		sizeof(long),			{@"long"}},
	{@"acquireMS",			sizeof(long),			{@"long"}},
	{@"fixGraceMS",			sizeof(long),			{@"long"}},
	{@"breakPunishMS",		sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}}, //sma: saccade-specific not used in my code
	{@"leverTooFastMS",		sizeof(long),			{@"long"}},
    {@"postResponseFixPointHoldMS",		sizeof(long),			{@"long"}},
    {@"postRewardFixPointOnMS",		    sizeof(long),			{@"long"}},





	{@"leverAcquireMS",		sizeof(long),			{@"long"}},
	{@"leverBreakPunishMS",	sizeof(long),			{@"long"}},
{@"leverReleaseTimeWindowMS",sizeof(long),			{@"long"}},
    {@"fixSpotSizeDeg",		sizeof(float),	 		{@"float"}},
	{@"fixWindowWidthDeg",	sizeof(float),	 		{@"float"}},

//SOA parameters
	{@"SOAMinMS",		    sizeof(long),	 		{@"long"}},
	{@"SOAMaxMS",		    sizeof(long),	 		{@"long"}},
    {@"SOARawCountMS",		sizeof(long),	    	{@"long"}},
  // {@"useZeroLong",	    sizeof(long),	    	{@"long"}},

//

	
	//gren and gray values
    {@"stimColWhiteFract",		              sizeof(float),	 		{@"float"}},
	{@"stimColDimBackGroundFract",		      sizeof(float),	 		{@"float"}},
    {@"stimColGreenFract",		              sizeof(float),	 		{@"float"}},
    {@"stimColDimGreenFract",		          sizeof(float),	 		{@"float"}},
    {@"grayBackGroundFract",		          sizeof(float),	 		{@"float"}},
	{@"usePiFourthRotatedStimulusPair",		  sizeof(long),	 	    	{@"long"}},
	
		
//	{@"tries",				sizeof(long),			{@"long"}},
	{@"blockLimit",			sizeof(long),			{@"long"}},
	{@"repetitionsPerBlock",sizeof(long),			{@"long"}},
	{@"rewardJitterPC",		sizeof(long),			{@"long"}},
	{@"blockTrialsDone",	sizeof(long),			{@"long"}},
	{@"blocksDone",			sizeof(long),			{@"long"}},
	
// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"parameters",			sizeof(Parameters),		{@"struct", @"parameters", 1, 0, sizeof(Parameters), parameterDescDef}},
	{@"stimDesc",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"blockDesc",			sizeof(BlockDesc),		{@"struct", @"blockDesc", 1, 0, sizeof(BlockDesc), blockDescDef}},
//	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}}, //not used in my code
// marking the course of each trial

	{@"preStimuli",			0,						{@"no data"}},
    {@"fixGrace",	     	0,						{@"no data"}},

    //{@"blocked",			0,						{@"no data"}},

//	{@"intervalOne",		sizeof(float),			{@"float"}},
//	{@"intervalTwo",		sizeof(float),			{@"float"}},
	{@"intervalOne",		0,						{@"no data"}},
	{@"intervalTwo",		0,						{@"no data"}},

    {@"afterLeverResp1", 	sizeof(long),			{@"long"}},
	{@"leverRelWindow", 	sizeof(long),			{@"long"}},//sma added 19/10/08
	{@"leverResp2",			sizeof(long),			{@"long"}},
	//	[[task dataDoc] putEvent:@"afterLeverResp1" withData:&trial.leverMatchLong];	
	{@"gap",				0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"targetsOn",			0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}},
//	sma added
	{@"leverIsUp",			0,						{@"no data"}},
	{@"leverIsDown",		0,						{@"no data"}},
	{@"fixSpotOn",			0,						{@"no data"}},
    {@"greenStimOneOn",		0,						{@"no data"}},
    {@"greenStimTwoOn",		0,						{@"no data"}},

    {@"frameOn",		    0,						{@"no data"}},

 //   {@"frameOn",		    sizeof(long),			{@"long"}},

//	{@"stimOn",      		0,						{@"no data"}}, //sma addd on 073109
  //  {@"frameZeroOn",		 sizeof(long),			{@"long"}}, 
   // {@"frameNthStimOneOn",	sizeof(long),			{@"long"}}, 
    {@"stimOneOn",          0,			            {@"no data"}},
    {@"stimTwoOn",          0,			            {@"no data"}},

 //   {@"frameIncMS",	    	sizeof(float),			{@"float"}},
  //  {@"monitorIncMS",		sizeof(float),			{@"float"}},
//    {@"eventTimeIncMS",		sizeof(float),			{@"float"}},

    {@"stimOff",	    	0,						{@"no data"}},
   // {@"frameZeroSOAZeroOn", sizeof(long),			{@"long"}}, 
 //  {@"frameZeroSOAZeroOn"  0,			            {@"no data"}},

};

//LLTaskPlugIn	*task = nil;  //JHRM commented on 06/30/08
TOJ				*task = nil;
long			stimType;
BOOL			brokeDuringStim;
BOOL			removeCondition;

@implementation TOJ
+ (Parameters)params
{
	return myParameters;
}

+ (int)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	stimTrainDevice = [[LLITC18StimTrainDevice alloc] initWithDevice:1];
	
// Create on-line display windows

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MSEvents count:(sizeof(MSEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];
  
	behaviorController = [[MSBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];

    eyeXYController = [[MSEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MSSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MSXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
//	[dataController assignTimestampData:leverDataAssignment];// smaJHRM
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kSamplePeriodS target:self 
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];
	[dataDoc addObserver:stateSystem];
	[self updateStimValues];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
	if (actionsMenuItem == nil) {
		actionsMenuItem = [[NSMenuItem alloc] init]; 
		[actionsMenu setTitle:@"Actions"];
		[actionsMenuItem setSubmenu:actionsMenu];
		[actionsMenuItem setEnabled:YES];
	}
	if (settingsMenuItem == nil) {
		settingsMenuItem = [[NSMenuItem alloc] init]; 
		[settingsMenu setTitle:@"Settings"];
		[settingsMenuItem setSubmenu:settingsMenu];
		[settingsMenuItem setEnabled:YES];
	}
}

- (void)dataCollect:(NSTimer *)timer;
{
	NSData *data;
	static BOOL last = NO;
	
	if ((data = [dataController dataOfType:@"eyeXData"]) != nil) {
		[dataDoc putEvent:@"eyeXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeYData"]) != nil) {
		[dataDoc putEvent:@"eyeYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.y = *(short *)([data bytes] + [data length] - sizeof(short));
		currentEyeDeg = [eyeCalibrator degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [dataController dataOfType:@"VBLData"]) != nil) {
		[dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"spikeData"]) != nil) {
		[dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	touchingLever = ([dataController digitalInputBits] & kLeverBit);
	if (touchingLever != last) {
		NSLog(@"TOUCHING %d", touchingLever);
		last = touchingLever;
	}
}
	
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
	if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[stimTrainDevice release];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:behaviorController];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [behaviorController close];
    [behaviorController release];
    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
	
	active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:stateSystem];
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[controlPanel release];
	[taskStatus dealloc];

	[sound200Hz100msSq release];
	[sound200Hz200msSq release];
	[sound200Hz300msSq release];
	[sound200Hz400msSq release];
	[sound200Hz500msSq release];

	[super dealloc];
}

- (void)doControls:(NSNotification *)notification;
{
	if ([[notification name] isEqualToString:LLTaskModeButtonKey]) {
		[self doRunStop:self];
	}
	else if ([[notification name] isEqualToString:LLJuiceButtonKey]) {
		[self doJuice:self];
	}
	if ([[notification name] isEqualToString:LLResetButtonKey]) {
		[self doReset:self];
	}
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:MSRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:MSDoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    requestReset();
}

- (IBAction)doRFMap:(id)sender;
{
	[host performSelector:@selector(switchToTaskWithName:) withObject:@"RFMap"];
}

- (IBAction)doRunStop:(id)sender;
{
	long newMode;
	
    switch ([taskStatus mode]) {
    case kTaskIdle:
		newMode = kTaskRunning;
        break;
    case kTaskRunning:
		newMode = kTaskStopping;
        break;
    case kTaskStopping:
    default:
		newMode = kTaskIdle;
        break;
    }
	[self setMode:newMode];
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSBundle *ourBundle = [NSBundle bundleForClass:[self class]];
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults
//mehdi writing garbage
	[LLSystemUtil registerDefaultsFromFilePath:
			[[NSBundle bundleForClass:[self class]] pathForResource:@"UserDefaults" ofType:@"plist"] defaults:defaults];
	sound200Hz100msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz100msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz200msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz200msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz300msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz300msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz400msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz400msSq" ofType:@"aiff"] 
			byReference:YES];
	sound200Hz500msSq = [[NSSound alloc] 
			initWithContentsOfFile:[ourBundle pathForResource:@"200Hz500msSq" ofType:@"aiff"] 
			byReference:YES];

	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];

// Set up to respond to changes to the values

	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
				options:NSKeyValueObservingOptionNew context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[MSStimuli alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"Microstim" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MSStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MSControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MSControlPanel"];
	[[controlPanel window] setTitle:@"Temporal judgment"];//sma changed on 08/31/09
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"Temporal Order Judgement";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   THis means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	static BOOL tested = NO;
	NSString *key;
	id newValue;
	long longValue;
	float floatValue;
//	long uAPerV;
//	float maxCurrent;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	NSLog(@"keyPath for observer: %@", key);
//	if ([key isEqualTo:MSTriesKey]) {
//		longValue = [defaults integerForKey:MSTriesKey];
//		[dataDoc putEvent:@"tries" withData:&longValue];
//	}
	 if ([key isEqualTo:MSBlockLimitKey]) {
		longValue = [defaults integerForKey:MSBlockLimitKey];
		[dataDoc putEvent:@"blockLimit" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSRepetitionsPerBlockKey]) {
		longValue = [defaults integerForKey:MSRepetitionsPerBlockKey];
		[dataDoc putEvent:@"repetitionsPerBlock" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSRewardJitterPCKey]) {
		longValue = [defaults integerForKey:MSRewardJitterPCKey];
		[dataDoc putEvent:@"rewardJitterPC" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSRespTimeMSKey]) {
		longValue = [defaults integerForKey:MSRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSGapMSKey]) {
		longValue = [defaults integerForKey:MSGapMSKey];
		[dataDoc putEvent:@"gapMS" withData:&longValue];
	//	requestReset();
	}
	else if ([key isEqualTo:MSIntervalMSKey]) {
		longValue = [defaults integerForKey:MSIntervalMSKey];
		[dataDoc putEvent:@"intervalMS" withData:&longValue];
	//	requestReset();
	}
	else if ([key isEqualTo:MSPreintervalMSKey]) {
		longValue = [defaults integerForKey:MSPreintervalMSKey];
		[dataDoc putEvent:@"preIntervalMS" withData:&longValue];
	//	requestReset();
	
	}

	else if ([key isEqualTo:MSMaxPreintervalJitterMSKey]) {
		longValue = [defaults integerForKey:MSMaxPreintervalJitterMSKey];
		[dataDoc putEvent:@"maxPreintervalJitterMS" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSMaxFirstGreenOnJitterMSKey]) {
		longValue = [defaults integerForKey:MSMaxFirstGreenOnJitterMSKey];
		[dataDoc putEvent:@"maxFirstGreenOnJitterMS" withData:&longValue];
	}
	
	else if ([key isEqualTo:MSPostintervalMSKey]) {
		longValue = [defaults integerForKey:MSPostintervalMSKey];
		[dataDoc putEvent:@"postintervalMS" withData:&longValue];
	//	requestReset();
	}
	
	else if ([key isEqualTo:MSSecondPairOnDurMSKey]) {
		longValue = [defaults integerForKey:MSSecondPairOnDurMSKey];
		[dataDoc putEvent:@"secondPairOnDurMS" withData:&longValue];
	//	requestReset();
	}
	
	else if ([key isEqualTo:MSMaxSecondPairOnJitterMSKey]) {
		longValue = [defaults integerForKey:MSMaxSecondPairOnJitterMSKey];
		[dataDoc putEvent:@"maxSecondPairOnJitterMS" withData:&longValue];
//		requestReset();
	}
	
	else if ([key isEqualTo:MSLeverTarget1DurMSKey]) {
		longValue = [defaults integerForKey:MSLeverTarget1DurMSKey];
		[dataDoc putEvent:@"leverTarget1DurMS" withData:&longValue];
	//	requestReset();
	}
	
	else if ([key isEqualTo:MSLeverTarget2DurMSKey]) {
		longValue = [defaults integerForKey:MSLeverTarget2DurMSKey];
		[dataDoc putEvent:@"leverTarget2DurMS" withData:&longValue];
	//	requestReset();
	}			
			
	else if ([key isEqualTo:MSStimRadiusDegKey]) {
		floatValue = [defaults floatForKey:MSStimRadiusDegKey];
		[dataDoc putEvent:@"stimRadiusDeg" withData:&floatValue];
		requestReset();
	}
	
	else if ([key isEqualTo:MSDistDegKey]) {
		floatValue = [defaults floatForKey:MSDistDegKey];
		[dataDoc putEvent:@"distDeg" withData:&floatValue];
		requestReset();
	}
	
	else if ([key isEqualTo:MSStimCenterAzimuthDegKey]) {
		floatValue = [defaults floatForKey:MSStimCenterAzimuthDegKey];
		[dataDoc putEvent:@"stimCenterAzimuthDeg" withData:&floatValue];
	//	requestReset();
	}
	
	else if ([key isEqualTo:MSStimCenterElevDegKey]) {
		floatValue = [defaults floatForKey:MSStimCenterElevDegKey];
		[dataDoc putEvent:@"stimCenterElevDeg" withData:&floatValue];
	//	requestReset();
	}	
	
	else if ([key isEqualTo:MSStimTiltDegKey]) {
		floatValue = [defaults floatForKey:MSStimTiltDegKey];
		[dataDoc putEvent:@"stimTiltDeg" withData:&floatValue];
		requestReset();
	}
	
	
	else if ([key isEqualTo:MSSOAMinMSKey] || 	[key isEqualTo:MSSOAMaxMSKey] )
	{
		[self updateStimValues];
	}
	
	else if ([key isEqualTo:MSSOARawCountKey] || 
			//	[key isEqualTo:MSSOAMinMSKey] ||
			//	[key isEqualTo:MSSOAMaxMSKey] ||
				[key isEqualTo:MSSOAUseZeroKey] ||
				[key isEqualTo:MSSOASpacingTypeKey] || //linear or log
				[key isEqualTo:MSTiltAnglePairFirstKey] || 
				[key isEqualTo:MSTiltAnglePairSecondKey] ||
				[key isEqualTo:MSTiltAnglePairFirstOrSecondKey] ||
				[key isEqualTo:MSRandomFirstMatchOrSecondNonMatchKey]) {
		[self updateStimValues];
	}
	else if ([key isEqualTo:MSSOAArrayKey]) {
		[self updateStimArray];
		NSLog(@"YES, MSSOAArrayKey WAS changed");
	}
}


- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 832;
	displayMode.heightPix =624;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 120;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MSTaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[dataDoc putEvent:@"taskMode" withData:&newMode];
	switch ([taskStatus mode]) {
	case kTaskRunning:
	case kTaskStopping:
		[runStopMenuItem setKeyEquivalent:@"."];
		break;
	case kTaskIdle:
		[runStopMenuItem setKeyEquivalent:@"r"];
		break;
	default:
		break;
	}
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
	if ([taskStatus dataFileOpen] != state) {
		[taskStatus setDataFileOpen:state];
		[defaults setInteger:[taskStatus status] forKey:MSTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			announceEvents();
			[controlPanel displayFileName:[[[dataDoc filePath] lastPathComponent] 
												stringByDeletingPathExtension]];
			[controlPanel setResetButtonEnabled:NO];
		}
		else {
			[controlPanel displayFileName:@""];
			[controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (MSStimuli *)stimuli;
{
	return stimuli;
}


- (void)updateStimArray;
{



	long index;
	NSDictionary *SOADict;
	SOADescription.SOACount = myParameters.SOACount; //sma: SOACount has been added to myParameters in updateStimValues (which always proceeds updateStimArray)
   // trialDesc trial;
	
	NSArray *SOAArray = [defaults objectForKey:MSSOAArrayKey];

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.MSSOAArray"];
	
	for (index = 0; index < myParameters.SOACount; index++) {
		SOADict = [SOAArray objectAtIndex:index];
		SOADescription.SOAValuesMS[index] = [[SOADict valueForKey:@"SOA"] intValue];
	}
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.MSSOAArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

- (void)updateStimValues;
{
	long index;
	long firstPairCoeff;
	long useZeroLong, SOACount;
	float SOARawCountPlusEps;
	BOOL useZero = [defaults boolForKey:MSSOAUseZeroKey];
	BOOL tiltAnglePairFirst = [defaults boolForKey:MSTiltAnglePairFirstKey];
	BOOL tiltAnglePairSecond = [defaults boolForKey:MSTiltAnglePairSecondKey];
	BOOL tiltAnglePairFirstOrSecond = [defaults boolForKey:MSTiltAnglePairFirstOrSecondKey];
//	BOOL RandomFirstMatchOrSecondNonMatch = [defaults boolForKey:MSRandomFirstMatchOrSecondNonMatchKey];
	long SOARawCount = [defaults integerForKey:MSSOARawCountKey]; 
	long stimSpacingType = [defaults integerForKey:MSSOASpacingTypeKey];
	float minSOAMS = [defaults floatForKey:MSSOAMinMSKey];
	float maxSOAMS = [defaults floatForKey:MSSOAMaxMSKey];
	
	float linearSOAInterval = (minSOAMS==maxSOAMS) ? 0.0: (maxSOAMS-minSOAMS)/(SOARawCount-1);
	float logSOAInterval   = (minSOAMS==maxSOAMS) ? 1.0: pow(maxSOAMS/minSOAMS,((float)1/(SOARawCount-1)));
	
	myParameters.linearSOAInterval=linearSOAInterval;
	myParameters.logSOAInterval=logSOAInterval;


	NSMutableDictionary *newDict;
	trial.useZero = useZero;
	
		
	
	//DIALOG KEY WARNINGS
	
	if (useZero==YES) {
		useZeroLong=1;
		SOARawCountPlusEps=SOARawCount + 0.001;
	}
	else {
		useZeroLong=0; 
		SOARawCountPlusEps=SOARawCount;
	}
	SOADescription.useZeroLong=useZeroLong;
	
//calculates SOACount from SOARawCount
	if (tiltAnglePairFirstOrSecond==YES) { // ie I'm using both positive and negative SOAs
	   if (useZero==YES) {
	     SOACount=2*SOARawCount + 1 ;
	   }
	   else {
	     SOACount=2*SOARawCount ;
	   }
	}
	else if (useZero==YES) {
	   SOACount=SOARawCount +1 ;
	}
	else {
		SOACount=SOARawCount;
	}
	
	myParameters.SOACount = SOACount;

	if (tiltAnglePairFirst == YES) {
	   firstPairCoeff=1;
	}
	else if (tiltAnglePairSecond == YES) {
	   firstPairCoeff=-1;
	   }

	NSMutableArray *newArray = [[NSMutableArray alloc] init];	
	for (index = 0; index < SOACount; index++) {
		newDict = [[[NSMutableDictionary alloc] init] autorelease];
	
		
		if (stimSpacingType==0) {//LINEAR SPACING
			if (tiltAnglePairFirstOrSecond==NO) { //only positive OR negative SOAs used
				[newDict setObject:[NSNumber numberWithInt:(firstPairCoeff * ceil(((float)index+1-useZeroLong)/(index+1)) * (minSOAMS + ((index-useZeroLong) *linearSOAInterval)))] forKey:@"SOA"];
			}
			else { //both positive and negative SOAs used
				[newDict setObject:[NSNumber numberWithInt: ((2*floor(index/(SOARawCountPlusEps)) - 1) *ceil(((float)index+1-useZeroLong)/(index+1)) * (minSOAMS + ((index-useZeroLong) % SOARawCount) * linearSOAInterval))] forKey:@"SOA"];
			}
		}
		else { // ie stimSpacingType==0, LOG SPACING
			if (tiltAnglePairFirstOrSecond==NO) { //only positive OR negative SOAs used
				[newDict setObject:[NSNumber numberWithInt: (firstPairCoeff *ceil(((float)index+1-useZeroLong)/(index+1)) * minSOAMS *pow(logSOAInterval,(float)index-useZeroLong))] forKey:@"SOA"];
            }
			else { // both Positive and negative values are used
				[newDict setObject:[NSNumber numberWithInt: ((2*floor(index/(SOARawCountPlusEps)) - 1) *ceil(((float)index+1-useZeroLong)/(index+1)) * minSOAMS * pow(logSOAInterval, ceil(fmod((float)index,SOARawCountPlusEps))-useZeroLong))] forKey:@"SOA"];
			}
		}
		
		[newArray addObject:newDict];

	} 
	
	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.MSSOAArray"];
	[defaults setObject:newArray forKey:MSSOAArrayKey];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.MSSOAArray"
				options:NSKeyValueObservingOptionNew context:nil];
	[newArray release];
	[self updateStimArray];
}
@end
