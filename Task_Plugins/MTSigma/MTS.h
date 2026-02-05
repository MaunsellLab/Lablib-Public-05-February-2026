/*
 *  MTS.h
 *  MTSigma
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

// Required global defines

#define kMaxNumEOTDisplayed    6
#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha, was 0.6321)

#define kMaxContrasts       6
#define kNumRFDir           (kNonPrefDir + 1)
#define kNumRFLoc           (kRFPeriphLoc + 1)
#define kSpontRateHz        5

#define kMTSNoStaircaseKey          @"MTSNoStaircase"

// The following should be changed to be unique for each application

typedef NS_ENUM (long, ExtendedEOTType) {kEOTEarly = kEOTTypes, kExtendedEOTTypes};
typedef NS_ENUM (long, LocType) {kRFCenterLoc = 0, kRFPeriphLoc, kTaskLoc};
typedef NS_ENUM (short, StimType)  {kNilStim = 0, kValidStim, kTargetStim, kFrontPadding, kBackPadding, kListTypes};
typedef NS_ENUM (long, DirType) {kPrefDir = 0, kNonPrefDir, kNoDir, kNumDir};

enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kMyEOTCorrect = 0, kMyEOTMissed, kMyEOTEarlyToValid, kMyEOTEarlyToInvalid, kMyEOTBroke,
				kMyEOTIgnored, kMyEOTQuit, kMyEOTTypes};

typedef struct StimDesc {
    LocType locType;                    // location type (RFCenter, RFPeriph, Task
    DirType dirType;                    // type of task direction (P/N/0)
    StimType stimType;                  // list type (valid, target, padding, etc.)
    short   contrastIndex;              // index for contrast value
    short   stimIndex;                  // index of stimulus in stimulus sequence
	long	stimOnFrame;                // requested stim on frame
	long	stimOffFrame;               // requestes stim off frame
    long    frameRendered;              // frame count of the frame on which stim turned on
    float   frameRateHz;                // refresh rate of video display
	float	azimuthDeg;                 // stimulus azimuth
	float	elevationDeg;               // stimulus elevation
    float   directionDeg;               // direction of Gabor drift
    float   contrast;                   // contrast of Gabor
} StimDesc;

typedef struct TrialDesc {
	BOOL	instructTrial;                  // flag for instruction trials
	BOOL	catchTrial;                     // flag for catch trials
    long    targetIndex;                    // position of target in stimulus sequence
	long	targetOnTimeMS;				    // time from first stimulus (start of stimlist) to the target
    long    numTaskStim;                    // number of stimuli in task stimList
	float	directionChangeDeg;             // size of target step
} TrialDesc;

typedef struct BlockStatus {
	long	instructTrials;			        // number of instruction trials to be done
    long    instructDone;                   // number of instruction trials done
    long    numContrasts;                   // number of contrasts being tested
    float   contrasts[kMaxContrasts];       // contrast values to use
    float   azimuthDeg[kNumRFLoc];          // azimuth for both RF locations;
    float   elevationDeg[kNumRFLoc];        // elevation for both RF locations;
    float   dirDeg[kNumRFDir];              // direction of the preferred stimulus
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
    float   azimuthDeg[kNumRFLoc];
    float   elevationDeg[kNumRFLoc];
    float   directionDeg[kNumRFDir];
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

// Hidden from display windows and those not requiring globals
#ifndef	NoGlobals

// Behavior settings dialog
#define kMTSAcquireMSKey            @"MTSAcquireMS"
#define kMTSBlockLimitKey           @"MTSBlockLimit"
#define kMTSCatchTrialPCKey         @"MTSCatchTrialPC"
#define kMTSErrorTimeoutMSKey       @"MTSErrorTimeoutMS"
#define kMTSFixateMSKey             @"MTSFixateMS"
#define kMTSFixJitterPCKey          @"MTSFixJitterPC"
#define kMTSFixWindowWidthDegKey    @"MTSFixWindowWidthDeg"
#define kMTSInstructionTrialsKey    @"MTSInstructionTrials"
#define kMTSIntertrialMSKey         @"MTSIntertrialMS"
#define kMTSPreStimMinMSKey         @"MTSPreStimMinMS"
#define kMTSMissTimeoutMSKey        @"MTSMissTimeoutMS"
#define kMTSMeanTargetMSKey         @"MTSMeanTargetMS"
#define kMTSNontargetContrastPCKey  @"MTSNontargetContrastPC"
#define kMTSPreStimMaxMSKey         @"MTSPreStimMaxMS"
#define kMTSRespWindowWidthDegKey   @"MTSRespWindowWidthDeg"
#define kMTSSaccadeTimeMSKey        @"MTSSaccadeTimeMS"
#define kMTSStimDistributionKey     @"MTSStimDistribution"
#define kMTSTaskStatusKey           @"MTSTaskStatus"

// Stimulus Parameters
#define kMTSAllVisibleKey           @"MTSAllVisible"
#define kMTSChangeRemainKey         @"MTSChangeRemain"
#define kMTSChangePersistsKey       @"MTSChangePersists"
#define kMTSCyclesPerSigmaKey       @"MTSCyclesPerSigma"
#define kMTSDirChangeDegKey         @"MTSDirChangeDeg"
#define kMTSGaborSigmaDegKey        @"MTSGaborSigmaDeg"
#define kMTSInterstimJitterTauMSKey @"MTSInterstimJitterTauMS"
#define kMTSInterstimMSKey          @"MTSInterstimMS"
#define kMTSMaxDirChangeDegKey      @"MTSMaxDirChangeDeg"
#define kMTSMinDirChangeDegKey      @"MTSMinDirChangeDeg"
#define kMTSNonPrefDirDegKey        @"MTSNonPrefDirDeg"
#define kMTSNoStaircaseKey          @"MTSNoStaircase"
#define kMTSNumContrastsKey         @"MTSNumContrasts"
#define kMTSPrefDirDegKey           @"MTSPrefDirDeg"
#define kMTSRelDistContrastKey      @"MTSRelDistContrast"
#define kMTSRFCentAziDegKey         @"MTSRFCentAziDeg"
#define kMTSRFCentEleDegKey         @"MTSRFCentEleDeg"
#define kMTSRFPeriphAziDegKey       @"MTSRFPeriphAziDeg"
#define kMTSRFInterstimDurMSKey     @"MTSRFInterstimDurMS"
#define kMTSRFPeriphEleDegKey       @"MTSRFPeriphEleDeg"
#define kMTSRFStimLeadMSKey         @"MTSRFStimLeadMS"
#define kMTSRFStimDurMSKey          @"MTSRFStimDurMS"
#define kMTSRoundedTimeMSKey        @"MTSRoundedTimeMS"
#define kMTSSigmaPerDegKey          @"MTSSigmaPerDeg"
#define kMTSStimDurationMSKey       @"MTSStimDurationMS"
#define kMTSStimLeadMSKey           @"MTSStimLeadMS"
#define kMTSTargetDisplayMSKey      @"MTSTargetDisplayMS"
#define kMTSTaskAzimuthDegKey       @"MTSTaskAzimuthDeg"
#define kMTSTaskElevationDegKey     @"MTSTaskElevationDeg"

#import "MTSigma.h"

extern MTSigma                 *task;

#endif  /* NoGlobals */
