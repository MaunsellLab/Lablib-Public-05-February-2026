/*
 *  MS.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "MSStimuli.h"

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kFirstInterval = 0, kSecondInterval};
enum {kVisualStimulus = 0, kElectricalStimulus, kStimTypes};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1

#define 	kMaxLevels				16
#define		kMaxHists				16

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
} StimParams;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MSAcquireMSKey;
extern NSString *MSBlankScreenKey;
extern NSString *MSBlockLimitKey;
extern NSString *MSBreakPunishMSKey;
extern NSString *MSCountBreakKey;
extern NSString *MSColorCuePCKey;
extern NSString *MSFixateKey;
extern NSString *MSFixGraceMSKey;
extern NSString *MSFixSpotSizeDegKey;
extern NSString *MSFixWindowWidthDegKey;
extern NSString *MSIntertrialMSKey;
extern NSString *MSNontargetContrastPCKey;
extern NSString *MSRespSpotSizeDegKey;
extern NSString *MSRespTimeMSKey;
extern NSString *MSRespWindowWidthDegKey;
extern NSString *MSRespWindow0AziKey;
extern NSString *MSRespWindow0EleKey;
extern NSString *MSRespWindow1AziKey;
extern NSString *MSRespWindow1EleKey;
extern NSString *MSRewardFactorKey;
extern NSString *MSRewardJitterPCKey;
extern NSString *MSRewardMSKey;
extern NSString *MSSaccadeTimeMSKey;
extern NSString *MSDoSoundsKey;
extern NSString *MSTooFastMSKey;
extern NSString *MSTriesKey;

// Stimulus settings dialog

extern NSString *MSStimTypeKey;

extern NSString *MSGapMSKey;
extern NSString *MSIntervalMSKey;
extern NSString *MSPostintervalMSKey;
extern NSString *MSPreintervalMSKey;

extern NSString *MSAzimuthDegKey;
extern NSString *MSElevationDegKey;
extern NSString *MSKdlPhiDegKey;
extern NSString *MSKdlThetaDegKey;
extern NSString *MSDirectionDegKey;
extern NSString *MSRadiusDegKey;
extern NSString *MSSigmaDegKey;
extern NSString *MSSpatialFreqCPDKey;
extern NSString *MSSpatialPhaseDegKey;
extern NSString *MSTemporalFreqHzKey;

extern NSString *MSContrastFactorKey;
extern NSString *MSContrastsKey;
extern NSString *MSMaxContrastKey;

extern NSString *MSCurrentsKey;
extern NSString *MSCurrentFactorKey;
extern NSString *MSDAChannelKey;
extern NSString *MSFrequencyHzKey;
extern NSString *MSGateBitKey;
extern NSString *MSDoGateKey;
extern NSString *MSPulseWidthUSKey;
extern NSString *MSMarkerPulseBitKey;
extern NSString *MSDoMarkerPulsesKey;
extern NSString *MSMaxCurrentKey;
extern NSString *MSUAPerVKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;
BOOL							resetFlag;
LLScheduleController			*scheduler;
id<LLStimTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
MSStimuli						*stimuli;
LLTrialBlock					*trialBlock;
long							stimType;
BOOL							brokeDuringStim;

#endif

LLTaskPlugIn					*task;


