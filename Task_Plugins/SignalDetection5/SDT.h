/*
 *  SDT.h
 *  SignalDetection5
 *
 * Support plugin created for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * Si/Users/Shared/Lablib-Plugins/OptiPulse/OptiPulse.xcodeprojgnalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026. All rights reserved.
 *
 */
#import <Lablib/Lablib.h>

#ifndef SDT_h
#define SDT_h

#define kSpontRateHz        5.0

// The following should be changed to be unique for each application

enum AttendType {kSelect = 0, kEffort, kAttendTypes};
enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
typedef NS_ENUM(long, Location) {kAttend0 = 0, kAttend1, kLocations};
typedef NS_ENUM(long, StimTypes) {kSampleStim = 0, kTestStim, kStimTypes};
enum {kCue0 = 0, kCue1, kCueTypes}; //Temporary: SG
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kRewardFixed = 0, kRewardVariable};

#define kSDTAttentionTypeKey        @"SDTAttentionType"
#define kSDTChangeScaleKey          @"SDTChangeScale"
#define kSDTDoFreeRunKey            @"SDTDoFreeRun"
#define kSDTPlaySoundsKey           @"SDTPlaySounds"
#define kSDTFixateMSKey             @"SDTFixateMS"
#define kSDTFixJitterPCKey          @"SDTFixJitterPC"
#define kSDTFixOffDelayMSKey        @"SDTFixOffDelayMS"
#define kSDTFixOffDelayJitterPCKey  @"SDTFixOffDelayJitterPC"
#define kSDTOrientationChangesKey   @"SDTOrientationChanges"
#define kSDTMaxDirChangeDegKey      @"SDTMaxDirChangeDeg"
#define kSDTMinDirChangeDegKey      @"SDTMinDirChangeDeg"
#define kSDTRespTimeMSKey           @"SDTRespTimeMS"
#define kSDTTargetSpotDelayJitterPCKey @"SDTTargetSpotDelayJitterPC"
#define kSDTTargetSpotDelayMSKey    @"SDTTargetSpotDelayMS"

// Keys for change array
#define kSDTChangeArrayKey          @"SDTChangeArray"
#define kSDTChangeKey               @"change"
#define kSDTValidRepsKey            @"valid"
#define kSDTValidStimRepsKey        @"validStim"
#define kSDTInvalidRepsKey          @"invalid"
#define kSDTInvalidStimRepsKey      @"invalidStim"
#define kSDTValidRepsHEKey          @"validHE"
#define kSDTValidStimRepsHEKey      @"validHEStim"
#define kSDTInvalidRepsHEKey        @"invalidHE"
#define kSDTInvalidStimRepsHEKey    @"invalidHEStim"
#define kSDTValidRepsLEKey          @"validLE"
#define kSDTValidStimRepsLEKey      @"validLEStim"
#define kSDTInvalidRepsLEKey        @"invalidLE"
#define kSDTInvalidStimRepsLEKey    @"invalidLEStim"

#define kSDTBlockLimitKey           @"SDTBlockLimit"
#define kSDTInvalidDecoyTrialsKey   @"SDTInvalidDecoyTrials"
#define kSDTInvalidInstructTrialsKey @"SDTInvalidInstructTrials"
#define kSDTValidDecoyTrialsKey     @"SDTValidDecoyTrials"
#define kSDTValidInstructTrialsKey  @"SDTValidInstructTrials"
#define kSDTSuperBlockLimitKey      @"SDTSuperBlockLimit"
#define kSDTSuperBlockLimitPCKey    @"SDTSuperBlockLimitPC"

#define	kMaxOriChanges			12

// Stimulus Parameters
#define kSDTDelayFromSampleMSKey    @"SDTDelayFromSampleMS"
#define kSDTInterstimJitterPCKey    @"SDTInterstimJitterPC"
#define kSDTSampleMSKey             @"SDTSampleMS"
#define kSDTStimJitterPCKey         @"SDTStimJitterPC"
#define kSDTTestMSKey               @"SDTTestMS"
#define kSDTInterstimMSKey          @"SDTInterstimMS"
#define kSDTInvalidPCKey            @"SDTInvalidPC"
#define kSDTWrongTargetAlphaKey     @"SDTWrongTargetAlpha"
#define kSDTNonTargetCueAlphaKey    @"SDTNonTargetCueAlpha"
#define kSDTTargetCueAlphaKey       @"SDTTargetCueAlpha"
#define kSDTSpatialPhaseDegKey      @"SDTSpatialPhaseDeg"
#define kSDTTemporalFreqHzKey       @"SDTTemporalFreqHz"

#define kSDTLaserPowerMWKey         @"SDTLaserPowerMW"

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
    long    superBlockLimit;
    long    superBlockLimitPC;
} BehaviorSetting;

