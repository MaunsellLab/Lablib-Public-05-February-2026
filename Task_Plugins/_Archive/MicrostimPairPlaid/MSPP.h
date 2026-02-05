/*
 *  MSPP.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */

#import "MSPPStimuli.h"
#import "MSPPDigitalOut.h"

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

extern NSString *MSPPAcquireMSKey;
extern NSString *MSPPBlankScreenKey;
extern NSString *MSPPBlockLimitKey;
extern NSString *MSPPBreakPunishMSKey;
extern NSString *MSPPCountBreakKey;
extern NSString *MSPPColorCuePCKey;
extern NSString *MSPPEyeFilterWeightKey;
extern NSString *MSPPFixateKey;
extern NSString *MSPPFixGraceMSKey;
extern NSString *MSPPFixSpotSizeDegKey;
extern NSString *MSPPFixWindowWidthDegKey;
extern NSString *MSPPIntertrialMSKey;
extern NSString *MSPPIntervalProbKey;
extern NSString *MSPPKeyResponsesKey;
extern NSString *MSPPStimLocBiasFactorKey;
extern NSString *MSPPNontargetContrastPCKey;
extern NSString *MSPPRespSpotSizeDegKey;
extern NSString *MSPPRespTimeMSKey;
extern NSString *MSPPRespWindowWidthDegKey;
extern NSString *MSPPRespWindow0AziKey;
extern NSString *MSPPRespWindow0EleKey;
extern NSString *MSPPRespWindow1AziKey;
extern NSString *MSPPRespWindow1EleKey;
extern NSString *MSPPRewardFactorKey;
extern NSString *MSPPRewardJitterPCKey;
extern NSString *MSPPRewardMSKey;
extern NSString *MSPPSaccadeTimeMSKey;
extern NSString *MSPPDoSoundsKey;
extern NSString *MSPPTooFastMSKey;
extern NSString *MSPPTriesKey;

// Stimulus settings dialog

extern NSString *MSPPStimTypeKey;

extern NSString *MSPPGapMSKey;
extern NSString *MSPPIntervalMSKey;
extern NSString *MSPPPostintervalMSKey;
extern NSString *MSPPPreintervalMSKey;

extern NSString *MSPP0AzimuthDegKey;
extern NSString *MSPP0ElevationDegKey;
extern NSString *MSPP0KdlPhiDegKey;
extern NSString *MSPP0KdlThetaDegKey;
extern NSString *MSPP0DirectionDegKey;
extern NSString *MSPP0RadiusDegKey;
extern NSString *MSPP0SigmaDegKey;
extern NSString *MSPP0SpatialFreqCPDKey;
extern NSString *MSPP0SpatialPhaseDegKey;
extern NSString *MSPP0TemporalFreqHzKey;

extern NSString *MSPP1AzimuthDegKey;
extern NSString *MSPP1ElevationDegKey;
extern NSString *MSPP1KdlPhiDegKey;
extern NSString *MSPP1KdlThetaDegKey;
extern NSString *MSPP1DirectionDegKey;
extern NSString *MSPP1RadiusDegKey;
extern NSString *MSPP1SigmaDegKey;
extern NSString *MSPP1SpatialFreqCPDKey;
extern NSString *MSPP1SpatialPhaseDegKey;
extern NSString *MSPP1TemporalFreqHzKey;

extern NSString *MSPP0ContrastFactorKey;
extern NSString *MSPP0ContrastsKey;
extern NSString *MSPP0MaxContrastKey;

extern NSString *MSPP1ContrastFactorKey;
extern NSString *MSPP1ContrastsKey;
extern NSString *MSPP1MaxContrastKey;

extern NSString *MSPP2ContrastKey;
extern NSString *MSPP2DirectionDegKey;
extern NSString *MSPP2SpatialFreqCPDKey;
extern NSString *MSPP2TemporalFreqHzKey;

extern NSString *MSPP0CurrentsKey;
extern NSString *MSPP0CurrentFactorKey;
extern NSString *MSPP0DAChannelKey;
extern NSString *MSPP0MaxCurrentKey;

extern NSString *MSPP1CurrentsKey;
extern NSString *MSPP1CurrentFactorKey;
extern NSString *MSPP1DAChannelKey;
extern NSString *MSPP1MaxCurrentKey;

extern NSString *MSPPFrequencyHzKey;
extern NSString *MSPPGateBitKey;
extern NSString *MSPPDoGateKey;
extern NSString *MSPPDoMarkerPulsesKey;
extern NSString *MSPPPulseWidthUSKey;
extern NSString *MSPPMarkerPulseBitKey;
extern NSString *MSPPUAPerVKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;

BOOL							brokeDuringStim;
MSPPDigitalOut					*digitalOut;
BOOL							resetFlag;
LLScheduleController			*scheduler;
long							selectedInterval;
id<LLPulseTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
MSPPStimuli						*stimuli;
LLTrialBlock					*trialBlock;
long							stimType;

#endif

LLTaskPlugIn					*task;

//List of codes for cerebus timestamps
#define 	CER_MSPP_trial_start 0x0001 	
#define 	CER_MSPP_plaid_start 0x0002 	
#define 	CER_MSPP_stim0_start 0x0003 	
#define 	CER_MSPP_stim1_start 0x0004 	
#define 	CER_MSPP_trial_end 0x0005 	

extern long trial_tally_this_file; //To keep track of trials for given file

//KG hack for tracking total juice reward
extern long   total_juice_for_session_ms;

