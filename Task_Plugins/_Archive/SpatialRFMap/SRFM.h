/*
 *  SRFM.h
 *  SpatialRFMap
 *
 *  Created by John Maunsell on 12/25/04.
 *  Copyright 2004. All rights reserved.
 *
 */

#import "SRFMStimuli.h"
#import "SRFMStateSystem.h"
#import "SRFMStimListController.h"

enum {kGaborStim = 0, kDotsStim, kStimTypes};
enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kDirectionTask = 0, kSpatialFreqTask, kTemporalFreqTask, kSpatialRFTask, kSpeedTask, kTaskTypes};
enum {kPlexonTrialStart = 1, kPlexonFixate, kPlexonVisualStimOn, kPlexonVisualStimOff, kPlexonTrialEnd};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1
#define		kMaxHists				(kTaskTypes + 2)
#define		kPhi					3.14159265


typedef struct {
	long	stimIndex;
	double	stimAzi;
	double	stimEle;
	double	stimDirection;
	double  stimSpeed;
	double	stimSF;
	double	stimTF;
	long	stimStateRows;
	long	stimStateEach;
} SRFMStimParams;

// Behavior settings
extern NSString *SRFMBlocksNumKey;
extern NSString *SRFMAcquireMSKey;
extern NSString *SRFMDoFixateKey;
extern NSString *SRFMDoSoundsKey;
extern NSString *SRFMFixateMSKey;
extern NSString *SRFMFixateJitterPCKey;
extern NSString *SRFMFixWindowWidthDegKey;
extern NSString *SRFMIntertrialMSKey;
extern NSString *SRFMRewardMSKey;
extern NSString *SRFMFixSpotColorKey;
extern NSString *SRFMTaskModeKey;

// Stimulus settings
extern NSString *SRFMStimTypeKey;
extern NSString *SRFMTaskTypeKey;
extern NSString *SRFMDisplayModeKey;

extern NSString *SRFMPreIntervalMSKey;
extern NSString *SRFMStimDurMSKey;
extern NSString *SRFMInterIntervalMSKey;
extern NSString *SRFMAzimuthRFDegKey;
extern NSString *SRFMDotsDirectionDegKey;
extern NSString *SRFMDotsSpeedDPSKey;
extern NSString *SRFMElevationRFDegKey;
extern NSString *SRFMGaborDirectionDegKey;
extern NSString *SRFMGaborSpatialFreqCPDKey;
extern NSString *SRFMGaborTemporalFreqHzKey;
extern NSString *SRFMGaborSigmaDegKey;
extern NSString *SRFMGaborRadiusDegKey;

extern NSString *SRFMDirectionDegKey;
extern NSString *SRFMTemporalFreqHzKey;
extern NSString *SRFMSpatialFreqCPDKey;

extern NSString *SRFMNumOfDirKey;
extern NSString *SRFMDirMinDegKey;
extern NSString *SRFMDirMaxDegKey;
extern NSString *SRFMNumOfSpeedsKey;
extern NSString *SRFMSpeedMaxDPSKey;
extern NSString *SRFMSpeedMinDPSKey;
extern NSString *SRFMNumOfSpatialFreqKey;
extern NSString *SRFMSpatialFreqMinKey;
extern NSString *SRFMSpatialFreqMaxKey;
extern NSString *SRFMNumOfTempFreqKey;
extern NSString *SRFMTempFreqMinKey;
extern NSString *SRFMTempFreqMaxKey;
extern NSString *SRFMNumOfPresentPRowKey;
extern NSString *SRFMNumOfRowsKey;
extern NSString *SRFMBetweenRowsKey;
extern NSString *SRFMRangeDegKey;
extern NSString *SRFMPresentationSeqKey;

extern BOOL	resetFlag;
extern BOOL	initListFlag;
extern BOOL	dirFlag;
extern BOOL	speedFlag;
extern BOOL	sfFlag;
extern BOOL	tfFlag;
extern BOOL	srfFlag;

@class SRFMDigitalOut;
@class SRFMStimuli;

extern SRFMDigitalOut			*digitalOut;
extern LLTaskPlugIn				*task;
extern LLScheduleController		*scheduler;
extern SRFMStimListController	*stimlistcontrol;
extern SRFMStimuli				*stimuliSRFM;
