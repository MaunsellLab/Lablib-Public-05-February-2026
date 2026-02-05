/*
 *  ARF.h
 *  ARFMap
 *
 *  Copyright 2004-2025. All rights reserved.
 *
 */

#import <Lablib/Lablib.h>

#define kMinGatePorchMS     25

// The following should be changed to be unique for each application
enum { kTrialStartDigitOutCode =    0x0310,
       kFixOnDigitOutCode =         0x0320,
       kFixateDigitOutCode =        0x0330,
       kStimulusOnDigitOutCode =    0x0340,
       kStimulusOffDigitOutCode =   0x0350,
       kTrialEndDigitOutCode =      0x0360,
       kJuiceOnDigitOutCode =       0x0370,
       kARFMapDigitOutCode =        0x0380,
       kPulseTrainOnDigitOutCode =  0x0390,
       kToneAloneOnDigitOutCode =   0x0400,
       kLaserAloneOnDigitOutCode =  0x0410,
       kToneLaserOnDigitOutCode =   0x0420,};

//enum {kLeftArrowKey = 123, kRightArrowKey, kDownArrowKey, kUpArrowKey};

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

#define kARFLaserPowerMWKey         @"ARFLaserPowerMW"

typedef struct TaskSetting {
    long	toneDurationMS;
    long	intertrialMS;
    long	acquireMS;
    long	fixateMS;
    long	fixateJitterPC;
    float	fixWinWidthDeg;
} TaskSetting;

typedef struct BlockStatus {

    long    noReps;
    long    noLaserReps;
    long    noToneLaserReps;
    long    toneRepsRemaining;
    long    laserRepsRemaining;
    long    toneLaserRepsRemaining;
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
extern NSString *ARFNoRepsKey;
extern NSString *ARFNoRepsLaserKey;
extern NSString *ARFNoRepsToneLaserKey;
extern NSString *ARFSubjectNumberKey;
extern NSString *ARFToneDelayMSKey;

#import "ARFStimuli.h"
#import "ARFMap.h"
//#import <LablibITC18/LLITC18PulseTrainDevice.h>
@class ARFDigitalOut;

extern ARFDigitalOut            *digitalOut;
extern ARFMap                   *task;
extern LLScheduleController		*scheduler;
extern ARFStimuli				*stimuli;
extern long                     trialCounter;

extern BlockStatus             blockStatus;
extern TaskSetting             taskSetting;
extern short                   keyCode;
extern BOOL                    resetFlag;
extern LLScheduleController    *scheduler;
//extern LLITC18PulseTrainDevice *stimTrainDevice;                // Device for laser stimulation
extern LLPulseTrainDevice *stimTrainDevice;                // Device for laser stimulation

