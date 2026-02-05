/*
 *  SDS.h
 *  SignalDetection4
 *
 * Support plugin created for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * Si/Users/Shared/Lablib-Plugins/OptiPulse/OptiPulse.xcodeprojgnalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright (c) 2015-2020 All rights reserved.
 *
 */

#ifndef SDS_h
#define SDS_h

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

#define kMinGatePorchMS     25

// The following should be changed to be unique for each application

enum AttendType {kSelect = 0, kEffort, kAttendTypes};
enum Outcomes {kHit = 0, kFA, kMiss, kCR, kOutcomes};
enum {kAttend0 = 0, kAttend1, kLocations};
enum {kCue0 = 0, kCue1, kCueTypes}; //Temporary: SG
enum {kLinear = 0, kLogarithmic};
enum {kUniform = 0, kExponential};
enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};
enum {kRewardFixed = 0, kRewardVariable};
enum {kSampleStim = 0, kTestStim, kStimTypes};
enum {  kFixOnDigitOutCode =         0x0010,
        kFixateDigitOutCode =        0x0020,
        kStimulusOnDigitOutCode =    0x0030,
        kStimulusOffDigitOutCode =   0x0040,
        kSaccadeDigitOutCode =       0x0050,
        kTrialEndDigitOutCode =      0x0060,
        kTrialStartDigitOutCode =    0x0090,
        kCueOnDigitOutCode =         0x0100, // SG
        kCueOffDigitOutCode =        0x0110, // SG
        kReactDigitOutCode =         0x0190, // SG
        kJuiceOnDigitOutCode =       0x0200, // SG
        kTargetOnDigitOutCode =      0x0070, // SG
        kFixOffDigitOutCode =        0x0080, // SG
        kPulseTrainOnDigitOutCode =  0x0210}; // SG

#define kSDSAttentionTypeKey        @"SDSAttentionType"

#define kSDSChangeScaleKey          @"SDSChangeScale"
#define kSDSFixateMSKey             @"SDSFixateMS"
#define kSDSOrientationChangesKey   @"SDSOrientationChanges"
#define kSDSMaxDirChangeDegKey      @"SDSMaxDirChangeDeg"
#define kSDSMinDirChangeDegKey      @"SDSMinDirChangeDeg"
#define kSDSRespTimeMSKey           @"SDSRespTimeMS"

// Keys for change array

#define kSDSChangeArrayKey          @"SDSChangeArray"
#define kSDSChangeKey               @"change"
#define kSDSValidRepsKey            @"valid"
#define kSDSValidStimRepsKey        @"validStim"
#define kSDSInvalidRepsKey          @"invalid"
#define kSDSInvalidStimRepsKey      @"invalidStim"
#define kSDSValidRepsHEKey          @"validHE"
#define kSDSValidStimRepsHEKey      @"validHEStim"
#define kSDSInvalidRepsHEKey        @"invalidHE"
#define kSDSInvalidStimRepsHEKey    @"invalidHEStim"
#define kSDSValidRepsLEKey          @"validLE"
#define kSDSValidStimRepsLEKey      @"validLEStim"
#define kSDSInvalidRepsLEKey        @"invalidLE"
#define kSDSInvalidStimRepsLEKey    @"invalidLEStim"

#define kSDSBlockLimitKey           @"SDSBlockLimit"
#define kSDSInvalidDecoyTrialsKey   @"SDSInvalidDecoyTrials"
#define kSDSInvalidInstructTrialsKey @"SDSInvalidInstructTrials"
#define kSDSValidDecoyTrialsKey     @"SDSValidDecoyTrials"
#define kSDSValidInstructTrialsKey  @"SDSValidInstructTrials"

#define	kMaxOriChanges			12

// Stimulus Parameters

#define kSDSDelayFromSampleMSKey    @"SDSDelayFromSampleMS"
#define kSDSInterstimJitterPCKey    @"SDSInterstimJitterPC"
#define kSDSSampleMSKey             @"SDSSampleMS"
#define kSDSStimJitterPCKey         @"SDSStimJitterPC"
#define kSDSTestMSKey               @"SDSTestMS"
#define kSDSInterstimMSKey          @"SDSInterstimMS"
#define kSDSInvalidPCKey            @"SDSInvalidPC"
#define kSDSWrongTargetAlphaKey     @"SDSWrongTargetAlpha"
#define kSDSNonTargetCueAlphaKey    @"SDSNonTargetCueAlpha"
#define kSDSTargetCueAlphaKey       @"SDSTargetCueAlpha"
#define kSDSSpatialPhaseDegKey      @"SDSSpatialPhaseDeg"
#define kSDSTemporalFreqHzKey       @"SDSTemporalFreqHz"

#define kSDSLaserPowerMWKey         @"SDSLaserPowerMW"

typedef struct {
	long	levels;				// number of active stimulus levels
	float   maxValue;			// maximum stimulus value (i.e., direction change in degree)
	float   minValue;			// minimum stimulus value
} StimParams;

