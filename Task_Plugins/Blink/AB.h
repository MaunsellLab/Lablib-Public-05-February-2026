/*
 *  AB.h
 *  Blink
 *
 *  Copyright 2006-2026 All rights reserved.
 *
 */

@import AppKit;
#import <Lablib/LLStandardDataEvents.h>

#define kMaxDelays          12          // one greater to allow for an unused 0 index
#define kMaxNumEOTDisplayed 6
#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha, was 0.6321)

#define xKeyCode            7

// Required global defines

#define kABNoStaircaseKey          @"ABNoStaircase"
#define repMultiplier(t) ((t <= kLeftTrial) ? abTask.pBS->totalRepsPerBlock / kNumTrialTypes : 1)

// The following should be changed to be unique for each application

typedef NS_ENUM (long, MyEOTTypes) {kMyEOTHit = 0, kMyEOTMiss, kMyEOTCorrectReject, kMyEOTFalseAlarm, kMyEOTTypes};
typedef NS_ENUM (short, TrialType) {kRightTrial = 0, kLeftTrial, kRightDelayTrial, kLeftDelayTrial, kNumTrialTypes};
typedef NS_ENUM (short, TargetType) {kNonTarget = -1, kRightTarget = 0, kLeftTarget, kNumTargets};

enum {kUniform = 0, kExponential};

typedef struct TrialDesc {
    TrialType type;                     // type of trial
    long    numStim;                    // number of stimuli in trial
    long    rightRespIndex;             // position in sequence for right target
    long    leftRespIndex;              // position in sequence for left target
    long    delayStim;                  // delay of delayed target
    long    delayIndex;                 // delay index of delayed target
} TrialDesc;

// A structure that encapsulates the TrialDesc and stimulus sequence for one trial.
typedef struct TrialData {
    TrialDesc trialDesc;
    NSArray *stimSequence;
} TrialData;

// In BlockStatus the zero index for the delay entries is 0 frame delay.  This is the only valid entry for the
// right target.  This entry is invalid for left and both trials. numDelays is therefore one greater
// the actual number of left delays displayed.

typedef struct BlockStatus {
    long    numDelays;                      // number of delays for left targets
    long    delayStim[kMaxDelays];          // the individual delay values, in units of stimulus cycles
    long    numRepsEachDelay[kMaxDelays];   // number of reps per block for each dela
    long    repsDone[kNumTrialTypes][kMaxDelays];  // number of reps done across all blocks
    long    totalRepsPerBlock;              // number of stimuli in each block
    long    numDoneThisBlock;               // trials done for the current block
    long    numDoneFutureBlocks;            // trials done for future blocks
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
	long	responseTimeMS;
	long	tooFastMS;
	long	rewardMS;
} BehaviorSetting;

// parameters set in the Stimulus controller
typedef struct StimSetting {
	long	stimDurFrames;
	long	interstimDurFrames;
	long	stimDistribution;
    float	minTargetOnTimeS;
    float	maxTargetOnTimeS;
    float   targetTauS;
	float	frameRateHz;
} StimSetting;

#ifndef	NoGlobals

#define kABDelayArrayKey           @"ABDelayArray"
#define kABBlockLimitKey           @"ABBlockLimit"
#define kABErrorTimeoutMSKey       @"ABErrorTimeoutMS"
#define kABDoFreeRunKey            @"ABDoFreeRun"
#define kABFontSizePtKey           @"ABFontSizePt"
#define kABHighlightTargetsKey     @"ABHighlightTargets"
#define kABInterstimDurFramesKey   @"ABInterstimDurFrames"
#define kABMissTimeoutMSKey        @"ABMissTimeoutMS"
#define kABMaxPreStimSKey          @"ABMaxPreStimS"
#define kABMeanComputedKey         @"ABMeanComputed"
#define kABMinPreStimSKey          @"ABMinPreStimS"
#define kABNoStaircaseKey          @"ABNoStaircase"
#define kABNontargetContrastPCKey  @"ABNontargetContrastPC"
#define kABNumBlocksPauseKey       @"ABNumBlocksPause"
#define kABNumDelaysKey            @"ABNumDelays"
#define kABReactMSKey              @"ABReactMS"
#define kABStimDistributionKey     @"ABStimDistribution"
#define kABStimDurFramesKey        @"ABStimDurFrames"
#define kABStimLeadMSKey           @"ABStimLeadMS"
#define kABTargetTauSKey           @"ABTargetTauS"
#define kABTaskStatusKey           @"ABTaskStatus"
#define kABTooFastMSKey            @"ABTooFastMS"

#import "ABStimuli.h"
#import "Blink.h"

extern Blink *abTask;

#endif  /* NoGlobals */
