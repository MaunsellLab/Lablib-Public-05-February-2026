/*
 *  PRF.h
 *  PlaidRFMap
 *
 *  Copyright 2006-2025 All rights reserved.
 *
 */

#ifndef PRF_h
#define PRF_h

@import AppKit;

#define kMaxContrasts       12
#define kMaxMapValues       6
#define kMaxSynthRate       100.0
#define kNumLeaderStimuli   3
#define kSpontSynthRate     10.0

// The following should be changed to be unique for each application

enum {kLinear = 0, kLogarithmic};
enum {kNormalStim = 0, kLeaderStim};
enum {kAuto = 0, kManual};
enum {kTrialStartDigitOutCode =  0x0010,
    kFixateDigitOutCode =      0x0020,
    kStimulusOnDigitOutCode =  0x0030,
    kStimulusOffDigitOutCode = 0x0040,
    kTargetOnDigitOutCode =    0x0050,
    kSaccadeDigitOutCode =     0x0060,
    kTrialEndDigitOutCode =    0x0070,
    kPlaidRFMapDigitOutCode =  0x0080,
    kFixOnDigitOutCode =       0x0090};

typedef struct TrialDesc {
    long    stimType;
    long    stimIndex;
    long    contrast0Index;
    long    contrast1Index;
    float   contrast0Value;
    float   contrast1Value;
    long    stimulusMS;
    long    poststimMS;
} TrialDesc;

typedef struct BlockStatus {
    long    contrasts;
    float   maxContrast;
    float   contrastFraction;
    float   contrastValues[kMaxContrasts];
    long    contrastsDone[kMaxContrasts][kMaxContrasts];
    long    stimRemainingThisBlock;
    long    leaderStimRemaining;        // leader stim -- don't appear in any other counts
    long    nextStimIndex;
    long    blockLimit;                 // number of blocks before stopping
    long    blocksDone;                 // number of blocks completed
} BlockStatus;

// Behavior settings dialog

#define kPRFBlockLimitKey           @"PRFBlockLimit"
#define kPRFContrastFactorKey       @"PRFContrastFactor"
#define kPRFContrastsKey            @"PRFContrasts"
#define kPRFDoLeaderKey             @"PRFDoLeader"
#define kPRFIntertrialMSKey         @"PRFIntertrialMS"
#define kPRFMaxContrastKey          @"PRFMaxContrast"
#define kPRFPrestimMSKey            @"PRFPrestimMS"
#define kPRFStimDurationMSKey       @"PRFStimDurationMS"
#define kPRFStimJitterPCKey         @"PRFStimJitterPC"
#define kPRFStimTablesKey           @"PRFStimTables"
#define kPRFStimRepsPerBlockKey     @"PRFStimRepsPerBlock"
#define kPRFTaskStatusKey           @"PRFTaskStatus"
#define kPRFPoststimJitterPCKey     @"PRFPoststimJitterPC"
#define kPRFPoststimMSKey           @"PRFPoststimMS"

#import "PlaidRFMap.h"

extern PlaidRFMap *task;

#endif // PRF_h
