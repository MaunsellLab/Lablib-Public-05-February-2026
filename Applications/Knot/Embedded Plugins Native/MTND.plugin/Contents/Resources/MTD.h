/*
 *  MTD.h
 *  MTND
 *
 *  Copyright 2006-2024 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxNumEOTDisplayed    6
#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha, was 0.6321)

#define kMaxOffsets         (kMaxSteps * 2 + 1)
#define kMaxSteps           8

// Required global defines

#define kMTDNoStaircaseKey          @"MTDNoStaircase"

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ExtendedEOTType) {kEOTEarly = kEOTTypes, kExtendedEOTTypes};
typedef NS_ENUM (long, LocType) {kRFGabor0 = 0, kRFGabor1, kTaskGabor, kNumLocations};
typedef NS_ENUM (short, ListType)  {kNilStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding, kListTypes};
typedef NS_ENUM (short, StimType) {kNoStim = 0, kNullStim, kPrefStim, kNumStimTypes};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kAuto = 0, kManual};
enum {kRewardFixed = 0, kRewardVariable};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke,
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};

typedef struct StimDesc {
    StimType stimType;                  // type of task stimlus (0/P/N)
    ListType listType;                  // list type (valid, target, padding, etc.)
    short   stimLoc;                    // which of kNumLocations (RF0, RF1, Far/Task)
    short   stepIndex;                  // step location for offset for RF stimuli
    short   centerIndex;                // index for center RF stimulus (none, null, pref)
    short   offsetIndex;                // index for offset RF stimulus (none, null, pref)
    short   stimIndex;                  // index of stimulus in stimulus sequence
	long	stimOnFrame;                // requested stim on frame
	long	stimOffFrame;               // requestes stim off frame
    long    frameRendered;              // frame count of the frame on which stim turned on
    float   frameRateHz;                // refresh rate of video display
	float	azimuthDeg;                 // stimulus azimuth
	float	elevationDeg;               // stimulus elevation
    float   offsetDeg;                  // offset from center stimulus
    float   directionDeg;               // direction of Gabor drift
    float   contrast;                   // contrast of Gabor
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;                  // flag for instruction trials
	BOOL	catchTrial;                     // flag for catch trials
    LocType attendLoc;                      // location cued for attention
    LocType targetLoc;                      // location of the target
    long    targetIndex;                    // position of target in stimulus sequence
	long	targetOnTimeMS;				    // time from first stimulus (start of stimlist) to the target
    long    numTaskStim;                    // number of stimuli in task stimList
	float	directionChangeDeg;             // size of target step
} TrialDesc;

typedef struct BlockStatus {
	long	instructTrials;			        // number of instruction trials to be done
    long    instructDone;                   // number of instruction trials done
    long    numOffsets;                     // number of offsets (2 * numSteps + 1)
    float   offsetsDeg[kMaxOffsets];        // the values for each of the offsets 0, testing offsets, mapping offsets;
    float   azimuthDeg[kMaxOffsets];        // azimuth for each of the offsets 0, testing offsets, mapping offsets;
    float   elevationDeg[kMaxOffsets];      // elevation for each of the offsets 0, testing offsets, mapping offsets;
    float   prefDirDeg;                     // direction of the preferred stimulus
    float   nonPrefDirDeg;                  // direction of the non-preferred stimulus
    long    stimPerBlock;                   // number of stimuli in each block
    long    stimRemainingInBlock;           // number of stimuli done in the current block
    long    blocksDone;                     // number of blocks completed
    long    blockLimit;                     // number of blocks to complete
} BlockStatus;

typedef struct {
    BOOL valid;
    long trials;
    float threshold;
    float confidenceInterval;
} QuestResults;

// parameters set in the behavior controller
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

// parameters set in the mapping settings
typedef struct MapSetting {
    long    stimDurMS;
    long    interstimDurMS;
    long    numSteps;
    long    stepDirection;
    float   stepMultiplier;
    float   gaborSepSigma;
    float   azimuthDeg;
    float   elevationDeg;
    float   directionDeg;
    float   gaborSigmaPerEcc;
    float   gaborCyclesPerSigma;
} MapSetting;

// parameters set in the Stimulus controller
typedef struct StimSetting {
	long	stimDurMS;
	long	interstimDurMS;
	long	interStimJitterMS;
	long	stimDistribution;
	long	minTargetOnTimeMS;
	long	meanTargetOnTimeMS;
	long	maxTargetOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	long	changeRemains;
} StimSetting;

#ifndef	NoGlobals

// Behavior settings dialog
#define kMTDAcquireMSKey            @"MTDAcquireMS"
#define kMTDBlockLimitKey           @"MTDBlockLimit"
#define kMTDCatchTrialPCKey         @"MTDCatchTrialPC"
#define kMTDErrorTimeoutMSKey       @"MTDErrorTimeoutMS"
#define kMTDFixateMSKey             @"MTDFixateMS"
#define kMTDFixJitterPCKey          @"MTDFixJitterPC"
#define kMTDFixWindowWidthDegKey    @"MTDFixWindowWidthDeg"
#define kMTDInstructionTrialsKey    @"MTDInstructionTrials"
#define kMTDIntertrialMSKey         @"MTDIntertrialMS"
#define kMTDMinPreStimMSKey         @"MTDMinPreStimMS"
#define kMTDMissTimeoutMSKey        @"MTDMissTimeoutMS"
#define kMTDMaxPreStimMSKey         @"MTDPreStimMaxMS"
#define kMTDMeanTargetMSKey         @"MTDMeanTargetMS"
#define kMTDNontargetContrastPCKey  @"MTDNontargetContrastPC"
#define kMTDRespWindowWidthDegKey   @"MTDRespWindowWidthDeg"
#define kMTDSaccadeTimeMSKey        @"MTDSaccadeTimeMS"
#define kMTDStimDistributionKey     @"MTDStimDistribution"
#define kMTDTaskStatusKey           @"MTDTaskStatus"

// Stimulus Parameters
#define kMTDAllVisibleKey           @"MTDAllVisible"
#define kMTDChangeRemainKey         @"MTDChangeRemain"
#define kMTDChangePersistsKey       @"MTDChangePersists"
#define kMTDCyclesPerSigmaKey       @"MTDCyclesPerSigma"
#define kMTDDirChangeDegKey         @"MTDDirChangeDeg"
#define kMTDGaborSepSigmaKey        @"MTDGaborSepSigma"
#define kMTDInterstimJitterTauMSKey @"MTDInterstimJitterTauMS"
#define kMTDInterstimMSKey          @"MTDInterstimMS"
#define kMTDMaxDirChangeDegKey      @"MTDMaxDirChangeDeg"
#define kMTDMinDirChangeDegKey      @"MTDMinDirChangeDeg"
#define kMTDNonPrefDirDegKey        @"MTDNonPrefDirDeg"
#define kMTDNoStaircaseKey          @"MTDNoStaircase"
#define kMTDNumStepsKey             @"MTDNumSteps"
#define kMTDPrefDirDegKey           @"MTDPrefDirDeg"
#define kMTDRelDistContrastKey      @"MTDRelDistContrast"
#define kMTDRFAzimuthDegKey         @"MTDRFAzimuthDeg"
#define kMTDRFElevationDegKey       @"MTDRFElevationDeg"
#define kMTDRFStimLeadMSKey         @"MTDRFStimLeadMS"
#define kMTDRFStimDurMSKey          @"MTDRFStimDurMS"
#define kMTDRFInterstimDurMSKey     @"MTDRFInterstimDurMS"
#define kMTDRoundedTimeMSKey        @"MTDRoundedTimeMS"
#define kMTDSigmaPerDegKey          @"MTDSigmaPerDeg"
#define kMTDStepMultiplierKey       @"MTDStepMultiplier"
#define kMTDStimDurationMSKey       @"MTDStimDurationMS"
#define kMTDStimLeadMSKey           @"MTDStimLeadMS"
#define kMTDTargetDisplayMSKey      @"MTDTargetDisplayMS"
#define kMTDTaskAzimuthDegKey       @"MTDTaskAzimuthDeg"
#define kMTDTaskElevationDegKey     @"MTDTaskElevationDeg"
#define kMTDTestDirectionKey        @"MTDTestDirection"

#import "MTDStimuli.h"
#import "MTND.h"

extern MTND                 *task;

#endif  /* NoGlobals */
