/*
 *  MSS.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "MSSStimuli.h"

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kFirstInterval = 0, kSecondInterval};
enum {kVisualStimulus = 0, kElectricalStimulus, kStimTypes};
enum {kBlackBackground = 0, kGrayBackground, kWhiteBackground, kTextureBackground};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1

#define		kMaxHists				16
#define kLLITC18DAVoltageRangeV     10.24 

#define k200Hz100msSq     @"200Hz100msSq"
#define k200Hz200msSq     @"200Hz200msSq"
#define k200Hz300msSq     @"200Hz300msSq"
#define k200Hz400msSq     @"200Hz400msSq"
#define k200Hz500msSq     @"200Hz500msSq"

typedef struct {
	long trials;
	float threshold;
	float confidenceInterval;
} QuestResults;

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
} StimParams;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MSSAcquireMSKey;
extern NSString *MSSBlankScreenKey;
extern NSString *MSSBlockLimitKey;
extern NSString *MSSBreakPunishMSKey;
extern NSString *MSSCountBreakKey;
extern NSString *MSSFixateKey;
extern NSString *MSSFixGraceMSKey;
extern NSString *MSSFixSpotSizeDegKey;
extern NSString *MSSFixWindowWidthDegKey;
extern NSString *MSSIntertrialMSKey;
extern NSString *MSSNontargetContrastPCKey;
extern NSString *MSSRespSpotSizeDegKey;
extern NSString *MSSRespTimeMSKey;
extern NSString *MSSRespWindowWidthDegKey;
extern NSString *MSSRespWindow0AziKey;
extern NSString *MSSRespWindow0EleKey;
extern NSString *MSSRespWindow1AziKey;
extern NSString *MSSRespWindow1EleKey;
extern NSString *MSSRewardJitterPCKey;
extern NSString *MSSRewardMSKey;
extern NSString *MSSSaccadeTimeMSKey;
extern NSString *MSSDoSoundsKey;
extern NSString *MSSTooFastMSKey;
extern NSString *MSSTriesKey;

// Staircase settings dialog

extern NSString *MSSTestJitterPCKey;
extern NSString *MSSThresholdGuessKey;
extern NSString *MSSTrialLimitKey;

// Stimulus settings dialog

extern NSString *MSSStimTypeKey;
extern NSString *MSSBackgroundIndexKey;
extern NSString *MSSGapMSKey;
extern NSString *MSSIntervalMSKey;
extern NSString *MSSPostintervalMSKey;
extern NSString *MSSPreintervalMSKey;

extern NSString *MSSAzimuthDegKey;
extern NSString *MSSElevationDegKey;
extern NSString *MSSKdlPhiDegKey;
extern NSString *MSSKdlThetaDegKey;
extern NSString *MSSDirectionDegKey;
extern NSString *MSSRadiusDegKey;
extern NSString *MSSSigmaDegKey;
extern NSString *MSSSpatialFreqCPDKey;
extern NSString *MSSSpatialPhaseDegKey;
extern NSString *MSSTemporalFreqHzKey;

extern NSString *MSSMaxContrastKey;
extern NSString *MSSMinContrastKey;

extern NSString *MSSDAChannelKey;
extern NSString *MSSFrequencyHzKey;
extern NSString *MSSGateBitKey;
extern NSString *MSSDoGateKey;
extern NSString *MSSPulseWidthUSKey;
extern NSString *MSSMarkerPulseBitKey;
extern NSString *MSSDoMarkerPulsesKey;
extern NSString *MSSMaxCurrentKey;
extern NSString *MSSMinCurrentKey;
extern NSString *MSSUAPerVKey;

extern BOOL							resetFlag;
extern LLScheduleController			*scheduler;
extern id<LLStimTrainDevice>		stimTrainDevice;			// Device for electrical stimulation
extern MSSStimuli					*stimuli;
extern long							stimType;
extern BOOL							brokeDuringStim;

#endif

extern LLTaskPlugIn					*task;


