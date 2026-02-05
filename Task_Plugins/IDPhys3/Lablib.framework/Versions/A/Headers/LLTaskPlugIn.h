//
//  LLTaskPlugIn.h
//  Lablib
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2018-2023 All rights reserved.

#import <Lablib/LLBehaveMonitorController.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLControlPanel.h>
#import <Lablib/LLDataDoc.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLMonitorController.h>
#import <Lablib/LLObserverKeys.h>
#import <Lablib/LLNE500Pump.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLSynthDataDevice.h>
#import <Lablib/LLTaskStatus.h>

#define kDataCollectPeriodS 0.010
@class LLMatlabController;
@class LLMatlabEngine;

@interface LLTaskPlugIn : NSObject {

    DisplayModeParam        displayMode;
    IBOutlet NSMenuItem     *runStopMenuItem;
}

@property BOOL active;
@property (retain) IBOutlet NSMenuItem *actionsMenu;
@property (retain) LLBehaveMonitorController *behaveMonitor;
@property (readonly) NSBundle *bundle;
@property (retain) NSTimer *collectorTimer;
@property (retain) LLControlPanel *controlPanel;
@property  NSPoint currentEyeDeg;
@property  NSPoint *currentEyesDeg;
@property (strong) LLDataDeviceController *dataController;
@property (retain) LLDataDoc *dataDoc;
@property (retain) NSUserDefaults *defaults;
@property (strong) LLBinocCalibrator *eyeCalibrator;
//@property (strong) LLEyeCalibrator *eyeLeftCalibrator;
//@property (strong) LLEyeCalibrator *eyeRightCalibrator;
@property BOOL fatalError;
@property (readonly) BOOL handlesEvents;
@property (retain) id host;
@property  BOOL initialized;
@property (retain) NSDate *lastDataCollectionDate;
@property  BOOL leverDown;
@property (strong) LLMatlabController *matlabController;
@property (strong) LLMatlabEngine *matlabEngine;
@property  TaskMode mode;
@property (strong) LLMonitorController *monitorController;
@property (readonly) NSString *name;
@property (retain) LLObserverKeys *observerKeys;
@property (readonly) NSString *prefix;
@property (assign) LLNE500Pump *rewardPump;
@property (retain) LLSettingsController *settingsController;
@property (retain) IBOutlet NSMenuItem *settingsMenu;
@property (retain) LLStateSystem *stateSystem;
@property (retain) LLVisualStimController *stimController;
@property (retain) LLSynthDataDevice *synthDataDevice;
@property (assign) double trialStartTimeS;
@property (retain) LLTaskStatus *taskStatus;

@property  BOOL usesGit;
@property  BOOL writingDataFile;

- (void)activate;
- (IBAction)deactivate:(id)sender;
- (void)doControls:(NSNotification *)notification;
- (IBAction)doReset:(id)sender;
- (IBAction)doReward:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (BOOL)handleEvent:(NSEvent *)theEvent;
- (void)initializationDidFinish;
- (void)playSoundNamed:(NSString *)soundName;
- (void)postSpikeData:(NSData *)data channel:(long)channel;
- (void)registerDefaults;
- (DisplayModeParam)requestedDisplayMode;
- (void)stopSoundFileNamed:(NSString *)soundFileName;
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem;

@end
