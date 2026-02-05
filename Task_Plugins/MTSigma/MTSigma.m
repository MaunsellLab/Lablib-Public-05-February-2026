//
// MTSigma.m
// MTSigma
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "MTS.h"
#import "MTSigma.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "MTSSpikeController.h"
#import "MTSSummaryController.h"
#import "MTSBehaviorController.h"
#import "MTSUtilities.h"
#import "MTSStimuli.h"

#define keys @[kMTSRFStimDurMSKey, kMTSInterstimMSKey, kMTSPreStimMinMSKey, kMTSCatchTrialPCKey, \
    kMTSPreStimMaxMSKey, kMTSMeanTargetMSKey, kMTSFixateMSKey, kMTSNumContrastsKey, \
    kMTSRFCentAziDegKey, kMTSRFCentEleDegKey, kMTSGaborSigmaDegKey, \
    kMTSSigmaPerDegKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "instructTrials", 1, offsetof(BlockStatus, instructTrials)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"long",    "numContrasts", 1, offsetof(BlockStatus, numContrasts)},
    {"float",   "contrasts", kMaxContrasts, offsetof(BlockStatus, contrasts)},
    {"float",   "azimuthDeg", kNumRFLoc, offsetof(BlockStatus, azimuthDeg)},
    {"float",   "elevationDeg", kNumRFLoc, offsetof(BlockStatus, elevationDeg)},
    {"float",   "dirDeg", kNumRFDir, offsetof(BlockStatus, dirDeg)},
    {"long",    "stimPerBlock", 1, offsetof(BlockStatus, stimPerBlock)},
    {"long",    "stimRemainingInBlock", 1, offsetof(BlockStatus, stimRemainingInBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"long",    "locType", 1, offsetof(StimDesc, locType)},
    {"long",    "dirType", 1, offsetof(StimDesc, dirType)},
    {"short",   "stimType", 1, offsetof(StimDesc, stimType)},
    {"short",   "contrastIndex", 1, offsetof(StimDesc, contrastIndex)},
    {"short",   "stimIndex", 1, offsetof(StimDesc, stimIndex)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"long",    "frameRendered", 1, offsetof(StimDesc, frameRendered)},
    {"float",   "frameRateHz", 1, offsetof(StimDesc, frameRateHz)},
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
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef mapSettingDef[] = {
    {"long",    "stimDurMS", 1, offsetof(MapSetting, stimDurMS)},
    {"long",    "interstimDurMS", 1, offsetof(MapSetting, interstimDurMS)},
    {"long",    "numSteps", 1, offsetof(MapSetting, numSteps)},
    {"float",   "azimuthDeg", kNumRFLoc, offsetof(MapSetting, azimuthDeg)},
    {"float",   "elevationDeg", kNumRFLoc, offsetof(MapSetting, elevationDeg)},
    {"float",   "directionDeg", kNumRFDir, offsetof(MapSetting, directionDeg)},
    {"float",   "gaborSigmaPerEcc", 1, offsetof(MapSetting, gaborSigmaPerEcc)},
    {"float",   "gaborCyclesPerSigma", 1, offsetof(MapSetting, gaborCyclesPerSigma)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurMS", 1, offsetof(StimSetting, stimDurMS)},
    {"long",    "interstimDurMS", 1, offsetof(StimSetting, interstimDurMS)},
    {"long",    "interstimJitterMS", 1, offsetof(StimSetting, interStimJitterMS)},
    {"long",    "stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
    {"long",    "minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
    {"long",    "meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
    {"long",    "maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
    {"float",   "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",   "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"long",    "changeRemains", 1, offsetof(StimSetting, changeRemains)},
    {nil}};

EventDefinition MTSEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"taskGabor",       sizeof(Gabor),          {"struct", "taskGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"rfGabor",         sizeof(Gabor),          {"struct", "rfGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"mapSetting",     sizeof(MapSetting),      {"struct", "mapSetting", 1, 0, sizeof(MapSetting), mapSettingDef}},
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
    {"settingsCode",    sizeof(long),           {"long"}},
    {"responseWindow",  sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData), eyeWindowStructDef}},

    // marking the course of each trial
    {"stimDesc",        sizeof(StimDesc),   {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"stimulusOnFrame", sizeof(long),       {"long"}},
    {"stimulusOffFrame",sizeof(long),       {"long"}},
    {"targetOn",        0,                  {"no data"}},
    {"saccade",         0,                  {"no data"}},
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"rewardMS",        sizeof(long),       {"long"}},
    {"questResults",    sizeof(QuestResults), {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
};

LLTaskPlugIn        *task = nil;

@interface MTSigma()

@end

@implementation MTSigma
{
    NSWindowController      *behaviorController;
    BlockStatus             blockStatus;
    NSPoint                 currentEyesUnits[kEyes];
    LLEyeXYController       *eyeXYController;                // Eye position display
    NSArray                 *observerKeyArray;
    NSWindowController      *spikeController;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
}

//
// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    self.stimuli = [[MTSStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"MTSControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTSigma: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[MTSBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    spikeController = [[MTSSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];
    _respWindow = [[LLEyeWindow alloc] initWithCalibrator:self.eyeCalibrator];
    _respWindow.color = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
    _respWindow.index = 0;
    [eyeXYController addEyeWindow:_respWindow];
    summaryController = [[MTSSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MTSEvents count:(sizeof(MTSEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:observerKeyArray];
    [MTSUtilities updateBlockStatus];
    [MTSUtilities postFileEvents];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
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
    [self.observerKeys removeObserver:self forKeyArray:observerKeyArray];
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
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"MTSControlPanel"];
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

- (IBAction)doOpposite:(id)sender;
{
    float aziDeg = [task.defaults floatForKey:kMTSRFCentAziDegKey];
    float eleDeg = [task.defaults floatForKey:kMTSRFCentEleDegKey];
    [task.defaults setFloat:-aziDeg forKey:kMTSTaskAzimuthDegKey];
    [task.defaults setFloat:-eleDeg forKey:kMTSTaskElevationDegKey];
}

- (IBAction)doReset:(id)sender;
{
    [MTSUtilities requestReset];
}

- (IBAction)doRFGaborSettings:(id)sender;
{
    [_stimuli.RFGabor runSettingsDialog];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:observerKeyArray alreadyLocked:YES];
    self.stimuli = [[MTSStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTSigma: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [MTSUtilities postFileEvents];
}

- (IBAction)doShowOffsets:(id)sender;
{
    [_stimuli showOffsets];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [_stimuli.taskGabor runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"MTS"])) {
        _trialCounter = 0;
        _pBS = &blockStatus;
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
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    observerKeyArray = keys;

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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MTSigma" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // Initialize other task objects
    self.stateSystem = [[MTSStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"MTSControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MTSControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MTSigma", @"MTSigma")];

    // Initialize QUEST
    self.q = (Quest *)malloc(sizeof(Quest));
    NSAssert(self.q != nil, @"Staircase: failed to allocate memory for QUEST object");
    [MTSUtilities initializeQuest];         // everyone expects an open Quest, and we can't close unti we're open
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
    if ([key isEqualTo:kMTSFixateMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kMTSRFStimDurMSKey] || [key isEqualTo:kMTSInterstimMSKey]) {
        [MTSUtilities requestReset];
    }
    else if ([key isEqualTo:kMTSPreStimMinMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [MTSUtilities requestReset];
    }
    else if ([key isEqualTo:kMTSPreStimMaxMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [self updateCatchTrialPC];
        [MTSUtilities requestReset];
    }
    else if ([key isEqualTo:kMTSCatchTrialPCKey]) {
        [self updateCatchTrialPC];
    }
    else if ([key isEqualTo:kMTSMeanTargetMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
    }
    // For parameters affecting RF Gabor settings, reset update the displayed values
    else if ([key isEqualTo:kMTSRFCentAziDegKey] || [key isEqualTo:kMTSRFCentEleDegKey] ||
             [key isEqualTo:kMTSGaborSigmaDegKey] || [key isEqualTo:kMTSSigmaPerDegKey] ||
             [key isEqualTo:kMTSNumContrastsKey]) {
        [MTSUtilities updateBlockStatus];
        [MTSUtilities requestReset];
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

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTSTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [MTSUtilities postFileEvents];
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
    long minTargetMS = [task.defaults integerForKey:kMTSPreStimMinMSKey];
    long maxTargetMS = [task.defaults integerForKey:kMTSPreStimMaxMSKey];
    if ([task.defaults integerForKey:kMTSStimDistributionKey] == kUniform) {
        long catchTrialPC = [task.defaults integerForKey:kMTSCatchTrialPCKey];
        medianMS = maxTargetMS - (1 - catchTrialPC / 100.0) / 2.0 * (maxTargetMS - minTargetMS);
    }
    else {
        long meanTargetMS = [task.defaults integerForKey:kMTSMeanTargetMSKey];
        float lambdaMS = 1.0 / meanTargetMS;
        float catchTrialPC = exp(-lambdaMS * (maxTargetMS - minTargetMS)) * 100.0;
        [task.defaults setFloat:catchTrialPC forKey:kMTSCatchTrialPCKey];
        medianMS = MIN(log(2.0) / lambdaMS + minTargetMS, maxTargetMS);
    }
    [task.defaults setValue:[NSString stringWithFormat:@"(Median of target distribution is %ld ms)",
                        medianMS] forKey:kMTSRoundedTimeMSKey];
}

@end
