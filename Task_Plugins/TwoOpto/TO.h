/*
 *  TO.h
 *  TwoOpto
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/TwoOptoreated for Supriya Ghose to allow control of d' using effort.  It is closely modeled on 
 * SignalDetection2, and uses the same keywords as SignalDetection2. It differs primarily in the way that
 * sample and test orientations are selected.
 *
 *  Copyright 2015-2026 All rights reserved.
 *
 */

#ifndef TO_h
#define TO_h

@import AppKit;
//#import <Lablib/LLScheduleController.h>

#define kLaserBit           0x0008
#define	kLeverBit			0x0002

#define	kMaxStimuli         12

// The following should be changed to be unique for each application

typedef NS_ENUM(long, LEDChannels) {kOpto0Channel, kOpto1Channel};
typedef NS_ENUM(long, TrialType) {kVisOnly = 0, kVisOpto0, kVisOpto1, kVisOpto01, kVisTopUp, kTrialTypes};

enum {kNoProbe = 0, kVisual, kOnePhoton, kTwoPhoton, kStimTypes};
enum {  kFixOnDigitOutCode = 0x0010,
        kFixateDigitOutCode = 0x0020,
        kStimulusOnDigitOutCode = 0x0030,
        kStimulusOffDigitOutCode = 0x0040,
        kSaccadeDigitOutCode = 0x0050,
        kTrialEndDigitOutCode = 0x0060,
        kTrialStartDigitOutCode = 0x0090};

typedef struct TrialDesc {                          // description of one trial
    BOOL    syntheticData;
    long    preStimMS;
    TrialType stimulusIndex;
    float   contrastPC;
    float   opto0PowerMW;
    float   opto1PowerMW;
    long    visualDurMS;
    long    opto0DelayMS;
    long    opto0DurMS;
    long    opto0RampMS;
    long    opto1DelayMS;
    long    opto1DurMS;
    long    opto1RampMS;
} TrialDesc;

typedef struct BlockStatus {
    float   contrastValuesPC[kTrialTypes];          // list of the contrast values
    float   power0ValuesMW[kTrialTypes];            // list of the power values
    float   power1ValuesMW[kTrialTypes];            // list of the power values
    long    numRepsEachStim[kTrialTypes];           // num reps of each trialtyp
    long	repsRemainingEachStim[kTrialTypes];     // num reps of each stim remaining;
    long    repsDoneThisBlock;                      // num trials done in this block
    long    repsPerBlock;                           // num of reps in a block
	long	blocksDone;                             // number of blocks completed
    long	blockLimit;                             // number of blocks before stopping
} BlockStatus;

// put parameters set in the Stimulus controller

typedef struct StimSetting {
    long    stimDurMS;
	long	stimOnTimeMS;
	float	eccentricityDeg;
	float	polarAngleDeg;
	float	driftDirectionDeg;
	float	contrastPC;
	long	contrasts;
    long	contrastScale;
	float	maxContrastPC;
	float	minContrastPC;
} StimSetting;

#define kTOSavedDate        @"TOSavedDate"

#ifndef	NoGlobals

// Behavior settings dialog

#define kTOBlockLimitKey            @"TOBlockLimit"
#define kTOPlaySoundsKey            @"TOPlaySounds"
#define kTOErrorTimeoutMSKey        @"TOErrorTimeoutMS"
#define kTOIntertrialMS             @"TOIntertrialMS"
#define kTOIntertrialMSKey          @"TOIntertrialMS"
#define kTOIntertrialJitterPCKey    @"TOIntertrialJitterPC"
#define kTOMissTimeoutMSKey         @"TOMissTimeoutMS"
#define kTOReactMSKey               @"TOReactMS"
#define kTOTaskStatusKey            @"TOTaskStatus"
#define kTOTooFastMSKey             @"TOTooFastMS"

#define kTOMinRunTimeS              @"TOMinRunTime"
#define kTOTotalRunTimeS            @"TOTotalRunTime"

// Stimulus settings dialog for visual stimulus
#define kTOContrastPCKey            @"TOContrastPC"
#define kTOPreStimMaxMSKey          @"TOPreStimMaxMS"
#define kTOPreStimMinMSKey          @"TOPreStimMinMS"
#define kTOOpto0DurMSKey            @"TOOpto0DurMS"
#define kTOOpto0DelayMSKey          @"TOOpto0DelayMS"
#define kTOOpto0PowerMWKey          @"TOOpto0PowerMW"
#define kTOOpto0RampMSKey           @"TOOpto0RampMS"
#define kTOOpto1DelayMSKey          @"TOOpto1DelayMS"
#define kTOOpto1DurMSKey            @"TOOpto1DurMS"
#define kTOOpto1PowerMWKey          @"TOOpto1PowerMW"
#define kTOOpto1RampMSKey           @"TOOpto1RampMS"
#define kTORepsArrayKey             @"TORepsArray"
#define kTOStimulusArrayKey         @"TOStimulusArray"
#define kTOTopUpContrastPCKey       @"TOTopUpContrastPC"
#define kTOVisualDurMSKey           @"TOVisualDurMS"

#define kTO1PPulsePowerMWKey        @"TO1PPulsePowerMW"

#import "TOStimuli.h"
#import "TwoOpto.h"

extern BOOL                     resetFlag;
extern TwoOpto                  *task;

#endif

#endif // TO_h

