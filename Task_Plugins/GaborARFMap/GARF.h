/*
 *  GARF.h
 *  GaborARFMap
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;

// The following should be changed to be unique for each application

typedef NS_ENUM(short, GaborType) {kFirstGabor = 0, kTaskGabor = 0, kMapGabor0, kMapGabor1, kGabors};
typedef NS_ENUM(long, StimForSpike) {kLeftStim = 0, kRightStim, kSpikeStims};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kNullStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke, 
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};
enum {kTargetOnDigitOutCode = 0x0050,
      kFixOnDigitOutCode      = 0x0090,
      kToneOnDigitOutCode     = 0x0400};

#define	kMaxOriChanges      12

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
    short   stimType;
	long	gaborIndex;
	long	sequenceIndex;
	long	stimOnFrame;
	long	stimOffFrame;
    long    frameRendered;
    long    frameRateHz;
	float	orientationChangeDeg;
	float	contrastPC;
	float	azimuthDeg;
	float	elevationDeg;
	float	sigmaDeg;
	float	radiusDeg;
	float	spatialFreqCPD;
	float	directionDeg;
    float   temporalFreqHz;
	long	azimuthIndex;
	long	elevationIndex;
	long	sigmaIndex;
	long	spatialFreqIndex;
	long	directionIndex;
	long	contrastIndex;
    long    temporalFreqIndex;
    long    temporalModulation;
    long    toneIntensity;
    long    toneIntensityIndex;
    long    toneDurationMS;
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
	BOOL	catchTrial;
	long	numTaskStim;
	long	targetIndex;				// index (count) of target in stimulus sequence
	long	targetOnTimeMS;				// time from first stimulus (start of stimlist) to the target
	long	orientationChangeIndex;
	float	orientationChangeDeg;
} TrialDesc;

typedef struct BlockStatus {
	long	changes;
	float	orientationChangeDeg[kMaxOriChanges];
	long	validReps[kMaxOriChanges];
	long	validRepsDone[kMaxOriChanges];
	long	invalidReps[kMaxOriChanges];
	long	invalidRepsDone[kMaxOriChanges];
	long	instructDone;			// number of instruction trials done
	long	instructTrials;			// number of instruction trials to be done
	long	blocksDone;				// number of blocks completed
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
    MapParams    spatialFreqCPD;
    MapParams    sigmaDeg;
    MapParams    contrastPC;
    MapParams    temporalFreqHz;
    MapParams    toneIntensity;
    MapParams    laserIntensity;
} MapSettings;

// put parameters set in the behavior controller

typedef struct BehaviorSetting {
	long	blocks;
	long	intertrialMS;
	long	acquireMS;
	long	fixGraceMS;
	long	fixateMS;
	long	fixateJitterPC;
	long	responseTimeMS;
	long	tooFastMS;
	long	minSaccadeDurMS;
	long	breakPunishMS;
	long	rewardMS;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
} BehaviorSetting;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
	long	stimDurationMS;
	long	stimDurJitterPC;
	long	interStimMS;
	long	interStimJitterPC;
	long	stimLeadMS;
	float	stimSpeedHz;
	long	stimDistribution;
	long	minTargetOnTimeMS;
	long	meanTargetOnTimeMS;
	long	maxTargetOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	short	numberOfSurrounds;
	long	changeScale;
	long	orientationChanges;
	float	maxChangeDeg;
	float	minChangeDeg;
	long	changeRemains;
} StimSetting;

#ifndef	NoGlobals

// Behavior settings dialog

#define kGARFAcquireMSKey            @"GARFAcquireMS"
#define kGARFAlphaTargetDetectionTaskKey @"GARFAlphaTargetDetectionTask"
#define kGARFChangeScaleKey          @"GARFChangeScale"
#define kGARFCatchTrialPCKey         @"GARFCatchTrialPC"
#define kGARFCatchTrialMaxPCKey      @"GARFCatchTrialMaxPC"
#define kGARFCueMSKey                @"GARFCueMS"
#define kGARFErrorTimeoutMSKey       @"GARFErrorTimeoutMS"
#define kGARFFixateMSKey             @"GARFFixateMS"
#define kGARFFixateOnlyKey           @"GARFFixateOnly"
#define kGARFFixJitterPCKey          @"GARFFixJitterPC"
#define kGARFFixWindowWidthDegKey    @"GARFFixWindowWidthDeg"
#define kGARFInstructionTrialsKey    @"GARFInstructionTrials"
#define kGARFIntertrialMSKey         @"GARFIntertrialMS"
#define kGARFPreStimMaxMSKey         @"GARFPreStimMaxMS"
#define kGARFPreStimMinMSKey         @"GARFPreStimMinMS"
#define kGARFMissTimeoutMSKey        @"GARFMissTimeoutMS"
#define kGARFMeanTargetMSKey         @"GARFMeanTargetMS"
#define kGARFNontargetContrastPCKey  @"GARFNontargetContrastPC"
#define kGARFRespSpotSizeDegKey      @"GARFRespSpotSizeDeg"
#define kGARFRespWindowWidthDegKey   @"GARFRespWindowWidthDeg"
#define kGARFRandTaskGaborDirectionKey @"GARFRandTaskGaborDirection"
#define kGARFSaccadeTimeMSKey        @"GARFSaccadeTimeMS"
#define kGARFSettingsCodeKey         @"GARFSettingsCode"
#define kGARFSpike0StimKey           @"GARFSpike0Stim"
#define kGARFSpike1StimKey           @"GARFSpike1Stim"
#define kGARFStimRepsPerBlockKey     @"GARFStimRepsPerBlock"
#define kGARFStimDistributionKey     @"GARFStimDistribution"
#define kGARFTaskStatusKey           @"GARFTaskStatus"
#define kGARFPlaySoundsKey           @"GARFPlaySounds"

// Stimulus Parameters

#define kGARFInterstimJitterPCKey    @"GARFInterstimJitterPC"
#define kGARFInterstimMSKey          @"GARFInterstimMS"
#define kGARFMapInterstimDurationMSKey @"GARFMapInterstimDurationMS"
#define kGARFMappingBlocksKey        @"GARFMappingBlocks"
#define kGARFMapStimDurationMSKey    @"GARFMapStimDurationMS"
#define kGARFStimDurationMSKey       @"GARFStimDurationMS"
#define kGARFStimJitterPCKey         @"GARFStimJitterPC"
#define kGARFOrientationChangesKey   @"GARFOrientationChanges"
#define kGARFMaxDirChangeDegKey      @"GARFMaxDirChangeDeg"
#define kGARFMinDirChangeDegKey      @"GARFMinDirChangeDeg"
#define kGARFChangeRemainKey         @"GARFChangeRemain"
#define kGARFChangeArrayKey          @"GARFChangeArray"
#define kGARFStimTablesKey           @"GARFStimTables"
#define kGARFStimTableCountsKey      @"GARFStimTableCounts"
#define kGARFMapStimContrastPCKey    @"GARFMapStimContrastPC"
#define kGARFMapStimRadiusSigmaRatioKey @"GARFMapStimRadiusSigmaRatio"
#define kGARFTargetAlphaKey          @"GARFTargetAlpha"
#define kGARFTargetRadiusKey         @"GARFTargetRadius"

#define kGARFHideLeftKey             @"GARFHideLeft"
#define kGARFHideRightKey            @"GARFHideRight"
#define kGARFHideLeftDigitalKey      @"GARFHideLeftDigital"
#define kGARFHideRightDigitalKey     @"GARFHideRightDigital"
#define kGARFConvertToGratingKey     @"GARFConvertToGrating"

#define kGARFHideTaskGaborKey        @"GARFHideTaskGabor"
#define kGARFIncludeCatchTrialsinDoneListKey @"GARFIncludeCatchTrialsinDoneList"
#define kGARFMapTemporalModulationKey @"GARFMapTemporalModulation"
#define kGARFConvertToPlaidKey       @"GARFConvertToPlaid"

// Visual Stimulus Parameters

#define kGARFSpatialPhaseDegKey      @"GARFSpatialPhaseDeg"
#define kGARFTemporalFreqHzKey       @"GARFTemporalFreqHz"

// Auditory Stimulus parameters

#define kGARFMapToneDurationMSKey @"GARFMapToneDurationMS"
#define kGARFMapToneDelayMSKey    @"GARFMapToneDelayMS"

// Keys for change array

#define kGARFChangeKey               @"change"
#define kGARFValidRepsKey            @"validReps"
#define kGARFInvalidRepsKey          @"invalidReps"

extern long		argRand;

#import "GARFStimuli.h"
#import "GaborARFMap.h"

extern BlockStatus					blockStatus;
//extern BehaviorSetting				behaviorSetting;
extern MappingBlockStatus			mappingBlockStatus;
extern BOOL							resetFlag;
extern GaborARFMap                   *task;

#endif  /* NoGlobals */