typedef struct StimDesc {
	long	stimType;
	long	stimFrames;         // gabor frames
    long    gaborStartFrame;    // first gabor frame
    long    gaborEndFrame;      // final gabor frame
    BOOL    doLaser;            // laser stimulation?
    long    laserStartFrame;    // first laser frame
    long    laserGateMS;        // delay from laser gate to laser pulses
    long    stimEndFrame;       // last frame with either gabor or laser
	float	contrastPC[kLocations];
	float	directionDeg[kLocations];
    BOOL    isTarget[kLocations];
} StimDesc;

// The indices and oriDeg in TrialSide are all based on sample orientation being equal to 0¡.  Only the StimDescs
// created in SDSStimuli have the final orientations, which are offset by the base orientations of the Gabors.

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
    BOOL        toBeRedone;                         // flag to repeat exact same trial
    long        rewardMS;                           // reward for this trial
    long        attendLoc;                          // attended (valid) location
    long        correctLoc;                         // correct location (same as attendLoc on valid trials)
    TrialSide   trialSide[kLocations];              // description of stimuli on each side
    long	    attentionType;                      // Attention type: Selective or Effort (kSelect or kEffort)
} TrialDesc;

typedef struct BlockStatus {
    long	numOri;                                 // num valid ori changes active
    float	orientationsDeg[kMaxOriChanges];        // valid ori changes, 0 is match, 1 to numOri+1 non-match
    long    validReps[kMaxOriChanges];              // num unstimulated reps of each valid ori change
    long    validStimReps[kMaxOriChanges];          // num stimulated reps of each valid ori change
    long    invalidReps[kMaxOriChanges];            // num unstimulated reps of each invalid ori change
    long    invalidStimReps[kMaxOriChanges];        // num stimulated reps of each invalid ori change
    long    repsDone;                               // num trials done in this block
    long    repsPerSide;                            // num trials to be done in each block
    long    validRepsRemaining[2][kMaxOriChanges];  // num valid trials remaining; 2 for base ori/orthog ori
    long    validStimRepsRemaining[2][kMaxOriChanges];  // num valid trials remaining; 2 for base ori/orthog ori
    long    invalidRepsRemaining[2][kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    invalidStimRepsRemaining[2][kMaxOriChanges];// num invalid trials remaining; 2 for base ori/orthog ori
    long    validInstructTrials;                    // num instruction and decoy trials to do and which have been done
    long    invalidInstructTrials;                  // .
    long    validInstructDone;                      // .
    long    invalidInstructDone;                    // .
    long    validDecoyTrials;
    long    invalidDecoyTrials;
    long    validDecoyDone;
    long    invalidDecoyDone;
	long	sidesDone;                              // number of sides (out of kLocations) done
	long	blockLimit;                             // number of blocks before stopping
	long	blocksDone;                             // number of blocks completed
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


#ifndef	NoGlobals

// Behavior settings dialog

#define kSDSAcquireMSKey                        @"SDSAcquireMS"
#define kSDSBreakPunishMSKey                    @"SDSBreakPunishMS"
#define kSDSCountFAKey                          @"SDSCountFA"
#define kSDSCueMSKey                            @"SDSCueMS"
#define kSDSDoSoundsKey                         @"SDSDoSounds"
#define kSDSEyeToUseKey                         @"SDSEyeToUse"
#define kSDSFixateKey                           @"SDSFixate"
#define kSDSFixGraceMSKey                       @"SDSFixGraceMS"
#define kSDSFixJitterPCKey                      @"SDSFixJitterPC"
#define kSDSFixOffDelayMSKey                    @"SDSFixOffDelayMS"
#define kSDSFixOffDelayJitterPCKey              @"SDSFixOffDelayJitterPC"
#define kSDSFixWindowWidthDegKey                @"SDSFixWindowWidthDeg"
#define kSDSIntertrialMSKey                     @"SDSIntertrialMS"
#define kSDSIntertrialJitterPCKey               @"SDSIntertrialJitterPC"
#define kSDSInvalidFAPunishMSKey                @"SDSInvalidFAPunishMS"
#define kSDSInvalidMissPunishMSKey              @"SDSInvalidMissPunishMS"
#define kSDSInvalidRewardAdjustmentMSKey        @"SDSInvalidRewardAdjustmentMS"
#define kSDSLeftRewardPCKey                     @"SDSLeftRewardPC"
#define kSDSMatchRewardMSKey                    @"SDSMatchRewardMS"
#define kSDSNontargetContrastPCKey              @"SDSNontargetContrastPC"
#define kSDSRandomTargetSpotsKey                @"SDSRandomTargetSpots"
#define kSDSRespSpotSizeDegKey                  @"SDSRespSpotSizeDeg"
#define kSDSRespWindowWidthDegKey               @"SDSRespWindowWidthDeg"
#define kSDSRewardInvalidCRMSKey                @"SDSRewardInvalidCRMS"
#define kSDSRewardInvalidHitMSKey               @"SDSRewardInvalidHitMS"
#define kSDSRewardValidCRMSKey                  @"SDSRewardValidCRMS"
#define kSDSRewardValidHitMSKey                 @"SDSRewardValidHitMS"
#define kSDSHighEffortRewardInvalidCRMSKey      @"SDSHighEffortRewardInvalidCRMS"
#define kSDSHighEffortRewardInvalidHitMSKey     @"SDSHighEffortRewardInvalidHitMS"
#define kSDSHighEffortRewardValidCRMSKey        @"SDSHighEffortRewardValidCRMS"
#define kSDSHighEffortRewardValidHitMSKey       @"SDSHighEffortRewardValidHitMS"
#define kSDSLowEffortRewardInvalidCRMSKey       @"SDSLowEffortRewardInvalidCRMS"
#define kSDSLowEffortRewardInvalidHitMSKey      @"SDSLowEffortRewardInvalidHitMS"
#define kSDSLowEffortRewardValidCRMSKey         @"SDSLowEffortRewardValidCRMS"
#define kSDSLowEffortRewardValidHitMSKey        @"SDSLowEffortRewardValidHitMS"
#define kSDSSaccadeTimeMSKey                    @"SDSSaccadeTimeMS"
#define kSDSSpeakRewardKey                      @"SDSSpeakReward"
#define kSDSTargetSpotDelayMSKey                @"SDSTargetSpotDelayMS"
#define kSDSTargetSpotDelayJitterPCKey          @"SDSTargetSpotDelayJitterPC"
#define kSDSTooFastMSKey                        @"SDSTooFastMS"
#define kSDSTrialsToBonusKey                    @"SDSTrialsToBonus"
#define kSDSValidFAPunishMSKey                  @"SDSValidFAPunishMS"
#define kSDSValidMissPunishMSKey                @"SDSValidMissPunishMS"
#define kSDSValidRewardAdjustmentMSKey          @"SDSValidRewardAdjustmentMS"

#define kSDSHighEffortRewardJitterKey           @"SDSHighEffortRewardJitter"
#define kSDSLowEffortRewardJitterKey            @"SDSLowEffortRewardJitter"
#define kSDSRewardJitterKey                     @"SDSRewardJitter"

#define kSDSDoSideKey                           @"SDSDoSide"
#define kSDSDoRWLossSoundsKey                   @"SDSDoRWLossSounds"
#define kSDSRedoIncompValidMatchKey             @"SDSRedoIncompValidMatch"
#define kSDSRedoIncompValidNonmatchKey          @"SDSRedoIncompValidNonmatch"
#define kSDSRedoIncompInvalidMatchKey           @"SDSRedoIncompInvalidMatch"
#define kSDSRedoIncompInvalidNonmatchKey        @"SDSRedoIncompInvalidNonmatch"

#define kSDSRewardValidMissMSKey                @"SDSRewardValidMissMS"
#define kSDSRewardValidFAMSKey                  @"SDSRewardValidFAMS"
#define kSDSRewardInvalidMissMSKey              @"SDSRewardInvalidMissMS"
#define kSDSRewardInvalidFAMSKey                @"SDSRewardInvalidFAMS"
#define kSDSHighEffortRewardValidMissMSKey      @"SDSHighEffortRewardValidMissMS"
#define kSDSHighEffortRewardValidFAMSKey        @"SDSHighEffortRewardValidFAMS"
#define kSDSHighEffortRewardInvalidMissMSKey    @"SDSHighEffortRewardInvalidMissMS"
#define kSDSHighEffortRewardInvalidFAMSKey      @"SDSHighEffortRewardInvalidFAMS"
#define kSDSLowEffortRewardValidMissMSKey       @"SDSLowEffortRewardValidMissMS"
#define kSDSLowEffortRewardValidFAMSKey         @"SDSLowEffortRewardValidFAMS"
#define kSDSLowEffortRewardInvalidMissMSKey     @"SDSLowEffortRewardInvalidMissMS"
#define kSDSLowEffortRewardInvalidFAMSKey       @"SDSLowEffortRewardInvalidFAMS"

// Stimulus settings dialog

#define kSDSKdlPhiDegKey    @"SDSKdlPhiDeg"
#define kSDSKdlThetaDegKey    @"SDSKdlThetaDeg"
#define kSDSRadiusDegKey    @"SDSRadiusDeg"
#define kSDSSeparationDegKey    @"SDSSeparationDeg"
#define kSDSSpatialFreqCPDKey    @"SDSSpatialFreqCPD"

extern long		argRand;

#import "SDSStimuli.h"
#import "SignalDetection4.h"
#import <LablibITC18/LLITC18PulseTrainDevice.h>
@class SDSDigitalOut;

extern long                     attendLoc;
extern BlockStatus              IDBlockStatus;
extern BehaviorSetting          behaviorSetting;
extern BOOL                     brokeDuringStim;
extern short                    keyCode;
extern BOOL                     resetFlag;
extern LLScheduleController     *scheduler;
extern LLITC18PulseTrainDevice  *stimTrainDevice;                // Device for laser stimulation
extern long                     trialCounter;
extern SignalDetection4         *task;
extern LLScheduleController     *scheduler;

#endif  /* NoGlobals */
#endif /* SDS_h */


