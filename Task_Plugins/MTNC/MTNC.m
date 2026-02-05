//
// MTNC.m
// MTNC
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "MTO.h"
#import "MTNC.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "MTOSummaryController.h"
#import "MTOBehaviorController.h"
#import "MTOGaborTransformer.h"
#import "MTOUtilities.h"
#import "MTOStimuli.h"

#define keys @[kMTOBlockLimitKey, kMTOStimTableCountsKey, kMTOStimTablesKey, kMTOStimDurationMSKey,\
    kMTOInterstimMSKey, kMTOStimRepsPerLocationKey, kMTOPreStimMinMSKey, kMTOCatchTrialPCKey, \
    kMTOStimDistributionKey, kMTOPreStimMaxMSKey, kMTOChangeArrayKey, kMTOTargetTauMSKey, kMTOFixateMSKey, \
    kMTORFAzimuthDegKey, kMTORFElevationDegKey, kMTOGaborSepDegKey, kMTOGaborSigmaDegKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "instructTrials", 1, offsetof(BlockStatus, instructTrials)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"long",    "stimPerBlock", 1, offsetof(BlockStatus, stimPerBlock)},
    {"long",    "stimRemainingInBlock", 1, offsetof(BlockStatus, stimRemainingInBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"short",   "listType", 1, offsetof(StimDesc, listType)},
    {"short",   "stimType", 1, offsetof(StimDesc, stimType)},
    {"short",   "stimLoc", 1, offsetof(StimDesc, stimLoc)},
    {"short",   "stimIndex", 1, offsetof(StimDesc, stimIndex)},
    {"short",   "contIndex", 1, offsetof(StimDesc, contIndex)},
    {"short",   "dirIndex", 1, offsetof(StimDesc, dirIndex)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"float",   "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",   "directionDeg", 1, offsetof(StimDesc, directionDeg)},
    {"float",   "contrast", 1, offsetof(StimDesc, contrast)},
    {nil}};