typedef struct BlockStatus {
    long    numOri;                                 // num valid ori changes active
    float    orientationsDeg[kMaxOriChanges];        // valid ori changes, 0 is match, 1 to numOri+1 non-match
    long    validReps[kMaxOriChanges];              // num unstimulated reps of each valid ori change
    long    validStimReps[kMaxOriChanges];          // num stimulated reps of each valid ori change
    long    invalidReps[kMaxOriChanges];            // num unstimulated reps of each invalid ori change
    long    invalidStimReps[kMaxOriChanges];        // num stimulated reps of each invalid ori change
    long    repsDone;                               // num trials done in this block
    long    repsPerSide;                            // num trials to be done in each block
    long    validRepsRemaining[1][kMaxOriChanges];  // num valid trials remaining; 2 for base ori/orthog ori
    long    validStimRepsRemaining[1][kMaxOriChanges];  // num valid trials remaining; 2 for base ori/orthog ori
    long    invalidRepsRemaining[1][kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    invalidStimRepsRemaining[1][kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    validInstructTrials;                    // num instruction and decoy trials to do and which have been done
    long    invalidInstructTrials;                  // .
    long    validInstructDone;                      // .
    long    invalidInstructDone;                    // .
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    long    validDecoyDone;
    long    invalidDecoyDone;
    long    sidesDone;                              // number of sides (out of kLocations) done
    long    blockLimit;                             // number of blocks before stopping
    long    blocksDone;                             // number of blocks completed
    long    superBlock;                             // superBlock
    long    blocksDoneSB;                             // number of superBlocks completed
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
// created in SDTStimuli have the final orientations, which are offset by the base orientations of the Gabors.
typedef struct TrialSide {                          // description of the sample, test 1 and test 2 on one side
    long    oriIndices[kStimTypes];                 // kSampleStim 0:base 1:+90¡; kTest?Stim: index BS.orientationsDeg
    float   oriDegs[kStimTypes];                    // deg of the orientations
    float   oriChangeDeg;                           // change between sample and target orientations
} TrialSide;

typedef struct TrialDesc {                          // description of one trial
    BOOL        instructTrial;                      // flag for instruction trial
    BOOL        validTrial;                         // flag for valid trial
    BOOL        decoyTrial;                         // flag for decoy trial
    BOOL        nonTargetTrial;                     // flag for match trial
    BOOL        stimTrial;                          // flag for optical stimulation trial
    float       laserPowerMW;                       // flag for optional optical stimulation power (mW)
    BOOL        toBeRedone;                         // flag to repeat exact same trial
    long        rewardMS;                           // reward for this trial
    long        attendLoc;                          // attended (valid) location
    long        correctLoc;                         // correct location (same as attendLoc on valid trials)
    TrialSide   trialSide[kLocations];              // description of stimuli on each side
    long        attentionType;                      // Attention type: Selective or Effort (kSelect or kEffort)
} TrialDesc;

#ifndef	NoGlobals

// Behavior settings dialog
#define kSDTAcquireMSKey                    @"SDTAcquireMS"
#define kSDTBreakPunishMSKey                @"SDTBreakPunishMS"
#define kSDTCountFAKey                      @"SDTCountFA"
#define kSDTCueMSKey                        @"SDTCueMS"
#define kSDTDoRWLossSoundsKey               @"SDTDoRWLossSounds"
#define kSDTDoSideKey                       @"SDTDoSide"
#define kSDTEyeToUseKey                     @"SDTEyeToUse"
#define kSDTFixGraceMSKey                   @"SDTFixGraceMS"
#define kSDTFixWindowWidthDegKey            @"SDTFixWindowWidthDeg"
#define kSDTIntertrialMSKey                 @"SDTIntertrialMS"
#define kSDTIntertrialJitterPCKey           @"SDTIntertrialJitterPC"
#define kSDTInvalidFAPunishMSKey            @"SDTInvalidFAPunishMS"
#define kSDTInvalidMissPunishMSKey          @"SDTInvalidMissPunishMS"
#define kSDTInvalidRewardAdjustmentMSKey    @"SDTInvalidRewardAdjustmentMS"
#define kSDTLeftRewardPCKey                 @"SDTLeftRewardPC"
#define kSDTMatchRewardMSKey                @"SDTMatchRewardMS"
#define kSDTNontargetContrastPCKey          @"SDTNontargetContrastPC"
#define kSDTRandomTargetSpotsKey            @"SDTRandomTargetSpots"
#define kSDTCueSpotInvalidKey               @"SDTCueSpotInvalid"
#define kSDTRedoIncompValidMatchKey         @"SDTRedoIncompValidMatch"
#define kSDTRedoIncompValidNonmatchKey      @"SDTRedoIncompValidNonmatch"
#define kSDTRedoIncompInvalidMatchKey       @"SDTRedoIncompInvalidMatch"
#define kSDTRedoIncompInvalidNonmatchKey    @"SDTRedoIncompInvalidNonmatch"
#define kSDTRespSpotSizeDegKey              @"SDTRespSpotSizeDeg"
#define kSDTRespWindowWidthDegKey           @"SDTRespWindowWidthDeg"
#define kSDTRewardInvalidCRMSKey            @"SDTRewardInvalidCRMS"
#define kSDTRewardInvalidHitMSKey           @"SDTRewardInvalidHitMS"
#define kSDTRewardValidCRMSKey              @"SDTRewardValidCRMS"
#define kSDTRewardValidHitMSKey             @"SDTRewardValidHitMS"
#define kSDTHighEffortRewardInvalidCRMSKey  @"SDTHighEffortRewardInvalidCRMS"
#define kSDTHighEffortRewardInvalidHitMSKey @"SDTHighEffortRewardInvalidHitMS"
#define kSDTHighEffortRewardValidCRMSKey    @"SDTHighEffortRewardValidCRMS"
#define kSDTHighEffortRewardValidHitMSKey   @"SDTHighEffortRewardValidHitMS"
#define kSDTLowEffortRewardInvalidCRMSKey   @"SDTLowEffortRewardInvalidCRMS"
#define kSDTLowEffortRewardInvalidHitMSKey  @"SDTLowEffortRewardInvalidHitMS"
#define kSDTLowEffortRewardValidCRMSKey     @"SDTLowEffortRewardValidCRMS"
#define kSDTLowEffortRewardValidHitMSKey    @"SDTLowEffortRewardValidHitMS"
#define kSDTSaccadeTimeMSKey                @"SDTSaccadeTimeMS"
#define kSDTPostSaccadeDelayMSKey           @"SDTPostSaccadeDelayMS"
#define kSDTSpeakRewardKey                  @"SDTSpeakReward"
#define kSDTTaskStatusKey                   @"SDTTaskStatus"
#define kSDTTooFastMSKey                    @"SDTTooFastMS"
#define kSDTTrialsToBonusKey                @"SDTTrialsToBonus"
#define kSDTValidFAPunishMSKey              @"SDTValidFAPunishMS"
#define kSDTValidMissPunishMSKey            @"SDTValidMissPunishMS"
#define kSDTValidRewardAdjustmentMSKey      @"SDTValidRewardAdjustmentMS"

#define kSDTHighEffortRewardJitterKey       @"SDTHighEffortRewardJitter"
#define kSDTLowEffortRewardJitterKey        @"SDTLowEffortRewardJitter"
#define kSDTRewardJitterKey                 @"SDTRewardJitter"

#define kSDTRewardValidMissMSKey            @"SDTRewardValidMissMS"
#define kSDTRewardValidFAMSKey              @"SDTRewardValidFAMS"
#define kSDTRewardInvalidMissMSKey          @"SDTRewardInvalidMissMS"
#define kSDTRewardInvalidFAMSKey            @"SDTRewardInvalidFAMS"
#define kSDTHighEffortRewardValidMissMSKey  @"SDTHighEffortRewardValidMissMS"
#define kSDTHighEffortRewardValidFAMSKey    @"SDTHighEffortRewardValidFAMS"
#define kSDTHighEffortRewardInvalidMissMSKey @"SDTHighEffortRewardInvalidMissMS"
#define kSDTHighEffortRewardInvalidFAMSKey  @"SDTHighEffortRewardInvalidFAMS"
#define kSDTLowEffortRewardValidMissMSKey   @"SDTLowEffortRewardValidMissMS"
#define kSDTLowEffortRewardValidFAMSKey     @"SDTLowEffortRewardValidFAMS"
#define kSDTLowEffortRewardInvalidMissMSKey @"SDTLowEffortRewardInvalidMissMS"
#define kSDTLowEffortRewardInvalidFAMSKey   @"SDTLowEffortRewardInvalidFAMS"

#define kSDTHighEffortRewardJitterKey       @"SDTHighEffortRewardJitter"
#define kSDTLowEffortRewardJitterKey        @"SDTLowEffortRewardJitter"
#define kSDTRewardJitterKey                 @"SDTRewardJitter"

#import "SDTStimuli.h"
#import "SignalDetection5.h"

extern long                     attendLoc;
extern BlockStatus              IDBlockStatus;
extern BOOL                     brokeDuringStim;
extern short                    keyCode;
extern BOOL                     resetFlag;
extern long                     trialCounter;
extern SignalDetection5         *task;

#endif  /* NoGlobals */
#endif /* SDT_h */

