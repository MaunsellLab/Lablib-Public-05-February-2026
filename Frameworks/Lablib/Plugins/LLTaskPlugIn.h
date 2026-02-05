//
// LLTaskPlugIn.h
// Lablib
//
// Copyright 2018-2026 All rights reserved.

#import <Lablib/LLBehaveMonitorController.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLControlPanel.h>
#import <Lablib/LLDataDoc.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLMatlabEngine.h>
#import <Lablib/LLMonitorController.h>
#import <Lablib/LLObserverKeys.h>
#import <Lablib/LLNE500Pump.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLSynthDataDevice.h>
#import <Lablib/LLTaskStatus.h>

#define kDataCollectPeriodS 0.025
@class LLMatlabController;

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
@property BOOL fatalError;
@property (readonly) BOOL handlesEvents;
@property (retain) id host;
@property BOOL initialized;
@property (retain) NSDate *lastDataCollectionDate;
@property BOOL leverDown;
@property (strong) LLMatlabController *matlabController;
@property (strong) LLMatlabEngine *matlabEngine;
@property (nonatomic) TaskMode mode;
@property (strong) LLMonitorController *monitorController;
@property (readonly) NSString *name;
@property (retain) LLObserverKeys *observerKeys;
@property (copy) NSString *prefix;
@property (assign) LLNE500Pump *rewardPump;
@property (retain) LLSettingsController *settingsController;
@property (retain) IBOutlet NSMenuItem *settingsMenu;
@property (retain) LLStateSystem *stateSystem;
@property (retain) LLVisualStimController *stimController;
@property (retain) LLSynthDataDevice *synthDataDevice;
@property (assign) double trialStartTimeS;
@property (retain) LLTaskStatus *taskStatus;
@property  BOOL    usesGit;
@property  BOOL    writingDataFile;

- (void)activate;
- (IBAction)deactivate:(id)sender;
- (IBAction)doReset:(id)sender;
- (IBAction)doReward:(id)sender;
- (IBAction)doRFMap:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (BOOL)handleEvent:(NSEvent *)theEvent;
- (void)initializationDidFinish;
- (instancetype)initWithPrefix:(NSString *)taskPrefix;
- (void)playSoundNamed:(NSString *)soundName;
- (void)postSpikeData:(NSData *)data channel:(long)channel;
- (void)registerDefaults;
- (void)resetDefaults;
- (DisplayModeParam)requestedDisplayMode;
- (void)stopSoundFileNamed:(NSString *)soundFileName;
- (BOOL)validateMenuItem:(NSMenuItem *)menuItem;

@end
