/*
 *  OS.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "OSStimuli.h"

// ??? Shouldn't need this here.  Should work out a way to get it from other sources.

#define kLLITC18DAVoltageRangeV		10.24				// here, for external projects

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kFirstInterval = 0, kSecondInterval};
enum {kVisualStimulus = 0, kElectricalStimulus, kOpticalStimulus, kStimTypes};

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

extern NSString *OSAcquireMSKey;
extern NSString *OSBlankScreenKey;
extern NSString *OSBlockLimitKey;
extern NSString *OSBreakPunishMSKey;
extern NSString *OSCountBreakKey;
extern NSString *OSColorCuePCKey;
extern NSString *OSFixateKey;
extern NSString *OSFixGraceMSKey;
extern NSString *OSFixSpotSizeDegKey;
extern NSString *OSFixWindowWidthDegKey;
extern NSString *OSIntertrialMSKey;
extern NSString *OSNontargetContrastPCKey;
extern NSString *OSRespSpotSizeDegKey;
extern NSString *OSRespTimeMSKey;
extern NSString *OSRespWindowWidthDegKey;
extern NSString *OSRespWindow0AziKey;
extern NSString *OSRespWindow0EleKey;
extern NSString *OSRespWindow1AziKey;
extern NSString *OSRespWindow1EleKey;
extern NSString *OSRewardFactorKey;
extern NSString *OSRewardJitterPCKey;
extern NSString *OSRewardMSKey;
extern NSString *OSSaccadeTimeMSKey;
extern NSString *OSDoSoundsKey;
extern NSString *OSTooFastMSKey;
extern NSString *OSTriesKey;

// Stimulus settings dialog

extern NSString *OSStimTypeKey;

extern NSString *OSGapMSKey;
extern NSString *OSIntervalMSKey;
extern NSString *OSPostintervalMSKey;
extern NSString *OSPreintervalMSKey;

extern NSString *OSAzimuthDegKey;
extern NSString *OSElevationDegKey;
extern NSString *OSKdlPhiDegKey;
extern NSString *OSKdlThetaDegKey;
extern NSString *OSDirectionDegKey;
extern NSString *OSRadiusDegKey;
extern NSString *OSSigmaDegKey;
extern NSString *OSSpatialFreqCPDKey;
extern NSString *OSSpatialPhaseDegKey;
extern NSString *OSTemporalFreqHzKey;

extern NSString *OSContrastFactorKey;
extern NSString *OSContrastsKey;
extern NSString *OSMaxContrastKey;

extern NSString *OSCurrentsKey;
extern NSString *OSCurrentFactorKey;
extern NSString *OSDAChannelKey;
extern NSString *OSFrequencyHzKey;
extern NSString *OSGateBitKey;
extern NSString *OSDoGateKey;
extern NSString *OSPulseWidthUSKey;
extern NSString *OSMarkerPulseBitKey;
extern NSString *OSDoMarkerPulsesKey;
extern NSString *OSMaxCurrentKey;
extern NSString *OSUAPerVKey;

extern NSString *OSOptLevelsKey;
extern NSString *OSOptLevelFactorKey;
extern NSString *OSOptDAChannelKey;
extern NSString *OSOptFrequencyHzKey;
extern NSString *OSOptGateBitKey;
extern NSString *OSOptDoGateKey;
extern NSString *OSOptPulseWidthUSKey;
extern NSString *OSOptMarkerPulseBitKey;
extern NSString *OSOptDoMarkerPulsesKey;
extern NSString *OSMaxLevelMWKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;
BOOL							resetFlag;
LLScheduleController			*scheduler;
id<LLPulseTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
OSStimuli						*stimuli;
LLTrialBlock					*trialBlock;
long							stimType;
BOOL							brokeDuringStim;

#endif

@class OpticalStim;

OpticalStim						*task;


