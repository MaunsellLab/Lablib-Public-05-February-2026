/*
 *  SDS.h
 *  SignalDetection4
 *
 * Support plugin created for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * Si/Users/Shared/Lablib-Plugins/OptiPulse/OptiPulse.xcodeprojgnalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2024. All rights reserved.
 *
 */
#import <Lablib/Lablib.h>

#ifndef SDS_h
#define SDS_h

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
    float       laserPowerMW;                       // flag for optional optical stimulation power (mW)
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

extern NSString *SDSAcquireMSKey;
extern NSString *SDSBreakPunishMSKey;
extern NSString *SDSCountFAKey;
extern NSString *SDSCueMSKey;
extern NSString *SDSChageScaleKey;
extern NSString *SDSDoSoundsKey;
extern NSString *SDSEyeToUseKey;
extern NSString *SDSFixateKey;
extern NSString *SDSFixGraceMSKey;
extern NSString *SDSFixJitterPCKey;
extern NSString *SDSFixOffDelayMSKey;
extern NSString *SDSFixOffDelayJitterPCKey;
extern NSString *SDSFixWindowWidthDegKey;
extern NSString *SDSIntertrialMSKey;
extern NSString *SDSIntertrialJitterPCKey;
extern NSString *SDSInvalidFAPunishMSKey;
extern NSString *SDSInvalidMissPunishMSKey;
extern NSString *SDSInvalidRewardAdjustmentMSKey;
extern NSString *SDSLeftRewardPCKey;
extern NSString *SDSMatchRewardMSKey;
extern NSString *SDSNontargetContrastPCKey;
extern NSString *SDSRandomTargetSpotsKey;
extern NSString *SDSRespSpotSizeDegKey;
extern NSString *SDSRespWindowWidthDegKey;
extern NSString *SDSRewardInvalidCRMSKey;
extern NSString *SDSRewardInvalidHitMSKey;
extern NSString *SDSRewardValidCRMSKey;
extern NSString *SDSRewardValidHitMSKey;
extern NSString *SDSHighEffortRewardInvalidCRMSKey;
extern NSString *SDSHighEffortRewardInvalidHitMSKey;
extern NSString *SDSHighEffortRewardValidCRMSKey;
extern NSString *SDSHighEffortRewardValidHitMSKey;
extern NSString *SDSLowEffortRewardInvalidCRMSKey;
extern NSString *SDSLowEffortRewardInvalidHitMSKey;
extern NSString *SDSLowEffortRewardValidCRMSKey;
extern NSString *SDSLowEffortRewardValidHitMSKey;
extern NSString *SDSSaccadeTimeMSKey;
extern NSString *SDSSpeakRewardKey;
extern NSString *SDSTargetSpotDelayMSKey;
extern NSString *SDSTargetSpotDelayJitterPCKey;
extern NSString *SDSTooFastMSKey;
extern NSString *SDSTrialsToBonusKey;
extern NSString *SDSValidFAPunishMSKey;
extern NSString *SDSValidMissPunishMSKey;
extern NSString *SDSValidRewardAdjustmentMSKey;

extern NSString *SDSHighEffortRewardJitterKey;
extern NSString *SDSLowEffortRewardJitterKey;
extern NSString *SDSRewardJitterKey;

extern NSString *SDSDoSideKey;
extern NSString *SDSDoRWLossSoundsKey;
extern NSString *SDSRedoIncompValidMatchKey;
extern NSString *SDSRedoIncompValidNonmatchKey;
extern NSString *SDSRedoIncompInvalidMatchKey;
extern NSString *SDSRedoIncompInvalidNonmatchKey;

//Temporary**

extern NSString *SDSRewardValidMissMSKey;
extern NSString *SDSRewardValidFAMSKey;
extern NSString *SDSRewardInvalidMissMSKey;
extern NSString *SDSRewardInvalidFAMSKey;
extern NSString *SDSHighEffortRewardValidMissMSKey;
extern NSString *SDSHighEffortRewardValidFAMSKey;
extern NSString *SDSHighEffortRewardInvalidMissMSKey;
extern NSString *SDSHighEffortRewardInvalidFAMSKey;
extern NSString *SDSLowEffortRewardValidMissMSKey;
extern NSString *SDSLowEffortRewardValidFAMSKey;
extern NSString *SDSLowEffortRewardInvalidMissMSKey;
extern NSString *SDSLowEffortRewardInvalidFAMSKey;

// Stimulus settings dialog

extern NSString *SDSKdlPhiDegKey;
extern NSString *SDSKdlThetaDegKey;
extern NSString *SDSRadiusDegKey;
extern NSString *SDSSeparationDegKey;
extern NSString *SDSSpatialFreqCPDKey;
extern NSString *SDSSpatialPhaseDegKey;
extern NSString *SDSTemporalFreqHzKey;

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

