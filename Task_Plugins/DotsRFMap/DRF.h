/*
 *  DRF.h
 *  DotsRFMap
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;

// The following should be changed to be unique for each application

typedef NS_ENUM (long, DirType) {kPrefDir = 0, kNullDir, kNumDirTypes};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kNullStim = 0, kValidStim};

#define kMaxCohStep         6           // max number of coherence steps

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
	long	    sequenceIndex;
	long	    stimOnFrame;
	long	    stimOffFrame;
    long        frameRendered;
    long        frameRateHz;
	float	    cohChangePC;
	float	    azimuthDeg;
	float	    elevationDeg;
	float	    directionDeg;
	float	    speedDPS;
	float	    radiusDeg;
	long	    azimuthIndex;
	long	    elevationIndex;
	long	    directionIndex;
	long	    speedIndex;
	long	    radiusIndex;
} StimDesc;

typedef struct TrialDesc {
    long    preStimMS;          // fixation before mapping stimuli start
    long    fixateMS;           // fixation during mapping stimuli
    float   driftDirDeg;        // dot drift direction
} TrialDesc;

typedef struct BlockStatus {
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct MappingBlockStatus {
	long	stimDone;				// number of stim done in this block
	long	stimLimit;				// number of stim in block
	long	blocksDone;				// number of blocks completed
	long	blockLimit;				// number of blocks before stopping
} MappingBlockStatus;

typedef struct  MapParams {
    long    n;                      // number of different conditions
    float   minValue;               // smallest value tested
    float   maxValue;               // largest value tested
} MapParams;

typedef struct  MapSettings {
    MapParams    azimuthDeg;
    MapParams    elevationDeg;
    MapParams    directionDeg;
    MapParams    speedDPS;
    MapParams    radiusDeg;
} MapSettings;

// put parameters set in the behavior controller

typedef struct BehaviorSetting {
	long	blocks;
	long	intertrialMS;
	long	acquireMS;
	long	fixGraceMS;
	long	fixateMS;
	long	responseTimeMS;
	long	tooFastMS;
	long	minSaccadeDurMS;
	long	breakPunishMS;
	long	rewardMS;
	float	fixWinWidthDeg;
} BehaviorSetting;

#ifndef	NoGlobals

// Behavior settings dialog

#define kDRFAcquireMSKey            @"DRFAcquireMS"
#define kDRFErrorTimeoutMSKey       @"DRFErrorTimeoutMS"
#define kDRFFixateOnlyKey           @"DRFFixateOnly"
#define kDRFFixWindowWidthDegKey    @"DRFFixWindowWidthDeg"
#define kDRFInstructionTrialsKey    @"DRFInstructionTrials"
#define kDRFIntertrialMSKey         @"DRFIntertrialMS"
#define kDRFMissTimeoutMSKey        @"DRFMissTimeoutMS"
#define kDRFReactMSKey              @"DRFReactMS"
#define kDRFSettingsCodeKey         @"DRFSettingsCode"
#define kDRFSpikeChannelKey         @"DRFSpikeChannel"
#define kDRFStimRepsPerBlockKey     @"DRFStimRepsPerBlock"
#define kDRFStimDistributionKey     @"DRFStimDistribution"
#define kDRFTaskStatusKey           @"DRFTaskStatus"

// Stimulus Parameters
#define kDRFBlockLimitKey           @"DRFBlockLimit"
#define kDRFInterstimJitterPCKey    @"DRFInterstimJitterPC"
#define kDRFInterstimMSKey          @"DRFInterstimMS"
#define kDRFMapInterstimDurMSKey    @"DRFMapInterstimDurMS"
#define kDRFMappingBlocksKey        @"DRFMappingBlocks"
#define kDRFMapStimDurationMSKey    @"DRFMapStimDurationMS"
#define kDRFPreStimMaxMSKey         @"DRFPreStimMaxMS"
#define kDRFMapStimPerTrialKey      @"DRFMapStimPerTrial"
#define kDRFStimDurationMSKey       @"DRFStimDurationMS"
#define kDRFStimJitterPCKey         @"DRFStimJitterPC"
#define kDRFNumDecStepsKey          @"DRFNumDecSteps"
#define kDRFNumIncStepsKey          @"DRFNumIncSteps"
#define kDRFStimTablesKey           @"DRFStimTables"
#define kDRFStimTableCountsKey      @"DRFStimTableCounts"
#define kDRFMapStimContrastPCKey    @"DRFMapStimContrastPC"

// Visual Stimulus Parameters

#define kDRFSpatialPhaseDegKey      @"DRFSpatialPhaseDeg"
#define kDRFTemporalFreqHzKey       @"DRFTemporalFreqHz"

// Keys for change array

#define kDRFChangeKey               @"change"
#define kDRFValidRepsKey            @"validReps"
#define kDRFInvalidRepsKey          @"invalidReps"

#import "DotsRFMap.h"

extern DotsRFMap                   *task;

#endif  /* NoGlobals */
