//
//  MTCAN.m
//  MTCAN
//
//  Copyright 2006-2022. All rights reserved.
//

#include <dlfcn.h>

#import "MTC.h"
#import "MTCAN.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "MTCSummaryController.h"
#import "MTCBehaviorController.h"
#import "MTCUtilities.h"
#import "MTCStimuli.h"

#define keys @[kMTCBlockLimitKey, kMTCStimTableCountsKey, kMTCStimTablesKey, kMTCStimDurationMSKey,\
    kMTCInterstimMSKey, kMTCStimRepsPerLocationKey, kMTCMinPreStimMSKey, kMTCCatchTrialPCKey, \
    kMTCMaxPreStimMSKey, kMTCChangeArrayKey, kMTCMeanTargetMSKey, kMTCFixateMSKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "instructTrials", 1, offsetof(BlockStatus, instructTrials)},
    {"long",    "stimPerLocation", 1, offsetof(BlockStatus, stimPerLocation)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {"long",    "attendLoc", 1, offsetof(BlockStatus, attendLoc)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"short",   "stimDone", kNumLocations * kStimPerLocation, offsetof(BlockStatus, stimDone)},
    {"long",    "locationsDone", 1, offsetof(BlockStatus, locationsDone)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"short",   "listTypes", kNumLocations, offsetof(StimDesc, listTypes)},
    {"short",   "stimTypes", kNumLocations, offsetof(StimDesc, stimTypes)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"float",   "azimuthDeg", kNumLocations, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", kNumLocations, offsetof(StimDesc, elevationDeg)},
    {"float",   "directionsDeg", kNumLocations, offsetof(StimDesc, directionsDeg)},
    {"float",   "contrasts", kNumLocations, offsetof(StimDesc, contrasts)},
    {nil}};

EventDataDef questResultsDef[] = {
    {"boolean",    "valid", 1, offsetof(QuestResults, valid)},
    {"long",       "location", 1, offsetof(QuestResults, location)},
    {"long",       "trials", 1, offsetof(QuestResults, trials)},
    {"float",      "threshold", 1, offsetof(QuestResults, threshold)},
    {"float",      "confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean", "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"boolean", "catchTrial", 1, offsetof(TrialDesc, catchTrial)},
    {"long",    "attendLoc", 1, offsetof(TrialDesc, attendLoc)},
    {"long",    "targetLoc", 1, offsetof(TrialDesc, targetLoc)},
    {"long",    "targetIndex", 1, offsetof(TrialDesc, targetIndex)},
    {"long",    "targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
    {"long",    "numStim", 1, offsetof(TrialDesc, numStim)},
    {"float",   "directionChangeDeg", 1, offsetof(TrialDesc, directionChangeDeg)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "blocks", 1, offsetof(BehaviorSetting, blocks)},
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"long",    "rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
//    {"long",    "stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
    {"long",    "interStimMS", 1, offsetof(StimSetting, interStimMS)},
    {"long",    "interStimJitterMS", 1, offsetof(StimSetting, interStimJitterMS)},
    {"long",    "stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
    {"float",   "stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
    {"long",    "stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
    {"long",    "minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
    {"long",    "meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
    {"long",    "maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
    {"float",   "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",   "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",   "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",   "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"long",    "changeRemains", 1, offsetof(StimSetting, changeRemains)},
    {nil}};

EventDefinition MTCEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"taskGabor",       sizeof(Gabor),          {"struct", "taskGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"stimSetting",     sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"eccentricityDeg", sizeof(float),          {"float"}},
    {"polarAngleDeg",   sizeof(float),          {"float"}},

    {"taskMode",        sizeof(long),       {"long"}},
    {"reset",           sizeof(long),       {"long"}},

    // timing parameters
    {"stimDurationMS",   sizeof(long),          {"long"}},
    {"interstimMS",      sizeof(long),          {"long"}},
    {"stimLeadMS",       sizeof(long),          {"long"}},
    {"fixateMS",         sizeof(long),          {"long"}},
    {"tooFastTimeMS",    sizeof(long),          {"long"}},
    {"blockStatus",      sizeof(BlockStatus),   {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"meanTargetTimeMS", sizeof(long),          {"long"}},
    {"minTargetTimeMS",  sizeof(long),          {"long"}},
    {"maxTargetTimeMS",  sizeof(long),          {"long"}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",  sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData), eyeWindowStructDef}},

    // marking the course of each trial
    {"stimDesc",        sizeof(StimDesc),   {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"stimulusOnFrame", sizeof(long),       {"long"}},
    {"stimulusOffFrame",sizeof(long),       {"long"}},
    {"targetOn",        0,                  {"no data"}},
    {"saccade",         0,                  {"no data"}},
    {"shortSaccade",    0,                  {"no data"}},
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"stimChosen",      sizeof(long),       {"long"}},
    {"questResults",    sizeof(QuestResults), {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
};

BOOL                resetFlag;
LLTaskPlugIn        *task = nil;

@interface MTCAN()

@property (strong) NSArray *observerKeyArray;

@end

@implementation MTCAN

@synthesize name = _name;
@synthesize prefix = _prefix;

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    self.stimuli = [[MTCStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"MTCControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTCAN: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[MTCBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    _diagnosticsController = [[MTCDiagnosticsController alloc] init];

//    spikeController = [[MTCSpikeController alloc] init];
//    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[MTCEyeXYController alloc] init];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[MTCSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MTCEvents count:(sizeof(MTCEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                                                            object:self.controlPanel];
    [MTCUtilities updateBlockStatus];
    [MTCUtilities postFileEvents];
    longValue = 0;
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
    [self postSpikeData:[self.dataController dataOfType:@"spike0"] channel:0];
    [self postSpikeData:[self.dataController dataOfType:@"spike1"] channel:1];
}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [self.diagnosticsController close];
    _diagnosticsController = nil;
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"MTCControlPanel"];
    [self.controlPanel.window close];
    [self.stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.observerKeys = nil;
    self.controlPanel = nil;
    QuestClose(self.q);
    free(self.q);
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli.fixSpot runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    [MTCUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[MTCStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTCAN: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [MTCUtilities postFileEvents];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [self.stimuli.taskGabors[0] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _name = @"MTCAN";
        _prefix = @"MTC";
        _pBS = &_blockStatus;
        _trialCounter = 0;
        NSMutableArray *rWindows = [[NSMutableArray alloc] init];
        for (LocType index = 0; index < kNumLocations; index++) {
            [rWindows addObject:[[LLEyeWindow alloc] init]];
        }
        _respWindows = [NSArray arrayWithArray:rWindows];
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    task = self;

    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [task.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [task.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:_name prefix:_prefix
                                                    controller:task.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MTCAN" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // Initialize other task objects
    self.stateSystem = [[MTCStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"MTCControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MTCControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MTCAN", @"MTCAN")];
    [MTCUtilities initializeQuest];                     // initialize QUEST

    // initilize arg for randUnitInterval
    srand((unsigned int)time(nil));
}

- (TaskMode)mode;
{
    return self.taskStatus.mode;
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([key isEqualTo:kMTCFixateMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kMTCStimDurationMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        [MTCUtilities requestReset];
    }
    else if ([key isEqualTo:kMTCInterstimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        [MTCUtilities requestReset];
    }
    else if ([key isEqualTo:kMTCMinPreStimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [MTCUtilities requestReset];
    }
    else if ([key isEqualTo:kMTCMaxPreStimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [self updateCatchTrialPC];
        [MTCUtilities requestReset];
    }
    else if ([key isEqualTo:kMTCCatchTrialPCKey]) {
        [self updateCatchTrialPC];
    }
    else if ([key isEqualTo:kMTCMeanTargetMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
    }
    else if ([key isEqualTo:kMTCChangeArrayKey] || [key isEqualTo:kMTCStimRepsPerLocationKey]) {
        [MTCUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&_blockStatus];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1024;
    displayMode.heightPix = 768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 85;
    return displayMode;
}

- (void)setMode:(TaskMode)newMode;
{
    self.taskStatus.mode = newMode;
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTCTaskStatusKey];
    self.controlPanel.taskMode = self.taskStatus.mode;
    [self.dataDoc putEvent:@"taskMode" withData:&newMode];
    switch (self.taskStatus.mode) {
        case kTaskRunning:
            runStopMenuItem.title = NSLocalizedString(@"Stop", @"Stop");
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskStopping:
            runStopMenuItem.title = NSLocalizedString(@"Stop Now", @"Stop Now");
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskIdle:
            runStopMenuItem.title = NSLocalizedString(@"Run", @"Run");
            runStopMenuItem.keyEquivalent = @"r";
            break;
        default:
            break;
    }
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTCTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [MTCUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

// Update the catch trial percent if the min, max or mean of exponentially distributed target times have changed
- (void)updateCatchTrialPC;
{
    long medianMS;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long minTargetMS = [defaults integerForKey:kMTCMinPreStimMSKey];
    long maxTargetMS = [defaults integerForKey:kMTCMaxPreStimMSKey];
    if ([defaults integerForKey:kMTCStimDistributionKey] == kUniform) {
        long catchTrialPC = [defaults integerForKey:kMTCCatchTrialPCKey];
        medianMS = maxTargetMS - (1 - catchTrialPC / 100.0) / 2.0 * (maxTargetMS - minTargetMS);
    }
    else {
        long meanTargetMS = [defaults integerForKey:kMTCMeanTargetMSKey];
        float lambdaMS = 1.0 / meanTargetMS;
        float catchTrialPC = exp(-lambdaMS * (maxTargetMS - minTargetMS)) * 100.0;
        [defaults setFloat:catchTrialPC forKey:kMTCCatchTrialPCKey];
        medianMS = MIN(log(2.0) / lambdaMS + minTargetMS, maxTargetMS);
    }
    [defaults setValue:[NSString stringWithFormat:@"(Median of target distribution is %ld ms)",
                        medianMS] forKey:kMTCRoundedTimeMSKey];
}

@end
