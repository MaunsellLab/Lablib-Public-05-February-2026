/*
 *  SDT.h
 *  SignalDetection2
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
enum {kAttend0 = 0, kAttend1, kLocations};
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {kSampleStim = 0, kTest1Stim, kTest2Stim, kStimTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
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
    BOOL        toBeRedone;
    long        rewardMS;
	long        attendLoc;
	long        correctLoc;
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
	long	minSaccadeDurMS;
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
    float   targetSpotAlpha;
} StimSetting;


#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *SDTAcquireMSKey;
extern NSString *SDTBlockLimitKey;
extern NSString *SDTBreakPunishMSKey;
extern NSString *SDTCountFAKay;
extern NSString *SDTCueMSKey;
extern NSString *SDTChageScaleKey;
extern NSString *SDTDoSoundsKey;
extern NSString *SDTEyeToUseKey;
extern NSString *SDTFixateKey;
extern NSString *SDTFixateMSKey;
extern NSString *SDTFixGraceMSKey;
extern NSString *SDTFixJitterPCKey;
extern NSString *SDTFixWindowWidthDegKey;
extern NSString *SDTIntertrialMSKey;
extern NSString *SDTIntertrialJitterPCKey;
extern NSString *SDTInvalidDecoyTrialsKey;
extern NSString *SDTInvalidFAPunishMSKey;
extern NSString *SDTInvalidInstructTrialsKey;
extern NSString *SDTInvalidMissPunishMSKey;
extern NSString *SDTInvalidRewardAdjustmentMSKey;
extern NSString *SDTLeftRewardPCKey;
extern NSString *SDTMatchRewardMSKey;
extern NSString *SDTNontargetContrastPCKey;
extern NSString *SDTRedoIncompMatchKey;
extern NSString *SDTRespSpotSizeDegKey;
extern NSString *SDTRespTimeMSKey;
extern NSString *SDTRespWindowWidthDegKey;
extern NSString *SDTRewardInvalidCRMSKey;
extern NSString *SDTRewardInvalidHitMSKey;
extern NSString *SDTRewardValidCRMSKey;
extern NSString *SDTRewardValidHitMSKey;
extern NSString *SDTSaccadeTimeMSKey;
extern NSString *SDTSpeakRewardKey;
extern NSString *SDTStimRepsPerBlockKey;
extern NSString *SDTTooFastMSKey;
extern NSString *SDTTrialsToBonusKey;
extern NSString *SDTValidDecoyTrialsKey;
extern NSString *SDTValidFAPunishMSKey;
extern NSString *SDTValidInstructTrialsKey;
extern NSString *SDTValidMissPunishMSKey;
extern NSString *SDTValidRewardAdjustmentMSKey;
//Temporary**
extern NSString *SDTRewardValidMissMSKey;
extern NSString *SDTRewardValidFAMSKey;
extern NSString *SDTRewardInvalidMissMSKey;
extern NSString *SDTRewardInvalidFAMSKey;


// Stimulus settings dialog

extern NSString *SDTSampleMSKey;
extern NSString *SDTTestMSKey;
extern NSString *SDTInterstim1MSKey;
extern NSString *SDTInterstim2MSKey;
extern NSString *SDTStimJitterPCKey;
extern NSString *SDTInterstim1JitterPCKey;
extern NSString *SDTInterstim2JitterPCKey;
extern NSString *SDTChangeScaleKey;
extern NSString *SDTOrientationChangesKey;
extern NSString *SDTMaxDirChangeDegKey;
extern NSString *SDTMinDirChangeDegKey;
extern NSString *SDTChangeArrayKey;

extern NSString *SDTKdlPhiDegKey;
extern NSString *SDTKdlThetaDegKey;
extern NSString *SDTRadiusDegKey;
extern NSString *SDTSeparationDegKey;
extern NSString *SDTSpatialFreqCPDKey;
extern NSString *SDTSpatialPhaseDegKey;
extern NSString *SDTTemporalFreqHzKey;

extern NSString *SDTChangeKey;
extern NSString *SDTInvalidChangeDegKey;
extern NSString *SDTInvalidPCKey;
extern NSString *SDTValidRewardKey;
extern NSString *SDTOLDValidRepsKey;
extern NSString *SDTOLDInvalidRepsKey;

extern NSString *SDTTargetSpotAlphaKey;

extern long		argRand;

#import "SDTStimuli.h"
@class SDTDigitalOut;

extern long                    attendLoc;
extern BlockStatus             blockStatus;
extern BehaviorSetting         behaviorSetting;
extern BOOL                    brokeDuringStim;
extern SDTDigitalOut           *digitalOut;
extern short                   keyCode;
extern BOOL                    resetFlag;
extern LLScheduleController    *scheduler;
extern SDTStimuli              *stimuli;
extern long                    trialCounter;

#endif

extern LLTaskPlugIn            *task;


