/*
 *  STC.h
 *  Staircase
 *
 * Support plugin c/Users/Shared/Lablib-Plugins/Staircase
 *
 *  Copyright 2015-2026 All rights reserved.
 *
 */

#ifndef STC_h
#define STC_h

@import AppKit;

#define kQuestBeta          5
#define kQuestCondition     0
#define kQuestCriterion     0.8161       // performance level considered to be threshold (alpha)
#define kMaxStimuli         12

// The following should be changed to be unique for each application

typedef NS_ENUM(long, StimType) {kGaborType = 0, kOptoType, kStimTypes};

enum {kLinear = 0, kLogarithmic};
enum {kOptiChannel = 0, kQuenchChannel};
enum {kVisual, kOnePhoton, kTwoPhoton};
enum {  kFixOnDigitOutCode = 0x0010,
    kFixateDigitOutCode = 0x0020,
    kStimulusOnDigitOutCode = 0x0030,
    kStimulusOffDigitOutCode = 0x0040,
    kSaccadeDigitOutCode = 0x0050,
    kTrialEndDigitOutCode = 0x0060,
    kTrialStartDigitOutCode = 0x0090};

typedef struct {
    BOOL valid;
    long trials;
    float threshold;
    float confidenceInterval;
} QuestResults;

typedef struct {
    long    levels;     // number of active stimulus levels
    float   maxValue;   // maximum stimulus value
    float   factor;     // factor between values
} StimParams;

typedef struct TrialDesc {                          // description of one STCTrial
    BOOL    syntheticData;
    long    stimulusType;
    float   stimulusValue;
    long    preStimMS;
    long    contrastPC;
    float   optiPowerMW;
    float   quenchPowerMW;
    long    visualDurMS;
    long    optiDurMS;
    long    quenchDurMS;
    long    optiDelayMS;
    long    quenchDelayMS;
} TrialDesc;

typedef struct BlockStatus {
    StimType    stimType;                           // type of stimulus for staircase
    long        visualDurMS;                        // duration of visual stimulus
    long        minContrastPC;                      // minimum contrast %
    long        maxContrastPC;                      // maxiumum contrast %
    long        optoDurMS;                          // duration of optogenetic stimulus
    long        optoDelayMS;                        // optogentic delay relative to visual
    float       minPowerMW;                         // minimum power mW
    float       maxPowerMW;                         // maximum power mW
    long        quenchDurMS;                        // quench duration
    long        quenchDelayMS;                      // quench delay relative to visual
    float       quenchPowerMW;                      // quench power mW
} BlockStatus;

// put parameters set in the Stimulus controller

#define kSTCSavedDate               @"STCSavedDate"

// Quest settings dialog

#define kSTCContrastGuessKey        @"STCContrastGuess"
#define kSTCFARatePCKey             @"STCFARatePC"
#define kSTCLapseRatePCKey          @"STCLapseRatePC"
#define kSTCPowerGuessKey           @"STCPowerGuess"
#define kSTCSynthThresholdMWKey     @"STCSynthThresholdMW"
#define kSTCSynthThresholdPCKey     @"STCSynthThresholdPC"
#define kSTCTrialLimitKey           @"STCTrialLimit"

// Behavior settings dialog

#define kSTCErrorTimeoutMSKey       @"STCErrorTimeoutMS"
#define kSTCMissTimeoutMSKey        @"STCMissTimeoutMS"
#define kSTCRespLimitMSKey          @"STCRespLimitMS"               // needed for observing to post events

#define kSTCTaskStatusKey           @"STCTaskStatus"
#define kSTCMinRunTimeS             @"STCMinRunTime"
#define kSTCTotalRunTimeS           @"STCTotalRunTime"

// Stimulus settings dialog for visual stimulus

#define kSTCLEDTopupMultiKey        @"STCLEDTopupMulti"
#define kSTCLEDTopupProbKey         @"STCLEDTopupProb"
#define kSTCMaxContrastPCKey        @"STCMaxContrastPC"
#define kSTCMinContrastPCKey        @"STCMinContrastPC"
#define kSTCMinContrastTopupPCKey   @"STCMinContrastTopupPC"
#define kSTCMaxPowerMWKey           @"STCMaxPowerMW"
#define kSTCMinPowerMWKey           @"STCMinPowerMW"
#define kSTCPreStimMaxMSKey         @"STCPreStimMaxMS"
#define kSTCMinPowerTopupMWKey      @"STCMinPowerTopupMW"
#define kSTCPreStimMinMSKey         @"STCPreStimMinMS"
#define kSTCOptiDurMSKey            @"STCOptiDurMS"
#define kSTCOptiDelayMSKey          @"STCOptiDelayMS"
#define kSTCPostResponseMSKey       @"STCPostResponseMS"
#define kSTCPowersKey               @"STCPowers"
#define kSTCQuenchDelayMSKey        @"STCQuenchDelayMS"
#define kSTCQuenchDurMSKey          @"STCQuenchDurMS"
#define kSTCQuenchPowerMWKey        @"STCQuenchPowerMW"
#define kSTCStimTypeKey             @"STCStimType"
#define kSTCVisTopupMultiKey        @"STCVisTopupMulti"
#define kSTCVisTopupProbKey         @"STCVisTopupProb"
#define kSTCVisualDurMSKey          @"STCVisualDurMS"
#define kSTCVisualPeriodMSKey       @"STCVisualPeriodMS"

#define kSTC1PPulsePowerMWKey       @"STC1PPulsePowerMW"

#ifndef    NoGlobals

#import "STCStimuli.h"
#import "Staircase.h"

extern BlockStatus              blockStatus;
extern BOOL                     resetFlag;
extern STCStimuli               *stimuli;
extern Staircase                *task;

#endif /* NoGlobals */
#endif /* STC_h */
