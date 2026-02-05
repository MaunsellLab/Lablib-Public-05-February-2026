/*
 *  MSP.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "MSPStimuli.h"

#define kLLITC18DAVoltageRangeV		10.24				// here, for external projects

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kVisualStimulus = 0, kElectricalStimulus, kStimTypes};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1

#define 	kMaxLevels				16
#define		kMaxHists				16
#define		kMaxStim				2

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value
	float   factor;				// factor between values
} StimParams;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *MSPAcquireMSKey;
extern NSString *MSPBlankScreenKey;
extern NSString *MSPBlockLimitKey;
extern NSString *MSPBreakPunishMSKey;
extern NSString *MSPCountBreakKey;
extern NSString *MSPColorCuePCKey;
extern NSString *MSPEyeFilterWeightKey;
extern NSString *MSPFixateKey;
extern NSString *MSPFixGraceMSKey;
extern NSString *MSPFixSpotSizeDegKey;
extern NSString *MSPFixWindowWidthDegKey;
extern NSString *MSPIntertrialMSKey;
extern NSString *MSPIntervalProbKey;
extern NSString *MSPKeyResponsesKey;
extern NSString *MSPStimLocBiasFactorKey;
extern NSString *MSPNontargetContrastPCKey;
extern NSString *MSPRespSpotSizeDegKey;
extern NSString *MSPRespTimeMSKey;
extern NSString *MSPRespWindowWidthDegKey;
extern NSString *MSPRespWindow0AziKey;
extern NSString *MSPRespWindow0EleKey;
extern NSString *MSPRespWindow1AziKey;
extern NSString *MSPRespWindow1EleKey;
extern NSString *MSPRewardFactorKey;
extern NSString *MSPRewardJitterPCKey;
extern NSString *MSPRewardMSKey;
extern NSString *MSPSaccadeTimeMSKey;
extern NSString *MSPDoSoundsKey;
extern NSString *MSPTooFastMSKey;
extern NSString *MSPTriesKey;

// Stimulus settings dialog

extern NSString *MSPStimTypeKey;

extern NSString *MSPGapMSKey;
extern NSString *MSPIntervalMSKey;
extern NSString *MSPPostintervalMSKey;
extern NSString *MSPPreintervalMSKey;

extern NSString *MSP0AzimuthDegKey;
extern NSString *MSP0ElevationDegKey;
extern NSString *MSP0KdlPhiDegKey;
extern NSString *MSP0KdlThetaDegKey;
extern NSString *MSP0DirectionDegKey;
extern NSString *MSP0RadiusDegKey;
extern NSString *MSP0SigmaDegKey;
extern NSString *MSP0SpatialFreqCPDKey;
extern NSString *MSP0SpatialPhaseDegKey;
extern NSString *MSP0TemporalFreqHzKey;

extern NSString *MSP1AzimuthDegKey;
extern NSString *MSP1ElevationDegKey;
extern NSString *MSP1KdlPhiDegKey;
extern NSString *MSP1KdlThetaDegKey;
extern NSString *MSP1DirectionDegKey;
extern NSString *MSP1RadiusDegKey;
extern NSString *MSP1SigmaDegKey;
extern NSString *MSP1SpatialFreqCPDKey;
extern NSString *MSP1SpatialPhaseDegKey;
extern NSString *MSP1TemporalFreqHzKey;

extern NSString *MSP0ContrastFactorKey;
extern NSString *MSP0ContrastsKey;
extern NSString *MSP0MaxContrastKey;

extern NSString *MSP1ContrastFactorKey;
extern NSString *MSP1ContrastsKey;
extern NSString *MSP1MaxContrastKey;

extern NSString *MSP2ContrastKey;
extern NSString *MSP2SpatialFreqCPDKey;
extern NSString *MSP2DirectionDegKey;

extern NSString *MSP0CurrentsKey;
extern NSString *MSP0CurrentFactorKey;
extern NSString *MSP0DAChannelKey;
extern NSString *MSP0MaxCurrentKey;

extern NSString *MSP1CurrentsKey;
extern NSString *MSP1CurrentFactorKey;
extern NSString *MSP1DAChannelKey;
extern NSString *MSP1MaxCurrentKey;

extern NSString *MSPFrequencyHzKey;
extern NSString *MSPGateBitKey;
extern NSString *MSPDoGateKey;
extern NSString *MSPDoMarkerPulsesKey;
extern NSString *MSPPulseWidthUSKey;
extern NSString *MSPMarkerPulseBitKey;
extern NSString *MSPUAPerVKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;
BOOL							resetFlag;
LLScheduleController			*scheduler;
long							selectedInterval;
id<LLPulseTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
MSPStimuli						*stimuli;
LLTrialBlock					*trialBlock;
long							stimType;
BOOL							brokeDuringStim;

#endif

LLTaskPlugIn					*task;

//KG hack for tracking total juice reward
extern long                     total_juice_for_session_ms;

