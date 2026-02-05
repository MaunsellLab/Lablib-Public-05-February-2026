/*
 *  HA.h
 *  Experiment
 *
 *  Created by John Maunsell on Sat Feb 01 2003.
 *  Copyright (c) 2005. All rights reserved.
 *
 */
 //	Updated on Feb 14, 2007 to match the new LLState definition

#import "HAStimuli.h"

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

// The following should be changed to be unique for each application

enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel};
enum {kFirstInterval = 0, kSecondInterval};
enum {kSelectStimulus = 0, kInvarStimulus, kStimTypes};

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1

typedef struct {
	long	levels;
	long	testImages;			// number of active stimulus levels
	long	controlImages;		// number of active stimulus levels
	long	targets;		// number of active targets levels
	long	azimuths;
	float	minAzimuthDeg;
	float	maxAzimuthDeg;
	long	elevations;
	float	minElevationDeg;
	float	maxElevationDeg;
	long	sizes;
	float	minSizeDeg;
	float	maxSizeDeg;	
	long	directions;
	float	minDirectionDeg;
	float	maxDirectionDeg;
} StimParams;

/*typedef struct {
	char  *name;
	short index;
	BOOL status;
} ChannelDesc;*/

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *HARewardMSKey;
extern NSString *HASensitivityKey;
extern NSString *HAAcquireMSKey;
extern NSString *HABlockLimitKey;
extern NSString *HABreakPunishMSKey;
extern NSString *HAFixateKey;
extern NSString *HAFixGraceMSKey;
extern NSString *HAFixSpotSizeDegKey;
extern NSString *HAFixWindowWidthDegKey;
extern NSString *HAIntertrialMSKey;
extern NSString *HALeverKey;
extern NSString *HARespTimeMSKey;
extern NSString *HADoSoundsKey;
extern NSString *HATooFastMSKey;
extern NSString *HATriesKey;

// Stimulus settings dialog
extern NSString *HAStimTypeKey;
extern NSString *HAMinTargetMSKey;
extern NSString *HAMaxTargetMSKey;
extern NSString *HAMeanTargetMSKey;

extern NSString *HATestImagesKey;
extern NSString *HAControlImagesKey;
extern NSString *HAImageTargetsKey;
extern NSString *HAInvarStimsKey;
extern NSString *HAInvarTargetsKey;
extern NSString *HATestImagesLoadedKey;
extern NSString *HAControlImagesLoadedKey;
extern NSString *HAImageTargetsLoadedKey;
extern NSString *HAInvarStimsLoadedKey;
extern NSString *HAInvarTargetsLoadedKey;
extern NSString *HAAzimuthsKey;
extern NSString *HAMinAzimuthDegKey;
extern NSString *HAMaxAzimuthDegKey;
extern NSString *HAAzimuthDegKey;
extern NSString *HASizeDegKey;
extern NSString *HASizesKey;
extern NSString *HAMinSizeDegKey;
extern NSString *HAMaxSizeDegKey;
extern NSString *HADirectionDegKey;
extern NSString *HAElevationDegKey;
extern NSString *HAStimulationHzKey;
extern NSString *HAStimulationDutyKey;

// Channels selected
extern NSString *HAChannel1SelectedKey;
extern NSString *HAChannel2SelectedKey;
extern NSString *HAChannel3SelectedKey;
extern NSString *HAChannel4SelectedKey;
extern NSString *HAChannel5SelectedKey;
extern NSString *HAChannel6SelectedKey;
extern NSString *HAChannel7SelectedKey;
extern NSString *HAChannel8SelectedKey;
extern NSString *HAChannel1DescKey;
extern NSString *HAChannel2DescKey;
extern NSString *HAChannel3DescKey;
extern NSString *HAChannel4DescKey;
extern NSString *HAChannel5DescKey;
extern NSString *HAChannel6DescKey;
extern NSString *HAChannel7DescKey;
extern NSString *HAChannel8DescKey;
extern NSString *HAChannel9DescKey;
extern NSString *HAChannel10DescKey;
extern NSString *HAChannel11DescKey;
extern NSString *HAChannel12DescKey;
extern NSString *HAChannel13DescKey;
extern NSString *HAChannel14DescKey;
extern NSString *HAChannel15DescKey;
extern NSString *HAChannel16DescKey;
extern NSString *HAMessageNoteKey;

extern NSString *HAIntervalMSKey;
extern NSString *HAPostintervalMSKey;
extern NSString *HAPreintervalMSKey;

NSSound							*sound200Hz100msSq;
NSSound							*sound200Hz200msSq;
NSSound							*sound200Hz300msSq;
NSSound							*sound200Hz400msSq;
NSSound							*sound200Hz500msSq;
BOOL							resetFlag;
LLScheduleController			*scheduler;
//id<LLStimTrainDevice>			stimTrainDevice;			// Device for electrical stimulation 
HAStimuli						*stimuli;
LLTrialBlock					*trialBlock;
BOOL							intervalStop;
long							stimType;
BOOL							brokeDuringStim;

#endif

LLTaskPlugIn					*task;


