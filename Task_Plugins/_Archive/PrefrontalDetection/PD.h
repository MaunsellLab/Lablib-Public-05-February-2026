/*
 *  PD.h
 *  PrefrontalDetection
 *
 *  Copyright (c) 2006. All rights reserved.
 *
 */

#ifdef MAIN
#define EXTERN
#else
#define EXTERN	extern 
#endif

#define kPI          		(atan(1) * 4)
#define k2PI         		(atan(1) * 4 * 2)
#define kRadiansPerDeg      (kPI / 180.0)
#define kDegPerRadian		(180.0 / kPI)

// The following should be changed to be unique for each application

enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum {kMisdirected = 0, kEarly, kTooFast, kMissedCR, kBreak, kIncompleteTypes};
enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {kSampleStim = 0, kTest1Stim, kTest2Stim, kStimTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kGoalOnDigitOutCode = 0x0025,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

#define		kMaxOriChanges			12

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
	long	stimType;
	long	stimFrames;
	float	contrastPC[kLocations];
	float	directionDeg[kLocations];
    BOOL    isTarget[kLocations];
} StimDesc;

typedef struct TrialSide {
    long    oriIndices[kStimTypes];
    float   oriDegs[kStimTypes];
    float   oriChangeDeg;
} TrialSide;

typedef struct TrialDesc {
	BOOL        instructTrial;
	BOOL        validTrial;
    BOOL        decoyTrial;
    BOOL        matchTrial;
    BOOL        redoingError;
    BOOL        redoingIncomplete;
    BOOL        countMissedTest2;
    long        rewardMS;
	long        attendLoc;
	long        correctLoc;
    long        goalLoc;
    float       goalAlpha;
    BOOL        goalTracksCorrectloc;
    TrialSide   trialSide[kLocations];
} TrialDesc;

typedef struct BlockStatus {
	long	numOri;
	float	orientationsDeg[kMaxOriChanges];
    long    validReps;
    long    invalidReps;
    long    repsDone;
    long    repsPerSide;
	long	validRepsRemaining[kMaxOriChanges][kMaxOriChanges];
    long    invalidRepsRemaining[2][2];
    long    validInstructTrials;
    long    invalidInstructTrials;
    long    validInstructDone;
    long    invalidInstructDone;
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    long    validDecoyDone;
    long    invalidDecoyDone;
	long	sidesDone;				// number of sides (out of kLocations) done
	long	blockLimit;				// number of blocks before stopping
	long	blocksDone;				// number of blocks completed
    float   invalidChangeDeg;
} BlockStatus;

// put parameters set in the behavior controller

typedef struct BehaviorSetting {
	long	blocks;
	long	intertrialMS;
    long    intertrialJitterPC;
	long	acquireMS;
	long	fixGraceMS;
	long	fixateMS;
	long	fixateJitterPC;
	long	responseTimeMS;
	long	tooFastMS;
	long	maxSaccadeDurMS;
	long	breakPunishMS;
    long    leftRewardPC;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
    float   trialsToBonus;
    float   validRewardAdjustmentMS;
    float   invalidRewardAdjustmentMS;
} BehaviorSetting;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
	long	sampleMS;
    long    testMS;
    long	interstim1MS;
    long    interstim2MS;
    long	stimDurJitterPC;
	long	interstim1JitterPC;
    long    interstim2JitterPC;
	float	stimSpeedHz;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	short	numberOfSurrounds;
	long	changeScale;
	long	orientationChanges;
	float	maxChangeDeg;
	float	minChangeDeg;
    float   goalAlpha;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *PDAcquireMSKey;
