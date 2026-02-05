/*
 *  ARF.h
 *  ARFMap
 *
 *  Created by John Maunsell on 12/25/04.
 *  Copyright 2004-2020 All rights reserved.
 *
 */

#import <AppKit/AppKit.h>
#import <Lablib/Lablib.h>

// The following should be changed to be unique for each application
enum { kTrialStartDigitOutCode =  0x0310,
       kFixOnDigitOutCode =       0x0320,
       kFixateDigitOutCode =      0x0330,
       kStimulusOnDigitOutCode =  0x0340,
       kStimulusOffDigitOutCode = 0x0350,
       kTrialEndDigitOutCode =    0x0360,
       kJuiceOnDigitOutCode =     0x0370,
       kARFMapDigitOutCode =      0x0380,};

enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};

#define	kRewardBit				0x0001
typedef enum {kLeverChannel = 0, kVBLChannel, kFirstSpikeChannel} ARFChannel;

// ??? These should be removed

#define 	kLeverBit				(0x0001 << kLeverChannel)
#define		kRewardBit				0x0001
#define		kSpikeChannels			2						// One channels spikes, one channel stim pulses
#define		kSamplePeriodMS			5
#define		kSamplePeriodS			(kSamplePeriodMS / 1000.0)
#define		kTimestampTickMS		1
#define		kMaxHists				8

typedef struct TaskSetting {
    long	toneDurationMS;
    long	intertrialMS;
    long	acquireMS;
    long	fixateMS;
    long	fixateJitterPC;
    float	fixWinWidthDeg;
} TaskSetting;


typedef struct BlockStatus {

    long    noResps;
    long    repsRemaining;
    long    repsDone;
    long	blocksDone;				// number of blocks completed
    long	blockLimit;				// number of blocks before stopping
} BlockStatus;


extern NSString *ARFAcquireMSKey;
extern NSString *ARFDoFixateKey;
extern NSString *ARFDoARFMapKey;
extern NSString *ARFDoSoundsKey;
extern NSString *ARFFixateJitterPCKey;
extern NSString *ARFFixateMSKey;
extern NSString *ARFFixWindowWidthDegKey;
extern NSString *ARFIntertrialMSKey;
extern NSString *ARFRewardMSKey;
extern NSString *ARFFixBackColorKey;
extern NSString *ARFFixForeColorKey;
extern NSString *ARFTaskModeKey;
extern NSString *ARFToneDurationMSKey;
extern NSString *ARFBlockLimitKey;
extern NSString *ARFToneIntensityKey;
extern NSString *ARFNoRespsKey;
extern NSString *ARFSubjectNumberKey;

#import "ARFStimuli.h"
@class ARFDigitalOut;


extern ARFDigitalOut            *digitalOut;
extern LLTaskPlugIn				*task;
extern LLScheduleController		*scheduler;
extern ARFStimuli				*stimuli;
extern long                     trialCounter;

extern BlockStatus             blockStatus;
extern TaskSetting             taskSetting;
extern short                   keyCode;
extern BOOL                    resetFlag;
extern LLScheduleController    *scheduler;