EventDataDef questResultsDef[] = {
    {"boolean",    "valid", 1, offsetof(QuestResults, valid)},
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
    {"long",    "numTaskStim", 1, offsetof(TrialDesc, numTaskStim)},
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
    {"float",    "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",    "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
    {"long",    "interStimMS", 1, offsetof(StimSetting, interStimMS)},
    {"long",    "interStimJitterMS", 1, offsetof(StimSetting, interStimJitterMS)},
    {"long",    "stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
    {"float",   "stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
    {"long",    "stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
    {"long",    "minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
    {"long",    "targetTauMS", 1, offsetof(StimSetting, targetTauMS)},
    {"long",    "maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
    {"float",   "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",   "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",   "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",   "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"long",    "changeRemains", 1, offsetof(StimSetting, changeRemains)},
    {nil}};

EventDefinition MTOEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"taskGabor",       sizeof(Gabor),          {"struct", "taskGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"rfGabor",         sizeof(Gabor),          {"struct", "rfGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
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
    {"targetTauTimeMS", sizeof(long),          {"long"}},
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
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"stimChosen",      sizeof(long),       {"long"}},
    {"rewardMS",        sizeof(long),       {"long"}},
    {"questResults",    sizeof(QuestResults), {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
};

BOOL                resetFlag;
LLTaskPlugIn        *task = nil;

@interface MTNC()

@property (strong) NSArray *observerKeyArray;

@end

@implementation MTNC

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    _stimuli = [[MTOStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"MTOControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTNC: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[MTOBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    _diagnosticsController = [[MTODiagnosticsController alloc] init];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];
    NSMutableArray *rWindows = [[NSMutableArray alloc] init];
    for (LocType index = 0; index < kNumLocations; index++) {
        LLEyeWindow *newWindow = [[LLEyeWindow alloc] initWithCalibrator:self.eyeCalibrator];
        newWindow.index = index;
        [eyeXYController addEyeWindow:newWindow];
        [rWindows addObject:newWindow];
    }
    _respWindows = [NSArray arrayWithArray:rWindows];

    summaryController = [[MTOSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MTOEvents count:(sizeof(MTOEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [MTOUtilities updateBlockStatus];
    [MTOUtilities postFileEvents];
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
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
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
    [self.controlPanel.window saveFrameUsingName:@"MTOControlPanel"];
    [self.controlPanel.window close];
    [_stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
    _stimuli = nil;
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
    [_stimuli.fixSpot runSettingsDialog];
}

- (IBAction)doOpposite:(id)sender;
{
    float aziDeg = [task.defaults floatForKey:kMTORFAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTORFElevationDegKey];
    [task.defaults setFloat:-aziDeg forKey:kMTOTaskAzimuthDegKey];
    [task.defaults setFloat:-eleDeg forKey:kMTOTaskElevationDegKey];
}

- (IBAction)doReset:(id)sender;
{
    [MTOUtilities requestReset];
}

- (IBAction)doRFGaborSettings:(id)sender;
{
    [_stimuli.gabors[kRFGabor0] runSettingsDialog];
}

- (IBAction)doSettings:(id)sender;
{
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[MTOStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTNC: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [MTOUtilities postFileEvents];
}

- (IBAction)doShowOffsets:(id)sender;
{
    [_stimuli showOffsets];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [_stimuli.gabors[kTaskGabor] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"MTO"])) {
        _trialCounter = 0;
        _pBS = &_blockStatus;
        [NSValueTransformer setValueTransformer:[[MTOGaborTransformer alloc] init] forName:@"MTOGaborTransformer"];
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
    // Set up the task status object.  We need to do this before loading the nib,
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
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:task.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MTNC" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // Initialize other task objects
    self.stateSystem = [[MTOStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"MTOControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MTOControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MTNC", @"MTNC")];

    // Initialize QUEST
    self.q = (Quest *)malloc(sizeof(Quest));
    NSAssert(self.q != nil, @"Staircase: failed to allocate memory for QUEST object");
    [MTOUtilities initializeQuest];         // everyone expects an open Quest, and we can't close unti we're open
    QuestOpen(self.q);                      // and we can't open until we're initialized

    // initilize arg for randUnitInterval
    srand((unsigned int)time(nil));
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kMTOFixateMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kMTOStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        [MTOUtilities requestReset];
    }
    else if ([key isEqualTo:kMTOInterstimMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        [MTOUtilities requestReset];
    }
    else if ([key isEqualTo:kMTOStimDistributionKey]) {
        [self reportTargetMean];
    }
    else if ([key isEqualTo:kMTOPreStimMinMSKey]) {
        long minTargetMS = [task.defaults integerForKey:kMTOPreStimMinMSKey];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&minTargetMS];
        [self reportTargetMean];
        [MTOUtilities requestReset];
    }
    else if ([key isEqualTo:kMTOPreStimMaxMSKey]) {
        long maxTargetMS = [task.defaults integerForKey:kMTOPreStimMaxMSKey];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&maxTargetMS];
        [self reportTargetMean];
        [MTOUtilities requestReset];
    }
    else if ([key isEqualTo:kMTOTargetTauMSKey]) {
        long tauMS = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"targetTauTimeMS" withData:&tauMS];
        [self reportTargetMean];
    }
    else if ([key isEqualTo:kMTOCatchTrialPCKey]) {
        [self reportTargetMean];
    }
    else if ([key isEqualTo:kMTOChangeArrayKey] || [key isEqualTo:kMTOStimRepsPerLocationKey]) {
        [MTOUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&_blockStatus];
    }
    // If parameters affecting the sigma separation change, update the displayed values for sigma & SD separation
    else if ([key isEqualTo:kMTORFAzimuthDegKey] || [key isEqualTo:kMTORFElevationDegKey] ||
                                        [key isEqualTo:kMTOGaborSigmaDegKey]) {
        float sepDeg = [task.defaults floatForKey:kMTOGaborSepDegKey];
        [task.defaults setFloat:sepDeg + 0.0001 forKey:kMTOGaborSepDegKey];
    }
}

// Update the catch trial percent if the min, max or mean of exponentially distributed target times have changed
- (void)reportTargetMean;
{
    long minTargetMS = [task.defaults integerForKey:kMTOPreStimMinMSKey];
    long maxTargetMS = [task.defaults integerForKey:kMTOPreStimMaxMSKey];
    float catchFraction = [task.defaults floatForKey:kMTOCatchTrialPCKey] / 100.0;
    float meanMS;
    if ([task.defaults integerForKey:kMTOStimDistributionKey] == kUniform) {
        meanMS = maxTargetMS * catchFraction + (minTargetMS + maxTargetMS) / 2.0 * (1 - catchFraction);
    }
    else {
        float tauMS = [task.defaults floatForKey:kMTOTargetTauMSKey];
        float expMeanMS = -tauMS * logf(0.5 * (exp(-(maxTargetMS - minTargetMS) / tauMS) + 1)) + minTargetMS;
        meanMS = maxTargetMS * catchFraction + expMeanMS * (1 - catchFraction);
    }
    [task.defaults setValue:[NSString stringWithFormat:@"Mean target on %.0f ms (with catch trials)",
                        meanMS] forKey:kMTORoundedTimeMSKey];
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1024;
    displayMode.heightPix = 768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 85;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTOTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [MTOUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}
@end
