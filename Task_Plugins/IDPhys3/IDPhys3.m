//
// IDPhys3.m
// IDPhys3
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "IDM.h"
#import "IDPhys3.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLRDKUniform.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "IDMBehaviorController.h"
#import "IDMLocBias.h"
#import "IDMSpikeController.h"
#import "IDMStimuli.h"
#import "IDMSummaryController.h"
#import "IDMUtilities.h"

#define keys @[kIDMFixateMSKey, kIDMPreStepMSKey, kIDMStepMSKey, kIDMDecBaseCohPCKey, kIDMIncBaseCohPCKey, \
    kIDMCohDecStepArrayKey, kIDMCohIncStepArrayKey, kIDMFixateMSKey, \
    kIDMDotsAziDegKey, kIDMDotsEleDegKey, kIDMTargetDelayMSKey, \
    kIDMNumCohIncStepsKey, kIDMNumCohDecStepsKey, kIDMResetCohStepsKey, kIDMTestStimKey];

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef dotsStructDef[] = kLLRDKEventDesc;

EventDataDef behaviorSettingDef[] = {
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"long",    "rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef blockStatusDef[] = {
    {"long",    "baseValue", 1, offsetof(BlockStatus, baseValue)},
    {"long",    "baseValues", kNumChangeTypes, offsetof(BlockStatus, baseValues)},
    {"long",    "numInstructTrials", 1, offsetof(BlockStatus, numInstructTrials)},
    {"long",    "numSteps", kNumChangeTypes, offsetof(BlockStatus, numSteps)},
    {"long",    "stepValue", kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, stepValue)},
    {"long",    "numRepsEachBlock", kNumDirTypes * kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, numRepsEachBlock)},
    {"long",    "repsRemainingInBlock",  kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, repsRemainingInBlock)},
    {"long",    "repsPerBlock", kNumDirTypes * kNumChangeTypes, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "repsDoneThisBlock", kNumDirTypes * kNumChangeTypes, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "driftDirType", 1, offsetof(BlockStatus, driftDirType)},
    {"long",    "changeType", 1, offsetof(BlockStatus, changeType)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"long",    "changesDone", 1, offsetof(BlockStatus, changesDone)},
    {"long",    "driftDirsDone", 1, offsetof(BlockStatus, driftDirsDone)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean", "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"long",    "changeSide", 1, offsetof(TrialDesc, changeSide)},
    {"long",    "preStepMS", 1, offsetof(TrialDesc, preStepMS)},
    {"long",    "stepMS", 1, offsetof(TrialDesc, stepMS)},
    {"long",    "targetDelayMS", 1, offsetof(TrialDesc, targetDelayMS)},
    {"long",    "driftDirIndex", 1, offsetof(TrialDesc, driftDirIndex)},
    {"long",    "changeIndex", 1, offsetof(TrialDesc, changeIndex)},
    {"long",    "stepIndex", 1, offsetof(TrialDesc, stepIndex)},
    {"long",    "baseValue", 1, offsetof(TrialDesc, baseValue)},
    {"long",    "stepValue", 1, offsetof(TrialDesc, stepValue)},
    {"boolean", "frozenDots", 1, offsetof(TrialDesc, frozenDots)},
    {"float",   "driftDirDeg", 1, offsetof(TrialDesc, driftDirDeg)},
    {nil}};

EventDefinition IDMEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"randomDots",      sizeof(RDKData),       {"struct", "randomDots", 1, 0, sizeof(RDKData), dotsStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting),
        behaviorSettingDef}},
    {"taskMode",        sizeof(long),          {"long"}},
    {"reset",           sizeof(long),          {"long"}},
    {"fixateMS",        sizeof(long),          {"long"}},
    {"preStepMS",       sizeof(long),          {"long"}},
    {"stepMS",          sizeof(long),          {"long"}},
    {"targetDelayMS",   sizeof(long),          {"long"}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",  sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData),
        eyeWindowStructDef}},
    {"blockStatus",      sizeof(BlockStatus),   {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"RFBias",          sizeof(float),          {"float"}},

    // marking the course of each trial
    {"stimulusOnFrame", sizeof(long),       {"long"}},
    {"stimulusOffFrame",sizeof(long),       {"long"}},
    {"dotsOn",          sizeof(long),       {"long"}},
    {"dotCohStepFrame", sizeof(long),       {"long"}},
    {"targetsOn",       sizeof(long),       {"long"}},
    {"saccade",         0,                  {"no data"}},
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"targetChosen",    sizeof(long),       {"long"}},
};

IDPhys3 *IDMTask = nil;

@interface IDPhys3()

@end

