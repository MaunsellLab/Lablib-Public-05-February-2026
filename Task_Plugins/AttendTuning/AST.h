/*
 *  AST.h
 *  AttendTuning
 *
 * Support plugin created for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * Si/Users/Shared/Lablib-Plugins/OptiPulse/OptiPulse.xcodeprojgnalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026. All rights reserved.
 *
 */
#import <Lablib/Lablib.h>

#ifndef AST_h
#define AST_h

#define kSpontRateHz        5.0

// The following should be changed to be unique for each application

enum AttendType {kSelect = 0, kEffort, kAttendTypes};
enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
typedef NS_ENUM(long, Location) {kAttend0 = 0, kAttend1, kLocations};
typedef NS_ENUM(long, RotTypes) {kCW = 0, kCCW, kRotTypes};
typedef NS_ENUM(long, StimTypes) {kSampleStim = 0, kTestStim, kStimTypes};
enum {kCue0 = 0, kCue1, kCueTypes}; //Temporary: SG
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kRewardFixed = 0, kRewardVariable};

#define kMaxSeparations             4
#define kMaxOriChanges              12

#define kASTChangeScaleKey          @"ASTChangeScale"
#define kASTDoFreeRunKey            @"ASTDoFreeRun"
#define kASTPlaySoundsKey           @"ASTPlaySounds"
#define kASTFixateMSKey             @"ASTFixateMS"
#define kASTFixJitterPCKey          @"ASTFixJitterPC"
#define kASTFixOffDelayMSKey        @"ASTFixOffDelayMS"
#define kASTFixOffDelayJitterPCKey  @"ASTFixOffDelayJitterPC"
#define kASTOrientationChangesKey   @"ASTOrientationChanges"
#define kASTMaxDirChangeDegKey      @"ASTMaxDirChangeDeg"
#define kASTMinDirChangeDegKey      @"ASTMinDirChangeDeg"
#define kASTRespTimeMSKey           @"ASTRespTimeMS"
#define kASTTargetSpotDelayJitterPCKey @"ASTTargetSpotDelayJitterPC"
#define kASTTargetSpotDelayMSKey    @"ASTTargetSpotDelayMS"

// Keys for separations array
#define kASTSeparationArrayKey      @"ASTSeparationArray"
#define kASTSepDegKey               @"sepDeg"

// Keys for change array
#define kASTChangeArrayKey          @"ASTChangeArray"
#define kASTChangeKey               @"change"
#define kASTValidRepsKey            @"valid"
#define kASTValidStimRepsKey        @"validStim"
#define kASTInvalidRepsKey          @"invalid"
#define kASTInvalidStimRepsKey      @"invalidStim"

#define kASTBlockLimitKey           @"ASTBlockLimit"
#define kASTInvalidDecoyTrialsKey   @"ASTInvalidDecoyTrials"
#define kASTInvalidInstructTrialsKey @"ASTInvalidInstructTrials"
#define kASTValidDecoyTrialsKey     @"ASTValidDecoyTrials"
#define kASTValidInstructTrialsKey  @"ASTValidInstructTrials"


// Stimulus Parameters

#define kASTAzimuthDegKey           @"ASTAzimuthDeg"
#define kASTEccentricityDegKey      @"ASTEccentricityDeg"
#define kASTElevationDegKey         @"ASTElevationDeg"
#define kASTPolarAngleDegKey        @"ASTPolarAngleDeg"
#define kASTDelayFromSampleMSKey    @"ASTDelayFromSampleMS"
#define kASTInterstimJitterPCKey    @"ASTInterstimJitterPC"
#define kASTSampleMSKey             @"ASTSampleMS"
#define kASTStimJitterPCKey         @"ASTStimJitterPC"
#define kASTTestMSKey               @"ASTTestMS"
#define kASTInterstimMSKey          @"ASTInterstimMS"
#define kASTInvalidPCKey            @"ASTInvalidPC"
#define kASTWrongTargetAlphaKey     @"ASTWrongTargetAlpha"
#define kASTNonTargetCueAlphaKey    @"ASTNonTargetCueAlpha"
#define kASTNumSeparationsKey       @"ASTNumSeparations"
#define kASTTargetCueAlphaKey       @"ASTTargetCueAlpha"
#define kASTSpatialPhaseDegKey      @"ASTSpatialPhaseDeg"
#define kASTTemporalFreqHzKey       @"ASTTemporalFreqHz"

