/*
 *  MTN.h
 *  MTNAN
 *
 *  Copyright 2006-2022 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kNumEOTDisplayed    6
#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha, was 0.6321)
#define kStimPerLocation    (kRFStimTypes * kRFStimTypes)

#define kBlankPair          (kStimPerBlock - 1)
#define kNumContrasts       3           // Visible plus 0%
#define kNumDirections      6
#define kNumRFLocations     2
#define kNumVisContrasts    (kNumContrasts - 1)
#define kNumVisPairs        ((kNumVisContrasts * kNumDirections) * (kNumVisContrasts * kNumDirections))
#define kNumVisSingles      (kNumDirections * kNumVisContrasts)
#define kStimPerBlock       (((kNumVisContrasts * kNumDirections) + 1) * ((kNumVisContrasts * kNumDirections) + 1))

// Required global defines

#define kMTNNoStaircaseKey          @"MTNNoStaircase"

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ExtendedEOTType) {kEOTEarly = kEOTTypes, kExtendedEOTTypes};
typedef NS_ENUM (long, LocType) {kRFGabor0 = 0, kRFGabor1, kTaskGabor, kNumLocations};
typedef NS_ENUM (short, ListType)  {kNilStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding, kListTypes};
typedef NS_ENUM (short, RFStimType) {kNoStim = 0, kNullStim, kPrefStim, kRFStimTypes};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
enum {kRewardFixed = 0, kRewardVariable};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke,
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};

typedef struct StimDesc {
    ListType listType;                     // list type (valid, target, padding, etc.)
    RFStimType stimType;                   // stim type (pref, null, or intermediate)
    short   stimLoc;                       // which of kNumLocations
    short   stimIndex;
    short   contIndex;
    short   dirIndex;
	long	stimOnFrame;
	long	stimOffFrame;
	float	azimuthDeg;
	float	elevationDeg;
    float   directionDeg;                  // direction at each location
    float   contrast;                      // contrast value at each location
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
	BOOL	catchTrial;
    LocType attendLoc;                      // location cued for attention
    LocType targetLoc;                      // location of the target
    long    targetIndex;                    // position of target in stimulus sequence
	long	targetOnTimeMS;				    // time from first stimulus (start of stimlist) to the target
    long    numTaskStim;                    // number of stimuli in task stimList
	float	directionChangeDeg;
} TrialDesc;

typedef struct BlockStatus {
	long	instructTrials;			        // number of instruction trials to be done
    long    instructDone;                   // number of instruction trials done
    long    stimPerBlock;                   // number of stimuli in each block
    long    stimRemainingInBlock;           // number of stimuli done in the current block
    long    blocksDone;
    long    blockLimit;
} BlockStatus;

typedef struct {
    BOOL valid;
    long trials;
    float threshold;
    float confidenceInterval;
} QuestResults;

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
	long	interStimMS;
	long	interStimJitterMS;
	long	stimLeadMS;
	float	stimSpeedHz;
	long	stimDistribution;
	long	minTargetOnTimeMS;
	long	meanTargetOnTimeMS;
	long	maxTargetOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
    float   gaborSepDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	long	changeRemains;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

#define kMTNAcquireMSKey            @"MTNAcquireMS"
#define kMTNBlockLimitKey           @"MTNBlockLimit"
#define kMTNCatchTrialPCKey         @"MTNCatchTrialPC"
#define kMTNErrorTimeoutMSKey       @"MTNErrorTimeoutMS"
#define kMTNFixateMSKey             @"MTNFixateMS"
#define kMTNFixJitterPCKey          @"MTNFixJitterPC"
#define kMTNFixWindowWidthDegKey    @"MTNFixWindowWidthDeg"
#define kMTNInstructionTrialsKey    @"MTNInstructionTrials"
#define kMTNIntertrialMSKey         @"MTNIntertrialMS"
#define kMTNMinPreStimMSKey         @"MTNMinPreStimMS"
#define kMTNMissTimeoutMSKey        @"MTNMissTimeoutMS"
#define kMTNMaxPreStimMSKey         @"MTNMaxPreStimMS"
#define kMTNMeanTargetMSKey         @"MTNMeanTargetMS"
#define kMTNNontargetContrastPCKey  @"MTNNontargetContrastPC"
#define kMTNRespWindowWidthDegKey   @"MTNRespWindowWidthDeg"
#define kMTNSaccadeTimeMSKey        @"MTNSaccadeTimeMS"
#define kMTNStimDistributionKey     @"MTNStimDistribution"
#define kMTNTaskStatusKey           @"MTNTaskStatus"

// Stimulus Parameters
#define kMTNAllVisibleKey           @"MTNAllVisible"
#define kMTNChangeRemainKey         @"MTNChangeRemain"
#define kMTNChangeArrayKey          @"MTNChangeArray"
#define kMTNChangePersistsKey       @"MTNChangePersists"
#define kMTNDirChangeDegKey         @"MTNDirChangeDeg"
#define kMTNGaborSepDegKey          @"MTNGaborSepDeg"
#define kMTNHighContrastPCKey       @"MTNHighContrastPC"
#define kMTNInterstimJitterTauMSKey @"MTNInterstimJitterTauMS"
#define kMTNInterstimMSKey          @"MTNInterstimMS"
#define kMTNLowContrastPCKey        @"MTNLowContrastPC"
#define kMTNMaxDirChangeDegKey      @"MTNMaxDirChangeDeg"
#define kMTNMinDirChangeDegKey      @"MTNMinDirChangeDeg"
#define kMTNNoStaircaseKey          @"MTNNoStaircase"
#define kMTNRelDistContrastKey      @"MTNRelDistContrast"
#define kMTNRFAzimuthDegKey         @"MTNRFAzimuthDeg"
#define kMTNRFElevationDegKey       @"MTNRFElevationDeg"
#define kMTNRFStimLeadMSKey         @"MTNRFStimLeadMS"
#define kMTNRFStimDurMSKey          @"MTNRFStimDurMS"
#define kMTNRFInterstimDurMSKey     @"MTNRFInterstimDurMS"
#define kMTNRoundedTimeMSKey        @"MTNRoundedTimeMS"
#define kMTNStimDurationMSKey       @"MTNStimDurationMS"
#define kMTNStimLeadMSKey           @"MTNStimLeadMS"
#define kMTNStimRepsPerLocationKey  @"MTNStimRepsPerLocation"
#define kMTNStimTablesKey           @"MTNStimTables"
#define kMTNStimTableCountsKey      @"MTNStimTableCounts"
#define kMTNTargetDisplayMSKey      @"MTNTargetDisplayMS"
#define kMTNTaskAzimuthDegKey       @"MTNTaskAzimuthDeg"
#define kMTNTaskElevationDegKey     @"MTNTaskElevationDeg"

#import "MTNStimuli.h"
#import "MTNAN.h"

extern short                stimDone[kNumContrasts][kNumContrasts][kNumDirections][kNumDirections];
extern BOOL				    resetFlag;
extern MTNAN                *task;

#endif  /* NoGlobals */