@implementation IDPhys3
{
    NSWindowController          *behaviorController;
    BlockStatus                 blockStatus;
    LLEyeXYController           *eyeXYController;
    NSWindowController          *spikeController;
    IDMSummaryController        *summaryController;
    NSArray                     *topLevelObjects;
}

// Start the method that will collect data from the event buffer
- (void)activate;
{ 
    long longValue;

    [super activate];
    self.stimuli = [[IDMStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"IDMControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDPhys3: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[IDMBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];
    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    NSMutableArray *theArray = [[NSMutableArray alloc] init];
    for (DotsSide d = kRFDots; d < kNumSides; d++) {
        LLEyeWindow *theWindow = [[LLEyeWindow alloc] initWithCalibrator:self.eyeCalibrator];
        theWindow.index = d;
        [eyeXYController addEyeWindow:theWindow];
        [theArray addObject:theWindow];
    }
    [self.dataDoc addObserver:eyeXYController];
    _respWindows = [NSArray arrayWithArray:theArray];
    spikeController = [[IDMSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];
    summaryController = [[IDMSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:IDMEvents count:(sizeof(IDMEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [IDMUtilities updateBlockStatus];
    [IDMUtilities postFileEvents];
    longValue = 0;
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
    [self postSpikeData:[self.dataController dataOfType:@"spike0"] channel:0];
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
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [spikeController close];
    spikeController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"IDMControlPanel"];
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
}

- (IBAction)doDecFixSettings:(id)sender;
{
    [self.stimuli doFixSpotSettings:kDecChange];
}

- (IBAction)doDotsNoise:(id)sender;
{
    [self.stimuli newFrozenDots];
}

- (IBAction)doDotsSettings:(id)sender;
{
    [self.stimuli.dots[kRFDots] runSettingsDialog];
}

- (IBAction)doIncFixSettings:(id)sender;
{
    [self.stimuli doFixSpotSettings:kIncChange];
}

- (IBAction)doReset:(id)sender;
{
    [IDMUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[IDMStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDPhys3: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [IDMUtilities postFileEvents];
}

- (IBAction)doTargetSettings:(id)sender;
{
    [self.stimuli.targetSpots[kRFDots] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"IDM"])) {
        _pBS = &blockStatus;
        _trialCounter = 0;
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    IDMTask = self;
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

    // Set up the task mode object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [IDMTask.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [IDMTask.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:IDMTask.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];
    self.behaveMonitor.fixWindow.fillMode = kFillNever;

    // Load the items in the nib
    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"IDPhys3" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[IDMStateSystem alloc] init];
    self.locBias = [[IDMLocBias alloc] init];
    
    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"IDMControlPanel";
    [self.controlPanel.window setFrameUsingName:@"IDMControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"IDPhys3", @"IDPhys3")];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kIDMFixateMSKey]) {
        longValue = [IDMTask.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDMNumCohDecStepsKey] || [key isEqualTo:kIDMNumCohIncStepsKey]) {
        // requestReset calls updateBlockStatus, but if we don't call first here, the tables won't get updated
        // after sorting.  Don't know why, but no harm in the additional call.
        [IDMUtilities updateBlockStatus];
        [IDMUtilities requestReset];
        [IDMTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDMTask.pBS];
    }
    else if ([key isEqualTo:kIDMDecBaseCohPCKey] || [key isEqualTo:kIDMIncBaseCohPCKey] ||
             [key isEqualTo:kIDMTargetDelayMSKey] || [key isEqualTo:kIDMPreStepMSKey] ||
             [key isEqualTo:kIDMStepMSKey]) {
        longValue = [IDMTask.defaults integerForKey:kIDMPreStepMSKey];
        [IDMTask.dataDoc putEvent:@"preStepMS" withData:&longValue];       // Behavior window needs these events
        longValue = [IDMTask.defaults integerForKey:kIDMStepMSKey];
        [IDMTask.dataDoc putEvent:@"stepMS" withData:&longValue];
        longValue = [IDMTask.defaults integerForKey:kIDMTargetDelayMSKey];
        [IDMTask.dataDoc putEvent:@"targetDelayMS" withData:&longValue];
        [IDMUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDMCohDecStepArrayKey] || [key isEqualTo:kIDMCohIncStepArrayKey]) {
        [IDMUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDMDotsAziDegKey] || [key isEqualTo:kIDMDotsEleDegKey]) {
        [self.stimuli scaleDots];
    }
    else if ([key isEqualTo:kIDMTestStimKey] || ([key isEqualTo:kIDMResetCohStepsKey] && IDMTask.mode == kTaskIdle)) {
        [IDMUtilities reset];
    }
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDMTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [IDMUtilities postFileEvents];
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
