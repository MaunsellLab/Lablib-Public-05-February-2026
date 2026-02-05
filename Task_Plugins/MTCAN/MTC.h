/*
 *  MTC.h
 *  MTCAN
 *
 *  Copyright 2006-2022 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kNumEOTDisplayed    6
#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha)
//#define kQuestCriterion   0.6321       // performance level considered to be threshold (alpha)
#define kStimPerLocation    (kRFStimTypes * kRFStimTypes)

#define kMTCNoStaircaseKey          @"MTCNoStaircase"

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ExtendedEOTType) {kEOTEarly = kEOTTypes, kExtendedEOTTypes};
typedef NS_ENUM (long, LocType) {kGabor0 = 0, kGabor1, kGaborFar, kNumLocations};
typedef NS_ENUM (short, ListType)  {kNilStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding, kListTypes};
typedef NS_ENUM (short, RFStimType) {kNoStim = 0, kNullStim, kPrefStim, kRFStimTypes};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
enum {kRewardFixed = 0, kRewardVariable};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke,
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};

typedef struct StimDesc {
    ListType listTypes[kNumLocations];        // list type (valid, target, padding, etc.)
    RFStimType stimTypes[kNumLocations];      // stim type (pref, null, or intermediate)
	long	stimOnFrame;
	long	stimOffFrame;
	float	azimuthDeg[kNumLocations];
	float	elevationDeg[kNumLocations];
    float   directionsDeg[kNumLocations];   // direction at each location
    float   contrasts[kNumLocations];       // contrast value at each location
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;
	BOOL	catchTrial;
    LocType attendLoc;                      // location cued for attention
    LocType targetLoc;                      // location of the target
    long    targetIndex;                    // position of target in stimulus sequence
	long	targetOnTimeMS;				    // time from first stimulus (start of stimlist) to the target
    long    numStim;                        // number of stimuli in stimList
	float	directionChangeDeg;
} TrialDesc;

typedef struct BlockStatus {
	long	instructTrials;			        // number of instruction trials to be done
    long    stimPerLocation;                // reps of each stimulus at one location before changing location
    long    blockLimit;
    long    attendLoc;                      // currently cued site
    long    instructDone;                   // number of instruction trials done
    short   stimDone[kNumLocations][kStimPerLocation];  // number of stimuli done in the current block
    long    locationsDone;                  // number of blocks to complete at one location before moving to another
    long    blocksDone;
} BlockStatus;

typedef struct {
    BOOL valid;
    LocType location;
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
    float   respWinWidthDeg;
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

#define kMTCAcquireMSKey            @"MTCAcquireMS"
#define kMTCAllowShortKey           @"MTCAllowShort"
#define kMTCBlockLimitKey           @"MTCBlockLimit"
#define kMTCCatchTrialPCKey         @"MTCCatchTrialPC"
#define kMTCErrorTimeoutMSKey       @"MTCErrorTimeoutMS"
#define kMTCFixateMSKey             @"MTCFixateMS"
#define kMTCFixJitterPCKey          @"MTCFixJitterPC"
#define kMTCFixWindowWidthDegKey    @"MTCFixWindowWidthDeg"
#define kMTCInstructionTrialsKey    @"MTCInstructionTrials"
#define kMTCIntertrialMSKey         @"MTCIntertrialMS"
#define kMTCMinPreStimMSKey         @"MTCMinPreStimMS"
#define kMTCMissTimeoutMSKey        @"MTCMissTimeoutMS"
#define kMTCMaxPreStimMSKey         @"MTCMaxPreStimMS"
#define kMTCMeanTargetMSKey         @"MTCMeanTargetMS"
#define kMTCNontargetContrastPCKey  @"MTCNontargetContrastPC"
#define kMTCRespWindowWidthDegKey   @"MTCRespWindowWidthDeg"
#define kMTCSaccadeTimeMSKey        @"MTCSaccadeTimeMS"
#define kMTCStimPerLocationKey      @"MTCStimPerLocation"
#define kMTCStimDistributionKey     @"MTCStimDistribution"
#define kMTCTaskStatusKey           @"MTCTaskStatus"

// Stimulus Parameters
#define kMTCAllVisibleKey           @"MTCAllVisible"
#define kMTCChangeRemainKey         @"MTCChangeRemain"
#define kMTCChangeArrayKey          @"MTCChangeArray"
#define kMTCChangePersistsKey       @"MTCChangePersists"
#define kMTCDirChangeRF0DegKey      @"MTCDirChangeRF0Deg"
#define kMTCDirChangeRF1DegKey      @"MTCDirChangeRF1Deg"
#define kMTCDirChangeFarDegKey      @"MTCDirChangeFarDeg"
#define kMTCDirectionDegKey         @"MTCDirectionDeg"
#define kMTCGaborSepDegKey          @"MTCGaborSepDeg"
#define kMTCInterstimJitterTauMSKey @"MTCInterstimJitterTauMS"
#define kMTCInterstimMSKey          @"MTCInterstimMS"
#define kMTCInvalidTrialPCKey       @"MTCInvalidTrialPC"
#define kMTCMaxDirChangeDegKey      @"MTCMaxDirChangeDeg"
#define kMTCMinDirChangeDegKey      @"MTCMinDirChangeDeg"
#define kMTCRelDistContrastKey      @"MTCRelDistContrast"
#define kMTCRFAzimuthDegKey         @"MTCRFAzimuthDeg"
#define kMTCRFElevationDegKey       @"MTCRFElevationDeg"
#define kMTCRoundedTimeMSKey        @"MTCRoundedTimeMS"
#define kMTCStimDurationMSKey       @"MTCStimDurationMS"
#define kMTCStimLeadMSKey           @"MTCStimLeadMS"
#define kMTCStimRepsPerLocationKey  @"MTCStimRepsPerLocation"
#define kMTCStimTablesKey           @"MTCStimTables"
#define kMTCStimTableCountsKey      @"MTCStimTableCounts"
#define kMTCTargetDisplayMSKey      @"MTCTargetDisplayMS"

#import "MTCStimuli.h"
#import "MTCAN.h"

extern BehaviorSetting	    behaviorSetting;
extern BOOL				    resetFlag;
extern MTCAN                *task;

#endif  /* NoGlobals */
