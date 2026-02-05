//
// LLBehaveMonitorController.h
// Lablib
//
// Copyright 2020-2026 All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Foundation/Foundation.h>
#import <Lablib/LLBehaveMonitor.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLRewardCompute.h>

@class LLTaskPlugIn;

// We make kEye == 0 because we use the selected item to enable/disable the display of eye-related entries
typedef NS_ENUM(unsigned int, BehaveType) {kEye = 0, kLever, kLick, kKeyboard, kJoystick, kBehaveTypes};
typedef NS_ENUM(unsigned int, LLRewardType) {kMSReward, kULReward};

@interface LLBehaveMonitorController : NSWindowController <NSWindowDelegate>
{
}

@property long acquireMS;
@property AnimalConfig animalConfig;
@property (nonatomic) long diodeDelayMS;                   // delay from photodiode to onset of response target
@property BOOL disable;
@property BOOL doFreeRun;
@property (nonatomic) EOTType eotCode;
@property (retain) LLBinocCalibrator *eyeCalibrator;
@property (retain) LLEyeWindow *fixWindow;
@property float fixWindowWidthDeg;
@property long intertrialJitterPC;
@property long intertrialMS;
@property BehaveType monitoredBehavior;
@property EyeSelection eyeToUse;
@property BOOL playResettleSounds;
@property BOOL playSounds;
@property long postResponseMS;
@property long reactMS;
@property (retain, readonly) LLRewardCompute *rewardCompute;
@property BOOL rewardDone;
@property long settleMS;
@property long settingsCode;
@property (readonly) BehaveStates state;
@property long subjectNumber;
@property (retain, readonly) LLTaskPlugIn *task;
@property long tooFastMS;
@property BOOL waitIfBlocked;

- (IBAction)doRewardSettings:(id)sender;

- (LLReward)computeRewardForEOT:(EOTType)eotCode multiplier:(float)mult catchTrial:(BOOL)catchTrial;
- (float)doRewardForEOT:(EOTType)eotCode;
- (float)doRewardForEOT:(EOTType)eotCode catchTrial:(BOOL)catchTrial;
- (float)doRewardForEOT:(EOTType)eotCode multiplier:(float)mult;
- (float)doRewardForEOT:(EOTType)eotCode multiplier:(float)mult catchTrial:(BOOL)catchTrial;
- (void)doSettingsDialog:(id)sender;
- (BOOL)handleKeyDown:(unsigned short)keyCode;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
- (BOOL)inAnyWindow:(NSArray *)windowArray;
- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
- (BOOL)inWindow:(LLEyeWindow *)theWindow;
- (void)markPrestimStart;
- (void)markTargetOn;
- (void)processResponse;
- (long)reactTimeMS;
- (long)responseTrialTimeMS;
- (void)startTrial:(long)prestimMS;
- (double)targetOnDayTimeS;
- (double)trialStartDayTimeS;
- (void)update;

@end

