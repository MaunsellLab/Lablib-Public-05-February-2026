//
//  LLBehaveMonitor.h
//  Lablib
//
//  Protocol specifying required method for LLBehaveMonitors
//
//  Created by John Maunsell on 1/3/21.

#ifndef LLBehaveMonitor_h
#define LLBehaveMonitor_h

@import AppKit;
#import <Lablib/LLDataDoc.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLEyeWindow.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLBehaveStates.h>

typedef NS_ENUM(NSInteger, AnimalConfig) {
    kMonkeyConfig = 0,
    kMouseConfig
};

#define kLogBehaviorsKey    @"LLLogBehaviors"

@class LLTaskPlugIn;

typedef NS_ENUM(unsigned int, EyeToUse) {kUseLeftEye = 0, kUseRightEye, kUseBothEyes};

@interface LLBehaveMonitor : NSObject {

}

@property long acquireMS;                                   // time to acquire
@property double acquireStartDayTimeS;
@property (retain, readonly) LLDataDeviceController *dataController;
@property (retain, readonly) LLDataDoc *dataDoc;
@property long diodeDelayMS;                                // delay from photodiode to onset of response target
@property long diodeTrialTimeMS;                            // photodiode trial time (pd time - lever down time)
@property BOOL doFreeRun;
@property float earlyReleaseRate;
@property EOTType eotCode;
@property EyeToUse eyeToUse;
@property float fixWindowWidthDeg;
@property long numResettle;
@property BOOL playResettleSounds;
@property BOOL playSounds;
@property long prestimTimeMS;                               // expected delay between lever down and stimulus on
@property long prestimStartTrialTimeMS;                     // trial time prestim started on current trial
@property long reactMS;                                     // reaction time limit
@property long reactTimeMS;                                 // reaction time (response time - stim time)
@property long responseTrialTimeMS;                         // response trial time (response time - lever down time)
@property long settleMS;
@property BehaveStates state;
@property double targetOnDayTimeS;
@property (retain, readonly) LLTaskPlugIn *task;
@property long tooFastMS;                                   // too fast response time limit
@property double trialStartDayTimeS;                        // time of day collection started at beginning of trial
@property BOOL waitIfBlocked;
@property BOOL useDiode;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
- (void)markPrestimStart;
- (void)markTargetOn;
- (void)postAcquireTime;
- (void)processResponse;
- (void)startTrial;
- (void)update;

@end

#endif /* LLBehaveMonitor_h */