#define kASTLaserPowerMWKey         @"ASTLaserPowerMW"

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
    long    postSaccadeDelayMS;
	long	breakPunishMS;
    long    leftRewardPC;
	float	fixWinWidthDeg;
	float	respWinWidthDeg;
    float   trialsToBonus;
    float   validRewardAdjustmentMS;
    float   invalidRewardAdjustmentMS;
} BehaviorSetting;

typedef struct BlockStatus {
    long    numOri;                                 // num ori changes active (>= 2; 0 and >=1 nonmatch)
    long    numTrials;                              // num trials to be done on each side
    long    numSideReps;                            // number of times trialPerSide is repeated
    long    numSeparations;                         // number of separations tested
    long    blockLimit;                             // number of blocks before stopping
    long    validInstructTrials;                    // num instruction and decoy trials to do and which have been done
    long    invalidInstructTrials;                  //
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    float   orientationsDeg[kMaxOriChanges];        // valid ori changes, 0 is match, 1 to numOri+1 non-match
    float   separationsDeg[kMaxSeparations];        // gabor separations (rotated either left or right
    long    validReps[kMaxOriChanges];              // num unstimulated reps of each valid ori change
    long    validStimReps[kMaxOriChanges];          // num stimulated reps of each valid ori change
    long    invalidReps[kMaxOriChanges];            // num unstimulated reps of each invalid ori change
    long    invalidStimReps[kMaxOriChanges];        // num stimulated reps of each invalid ori change
    long    validInstructDone;                      //
    long    invalidInstructDone;                    //
    long    validDecoyDone;
    long    invalidDecoyDone;
    long    validRepsRemaining[kMaxOriChanges];     // num valid trials remaining; 2 for base ori/orthog ori
    long    validStimRepsRemaining[kMaxOriChanges]; // num valid trials remaining; 2 for base ori/orthog ori
    long    invalidRepsRemaining[kMaxOriChanges];   // num invalid trials remaining; 2 for base ori/orthog ori
    long    invalidStimRepsRemaining[kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    sideRepsRemaining;                      // num side reps remaining
    long    sidesRemaining;                         // number of sides (out of kLocations) remaining
    long    rotationsRemaining;                     // number of rotations (out of kRotTypes) remaining
    BOOL    sepsRemaining[kMaxSeparations];         // flags for separations remaining
    long    blocksDone;                             // number of blocks completed
} BlockStatus;

typedef struct StimDesc {
    long    stimType;
    long    stimFrames;         // gabor frames
    long    gaborStartFrame;    // first gabor frame
    long    gaborEndFrame;      // final gabor frame
    BOOL    doLaser;            // laser stimulation?
    long    laserStartFrame;    // first laser frame
    long    laserGateMS;        // delay from laser gate to laser pulses
    long    stimEndFrame;       // last frame with either gabor or laser
    float   contrastPC[kLocations];
    float   directionDeg[kLocations];
    BOOL    isTarget[kLocations];
} StimDesc;

typedef struct StimFrames {
    long    sampleOnFrame;
    long    sampleOffFrame;
    long    testOnFrame;
    long    testOffFrame;
    long    targetsOnFrame;
    long    fixOffFrame;
    long    optoOnFrame;        // start of the optogenetic stimulus (front porch -- gate)
    long    optoOffFrame;
} StimFrames;

typedef struct StimParams {
    long    levels;             // number of active stimulus levels
    float   maxValue;           // maximum stimulus value (i.e., direction change in degree)
    float   minValue;           // minimum stimulus value
} StimParams;

typedef struct StimSetting {
	long	sampleMS;
    long    testMS;
    long	interstimMS;
    long    targetSpotDelayMS;
    long    targetSpotDelayJitterPC;
    long    fixOffDelayMS;
    long    fixOffDelayJitterPC;
    long	stimDurJitterPC;
	long	interstimJitterPC;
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
    float   wrongTargetAlpha;
    float   nonTargetCueAlpha;
    float   targetCueAlpha;
} StimSetting;

// The indices and oriDeg in TrialSide are all based on sample orientation being equal to 0¡.  Only the StimDescs
// created in ASTStimuli have the final orientations, which are offset by the base orientations of the Gabors.
typedef struct TrialSide {                          // description of the sample, test 1 and test 2 on one side
    long    oriIndices[kStimTypes];                 // kSampleStim 0:base 1:+90¡; kTest?Stim: index BS.orientationsDeg
    float   oriDegs[kStimTypes];                    // deg of the orientations
    float   oriChangeDeg;                           // change between sample and target orientations
} TrialSide;

typedef struct TrialDesc {                          // description of one trial
    BOOL        instructTrial;                      // flag for instruction trial
    BOOL        decoyTrial;                         // flag for decoy trial
    BOOL        validTrial;                         // flag for valid trial
    BOOL        nonTargetTrial;                     // flag for match trial
    BOOL        stimTrial;                          // flag for optical stimulation trial
    float       laserPowerMW;                       // flag for optional optical stimulation power (mW)
    BOOL        toBeRedone;                         // flag to repeat exact same trial
    long        rewardMS;                           // reward for this trial
    long        attendLoc;                          // attended (valid) location
    long        rotationType;                       // CW or CCW rotation from base
    long        separationIndex;                    // index of the separation
    float       separationDeg;                      // sepration in degrees
    long        correctLoc;                         // correct location (same as attendLoc on valid trials)
    TrialSide   trialSide[kLocations];              // description of stimuli on each side
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog

extern NSString *ASTAcquireMSKey;
extern NSString *ASTBreakPunishMSKey;
extern NSString *ASTCountFAKey;
extern NSString *ASTCueMSKey;
extern NSString *ASTChageScaleKey;
extern NSString *ASTEyeToUseKey;
extern NSString *ASTFixateKey;
extern NSString *ASTFixGraceMSKey;
extern NSString *ASTFixJitterPCKey;
extern NSString *ASTFixWindowWidthDegKey;
extern NSString *ASTIntertrialMSKey;
extern NSString *ASTIntertrialJitterPCKey;
extern NSString *ASTInvalidFAPunishMSKey;
extern NSString *ASTInvalidMissPunishMSKey;
extern NSString *ASTInvalidRewardAdjustmentMSKey;
extern NSString *ASTLeftRewardPCKey;
extern NSString *ASTMatchRewardMSKey;
extern NSString *ASTNontargetContrastPCKey;
extern NSString *ASTRandomTargetSpotsKey;
extern NSString *ASTCueSpotInvalidKey;
extern NSString *ASTRespSpotSizeDegKey;
extern NSString *ASTRespWindowWidthDegKey;
extern NSString *ASTRewardInvalidCRMSKey;
extern NSString *ASTRewardInvalidHitMSKey;
extern NSString *ASTRewardValidCRMSKey;
extern NSString *ASTRewardValidHitMSKey;
extern NSString *ASTSaccadeTimeMSKey;
extern NSString *ASTPostSaccadeDelayMSKey;
extern NSString *ASTSpeakRewardKey;
extern NSString *ASTTooFastMSKey;
extern NSString *ASTTrialsToBonusKey;
extern NSString *ASTValidFAPunishMSKey;
extern NSString *ASTValidMissPunishMSKey;
extern NSString *ASTValidRewardAdjustmentMSKey;

extern NSString *ASTRewardJitterKey;

extern NSString *ASTDoSideKey;
extern NSString *ASTDoRWLossSoundsKey;
extern NSString *ASTRedoIncompValidMatchKey;
extern NSString *ASTRedoIncompValidNonmatchKey;
extern NSString *ASTRedoIncompInvalidMatchKey;
extern NSString *ASTRedoIncompInvalidNonmatchKey;
#define kASTRepsPerSideKey         @"ASTRepsPerSide"

//Temporary**
extern NSString *ASTRewardValidMissMSKey;
extern NSString *ASTRewardValidFAMSKey;
extern NSString *ASTRewardInvalidMissMSKey;
extern NSString *ASTRewardInvalidFAMSKey;

// Stimulus settings dialog

extern NSString *ASTKdlPhiDegKey;
extern NSString *ASTKdlThetaDegKey;
extern NSString *ASTRadiusDegKey;
extern NSString *ASTSeparationDegKey;
extern NSString *ASTSpatialFreqCPDKey;
extern NSString *ASTSpatialPhaseDegKey;
extern NSString *ASTTemporalFreqHzKey;

extern long		argRand;

#import "ASTStimuli.h"
#import "AttendTuning.h"

extern long                     attendLoc;
extern BOOL                     brokeDuringStim;
extern short                    keyCode;
extern BOOL                     resetFlag;
extern long                     trialCounter;
extern AttendTuning             *task;

#endif  /* NoGlobals */
#endif /* AST_h */