extern NSString *PDBlockLimitKey;
extern NSString *PDBreakPunishMSKey;
extern NSString *PDChageScaleKey;
extern NSString *PDCueMSKey;
extern NSString *PDCountMissedTest2Key;
extern NSString *PDDoSoundsKey;
extern NSString *PDEyeToUseKey;
extern NSString *PDFixateKey;
extern NSString *PDFixateMSKey;
extern NSString *PDFixGraceMSKey;
extern NSString *PDFixJitterPCKey;
extern NSString *PDFixWindowWidthDegKey;
extern NSString *PDIntertrialMSKey;
extern NSString *PDIntertrialJitterPCKey;
extern NSString *PDInvalidDecoyTrialsKey;
extern NSString *PDInvalidFAPunishMSKey;
extern NSString *PDInvalidInstructTrialsKey;
extern NSString *PDInvalidMissPunishMSKey;
extern NSString *PDInvalidRewardAdjustmentMSKey;
extern NSString *PDLeftRewardPCKey;
extern NSString *PDMatchRewardMSKey;
extern NSString *PDMinRewardMSKey;
extern NSString *PDNontargetContrastPCKey;
extern NSString *PDRedoInvalidErrorKey;
extern NSString *PDRedoValidErrorKey;
extern NSString *PDRedoIncompleteKey;
extern NSString *PDRespSpotSizeDegKey;
extern NSString *PDRespTimeMSKey;
extern NSString *PDRespWindowWidthDegKey;
extern NSString *PDRewardInvalidCRMSKey;
extern NSString *PDRewardInvalidHitMSKey;
extern NSString *PDRewardValidCRMSKey;
extern NSString *PDRewardValidHitMSKey;
extern NSString *PDSaccadeTimeMSKey;
extern NSString *PDSpeakRewardKey;
extern NSString *PDSpeakSDResultKey;
extern NSString *PDStimRepsPerBlockKey;
extern NSString *PDTooFastMSKey;
extern NSString *PDTrialsToBonusKey;
extern NSString *PDValidDecoyTrialsKey;
extern NSString *PDValidFAPunishMSKey;
extern NSString *PDValidInstructTrialsKey;
extern NSString *PDValidMissPunishMSKey;
extern NSString *PDValidRewardAdjustmentMSKey;

// Stimulus settings dialog

extern NSString *PDSampleMSKey;
extern NSString *PDTestMSKey;
extern NSString *PDInterstim1MSKey;
extern NSString *PDInterstim2MSKey;
extern NSString *PDStimJitterPCKey;
extern NSString *PDInterstim1JitterPCKey;
extern NSString *PDInterstim2JitterPCKey;
extern NSString *PDChangeScaleKey;
extern NSString *PDOrientationChangesKey;
extern NSString *PDMaxDirChangeDegKey;
extern NSString *PDMinDirChangeDegKey;
extern NSString *PDChangeArrayKey;

extern NSString *PDKdlPhiDegKey;
extern NSString *PDKdlThetaDegKey;
extern NSString *PDRadiusDegKey;
extern NSString *PDSeparationDegKey;
extern NSString *PDSpatialFreqCPDKey;
extern NSString *PDSpatialPhaseDegKey;
extern NSString *PDTemporalFreqHzKey;

extern NSString *PDChangeKey;
extern NSString *PDInvalidChangeDegKey;
extern NSString *PDInvalidPCKey;
extern NSString *PDValidRewardKey;
extern NSString *PDValidRepsKey;
extern NSString *PDInvalidRepsKey;

// Goal Spot Dialog

extern NSString *PDGoalAlphaKey;
extern NSString *PDGoal0AziDegKey;
extern NSString *PDGoal0EleDegKey;
extern NSString *PDGoal1AziDegKey;
extern NSString *PDGoal1EleDegKey;
extern NSString *PDTrackCorrectLocKey;
extern NSString *PDGoalOnMSKey;
extern NSString *PDGoalJitterPCKey;

long		argRand;

#import "PDStimuli.h"
@class PDDigitalOut;

long					attendLoc;
BlockStatus             blockStatus;
BehaviorSetting         behaviorSetting;
BOOL                    brokeDuringStim;
PDDigitalOut            *digitalOut;
short                   keyCode;
BOOL                    resetFlag;
LLScheduleController    *scheduler;
PDStimuli               *stimuli;
long                    trialCounter;

#endif

LLTaskPlugIn            *task;


