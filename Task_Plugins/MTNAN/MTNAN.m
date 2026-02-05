//
//  MTNAN.m
//  MTNAN
//
//  Copyright 2006-2022. All rights reserved.
//

#include <dlfcn.h>

#import "MTN.h"
#import "MTNAN.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "MTNSummaryController.h"
#import "MTNBehaviorController.h"
#import "MTNGaborTransformer.h"
#import "MTNUtilities.h"
#import "MTNStimuli.h"

#define keys @[kMTNBlockLimitKey, kMTNStimTableCountsKey, kMTNStimTablesKey, kMTNStimDurationMSKey,\
    kMTNInterstimMSKey, kMTNStimRepsPerLocationKey, kMTNMinPreStimMSKey, kMTNCatchTrialPCKey, \
    kMTNMaxPreStimMSKey, kMTNChangeArrayKey, kMTNMeanTargetMSKey, kMTNFixateMSKey, \
    kMTNRFAzimuthDegKey, kMTNRFElevationDegKey, kMTNGaborSepDegKey, kMTNGaborSigmaDegKey]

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

EventDefinition MTNEvents[] = {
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
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"stimChosen",      sizeof(long),       {"long"}},
    {"rewardMS",        sizeof(long),       {"long"}},
    {"questResults",    sizeof(QuestResults), {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
};

BOOL                resetFlag;
short               stimDone[kNumContrasts][kNumContrasts][kNumDirections][kNumDirections];
LLTaskPlugIn        *task = nil;

@interface MTNAN()

@property (strong) NSArray *observerKeyArray;

@end

@implementation MTNAN

@synthesize name = _name;
@synthesize prefix = _prefix;

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    self.stimuli = [[MTNStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"MTNControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTNAN: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[MTNBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    _diagnosticsController = [[MTNDiagnosticsController alloc] init];

//    spikeController = [[MTNSpikeController alloc] init];
//    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[MTNEyeXYController alloc] init];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[MTNSummaryController alloc] initWithPrefix:self.prefix];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MTNEvents count:(sizeof(MTNEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                                                            object:self.controlPanel];
    [MTNUtilities updateBlockStatus];
    [MTNUtilities postFileEvents];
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
    [self.controlPanel.window saveFrameUsingName:@"MTNControlPanel"];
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
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    float aziDeg = [defaults floatForKey:kMTNRFAzimuthDegKey];
    float eleDeg = [defaults floatForKey:kMTNRFElevationDegKey];
    [defaults setFloat:-aziDeg forKey:kMTNTaskAzimuthDegKey];
    [defaults setFloat:-eleDeg forKey:kMTNTaskElevationDegKey];
}

- (IBAction)doReset:(id)sender;
{
    [MTNUtilities requestReset];
}

- (IBAction)doRFGaborSettings:(id)sender;
{
    [self.stimuli.gabors[kRFGabor0] runSettingsDialog];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[MTNStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MTNAN: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [MTNUtilities postFileEvents];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [self.stimuli.gabors[kTaskGabor] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _name = @"MTNAN";
        _prefix = @"MTN";
        _trialCounter = 0;
        _pBS = &_blockStatus;
        [NSValueTransformer setValueTransformer:[[MTNGaborTransformer alloc] init] forName:@"MTNGaborTransformer"];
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
//    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
//            forName:@"FactorToOctaveStepTransformer"];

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
    _digitalOut = [[LLDigitalOut alloc] initWithName:_name prefix:_prefix
                                                    controller:task.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MTNAN" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // Initialize other task objects
    self.stateSystem = [[MTNStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"MTNControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MTNControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MTNAN", @"MTNAN")];

    // Initialize QUEST
    self.q = (Quest *)malloc(sizeof(Quest));
    NSAssert(self.q != nil, @"Staircase: failed to allocate memory for QUEST object");
    [MTNUtilities initializeQuest];         // everyone expects an open Quest, and we can't close unti we're open
    QuestOpen(self.q);                      // and we can't open until we're initialized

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
    if ([key isEqualTo:kMTNFixateMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kMTNStimDurationMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        [MTNUtilities requestReset];
    }
    else if ([key isEqualTo:kMTNInterstimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        [MTNUtilities requestReset];
    }
    else if ([key isEqualTo:kMTNMinPreStimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [MTNUtilities requestReset];
    }
    else if ([key isEqualTo:kMTNMaxPreStimMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
        [self updateCatchTrialPC];
        [MTNUtilities requestReset];
    }
    else if ([key isEqualTo:kMTNCatchTrialPCKey]) {
        [self updateCatchTrialPC];
    }
    else if ([key isEqualTo:kMTNMeanTargetMSKey]) {
        longValue = [defaults integerForKey:key];
        [self.dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
        [self updateCatchTrialPC];
    }
    else if ([key isEqualTo:kMTNChangeArrayKey] || [key isEqualTo:kMTNStimRepsPerLocationKey]) {
        [MTNUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&_blockStatus];
    }
    // If parameters affecting the sigma separation change, update the displayed values for sigma & SD separation
    else if ([key isEqualTo:kMTNRFAzimuthDegKey] || [key isEqualTo:kMTNRFElevationDegKey] ||
                                        [key isEqualTo:kMTNGaborSigmaDegKey]) {
        float sepDeg = [defaults floatForKey:kMTNGaborSepDegKey];
        [defaults setFloat:sepDeg + 0.0001 forKey:kMTNGaborSepDegKey];
//        [self.stimuli displayGaborSeparation];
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
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTNTaskStatusKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMTNTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [MTNUtilities postFileEvents];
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
    long minTargetMS = [defaults integerForKey:kMTNMinPreStimMSKey];
    long maxTargetMS = [defaults integerForKey:kMTNMaxPreStimMSKey];
    if ([defaults integerForKey:kMTNStimDistributionKey] == kUniform) {
        long catchTrialPC = [defaults integerForKey:kMTNCatchTrialPCKey];
        medianMS = maxTargetMS - (1 - catchTrialPC / 100.0) / 2.0 * (maxTargetMS - minTargetMS);
    }
    else {
        long meanTargetMS = [defaults integerForKey:kMTNMeanTargetMSKey];
        float lambdaMS = 1.0 / meanTargetMS;
        float catchTrialPC = exp(-lambdaMS * (maxTargetMS - minTargetMS)) * 100.0;
        [defaults setFloat:catchTrialPC forKey:kMTNCatchTrialPCKey];
        medianMS = MIN(log(2.0) / lambdaMS + minTargetMS, maxTargetMS);
    }
    [defaults setValue:[NSString stringWithFormat:@"(Median of target distribution is %ld ms)",
                        medianMS] forKey:kMTNRoundedTimeMSKey];
}

@end
