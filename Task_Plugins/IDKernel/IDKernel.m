//
// IDKernel.m
// IDKernel
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "IDK.h"
#import "IDKernel.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLRDKUniform.h>
#import <Lablib/LLForceToFrameTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "IDKBehaviorController.h"
#import "IDKLocBias.h"
#import "IDKKernelController.h"
#import "IDKSpikeController.h"
#import "IDKStimuli.h"
#import "IDKSummaryController.h"
#import "IDKUtilities.h"

#define keys @[kIDKFixateMSKey, kIDKPreStepMSKey, kIDKStepMSKey, kIDKDecBaseCohPCKey, kIDKIncBaseCohPCKey, \
    kIDKCohDecStepArrayKey, kIDKCohIncStepArrayKey, kIDKFixateMSKey, \
    kIDKDotsAziDegKey, kIDKDotsEleDegKey, kIDKTargetDelayMSKey, \
    kIDKNumCohIncStepsKey, kIDKNumCohDecStepsKey, kIDKResetCohStepsKey, kIDKCohNoiseFrameMSKey, kIDKCohNoisePCKey];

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
    {"long",    "baseCohPC", 1, offsetof(BlockStatus, baseCohPC)},
    {"long",    "baseCohs", kNumChangeTypes, offsetof(BlockStatus, baseCohs)},
    {"long",    "numInstructTrials", 1, offsetof(BlockStatus, numInstructTrials)},
    {"long",    "numSteps", kNumChangeTypes, offsetof(BlockStatus, numSteps)},
    {"long",    "stepCohPC", kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, stepCohPC)},
    {"boolean", "cohNoise", kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, cohNoise)},
    {"long",    "cohNoisePC", 1, offsetof(BlockStatus, cohNoisePC)},
    {"long",    "cohNoiseFrameMS", 1, offsetof(BlockStatus, cohNoiseFrameMS)},
    {"long",    "numRepsEachBlock", kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, numRepsEachBlock)},
    {"long",    "repsRemainingInBlock",  kNumChangeTypes * kMaxCohStep, offsetof(BlockStatus, repsRemainingInBlock)},
    {"long",    "repsPerBlock", kNumChangeTypes, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "repsDoneThisBlock", kNumChangeTypes, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "changeType", 1, offsetof(BlockStatus, changeType)},
    {"long",    "changesDone", 1, offsetof(BlockStatus, changesDone)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean", "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"long",    "changeSide", 1, offsetof(TrialDesc, changeSide)},
    {"long",    "preStepMS", 1, offsetof(TrialDesc, preStepMS)},
    {"long",    "stepMS", 1, offsetof(TrialDesc, stepMS)},
    {"long",    "targetDelayMS", 1, offsetof(TrialDesc, targetDelayMS)},
    {"long",    "changeIndex", 1, offsetof(TrialDesc, changeIndex)},
    {"long",    "stepIndex", 1, offsetof(TrialDesc, stepIndex)},
    {"boolean", "cohNoise", 1, offsetof(TrialDesc, cohNoise)},
    {"long",    "baseCohPC", 1, offsetof(TrialDesc, baseCohPC)},
    {"long",    "stepCohPC", 1, offsetof(TrialDesc, stepCohPC)},
    {"float",   "cohNoisePC", 1, offsetof(TrialDesc, cohNoisePC)},
    {"long",   "cohNoiseFrameMS", 1, offsetof(TrialDesc, cohNoiseFrameMS)},
    {nil}};

EventDefinition IDKEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting),
        behaviorSettingDef}},
    {"taskMode",        sizeof(long),       {"long"}},
    {"reset",           sizeof(long),       {"long"}},
    {"fixateMS",        sizeof(long),       {"long"}},
    {"preStepMS",       sizeof(long),       {"long"}},
    {"stepMS",          sizeof(long),       {"long"}},
    {"targetDelayMS",   sizeof(long),       {"long"}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),  {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",  sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData),
        eyeWindowStructDef}},
    {"blockStatus",     sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"RFBias",          sizeof(float),      {"float"}},
    {"changeDots",      sizeof(RDKData),    {"struct", "changeDots", 1, 0, sizeof(RDKData), dotsStructDef}},
    {"noChangeDots",      sizeof(RDKData),  {"struct", "noChangeDots", 1, 0, sizeof(RDKData), dotsStructDef}},
    {"changeTimesMS",   sizeof(long),       {"long", "changeTimesMS", -1}}, // coh noise step times re vis stimon
    {"changeCohsPC",    sizeof(long),       {"long", "changeCohsPC", -1}},  // corresponding coh PC values
    {"noChangeTimesMS", sizeof(long),       {"long", "noChangeTimesMS", -1}}, // same for unchanging dot
    {"noChangeCohsPC",  sizeof(long),       {"long", "noChangeCohsPC", -1}},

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

IDKernel *IDKTask = nil;

@interface IDKernel()

@property (strong) IBOutlet NSTableView *cohDecTable;
@property (strong) IBOutlet NSTableView *cohIncTable;
@property (strong) IBOutlet NSTextField *frameRoundingText;
@property (strong) NSArray *observerKeyArray;

- (IBAction)doDotsSettings:(id)sender;
- (IBAction)doDecFixSettings:(id)sender;
- (IBAction)doIncFixSettings:(id)sender;

@end

@implementation IDKernel
{
    NSWindowController          *behaviorController;
    BlockStatus                 blockStatus;
    LLEyeXYController           *eyeXYController;
    NSWindowController          *kernelController;
    NSWindowController          *spikeController;
    IDKSummaryController        *summaryController;
    NSArray                     *topLevelObjects;
}

// Start the method that will collect data from the event buffer
- (void)activate;
{ 
    long longValue;

    [super activate];
    self.stimuli = [[IDKStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"IDKControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDKernel: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[IDKBehaviorController alloc] init];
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
    kernelController = [[IDKKernelController alloc] init];
    [self.dataDoc addObserver:kernelController];
    spikeController = [[IDKSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];
    summaryController = [[IDKSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:IDKEvents count:(sizeof(IDKEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [IDKUtilities postFileEvents];
    [IDKUtilities updateBlockStatus];
    [IDKTask.dataDoc putEvent:@"blockStatus" withData:IDKTask.pBS];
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
    [self.dataDoc removeObserver:kernelController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [kernelController close];
    kernelController = nil;
    [spikeController close];
    spikeController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"IDKControlPanel"];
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
    [IDKUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[IDKStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDKernel: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [IDKUtilities postFileEvents];
    [IDKTask.dataDoc putEvent:@"blockStatus" withData:IDKTask.pBS];
}

- (IBAction)doTargetSettings:(id)sender;
{
    [self.stimuli.targetSpots[kRFDots] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"IDK"])) {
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
    IDKTask = self;
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    [NSValueTransformer setValueTransformer:[[LLForceToFrameTransformer alloc]
            initWithFrameRate:self.stimController.frameRateHz]
            forName:@"IDKForceToFrameTransformer"];

    // Set up the task mode object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [IDKTask.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [IDKTask.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:IDKTask.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];
    self.behaveMonitor.fixWindow.fillMode = kFillNever;

    // Load the items in the nib
    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"IDKernel" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[IDKStateSystem alloc] init];
    self.locBias = [[IDKLocBias alloc] init];
    
    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"IDKControlPanel";
    [self.controlPanel.window setFrameUsingName:@"IDKControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"IDKernel", @"IDKernel")];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kIDKFixateMSKey]) {
        longValue = [IDKTask.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDKNumCohDecStepsKey] || [key isEqualTo:kIDKNumCohIncStepsKey]) {
        // requestReset calls updateBlockStatus, but if we don't call first here, the tables won't get updated
        // after sorting.  Don't know why, but no harm in the additional call.
        [IDKUtilities updateBlockStatus];
        [IDKUtilities requestReset];
    }
    else if ([key isEqualTo:kIDKDecBaseCohPCKey] || [key isEqualTo:kIDKIncBaseCohPCKey] ||
             [key isEqualTo:kIDKTargetDelayMSKey] || [key isEqualTo:kIDKPreStepMSKey] ||
             [key isEqualTo:kIDKStepMSKey]) {
        longValue = [IDKTask.defaults integerForKey:kIDKPreStepMSKey];
        [IDKTask.dataDoc putEvent:@"preStepMS" withData:&longValue];       // Behavior window needs these events
        longValue = [IDKTask.defaults integerForKey:kIDKStepMSKey];
        [IDKTask.dataDoc putEvent:@"stepMS" withData:&longValue];
        longValue = [IDKTask.defaults integerForKey:kIDKTargetDelayMSKey];
        [IDKTask.dataDoc putEvent:@"targetDelayMS" withData:&longValue];
        [IDKUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDKCohDecStepArrayKey] || [key isEqualTo:kIDKCohIncStepArrayKey]  ||
             [key isEqualTo:kIDKCohNoisePCKey]) {
        [IDKUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDKDotsAziDegKey] || [key isEqualTo:kIDKDotsEleDegKey]) {
        [self.stimuli scaleDots];
    }
    else if ([key isEqualTo:kIDKResetCohStepsKey] && IDKTask.mode == kTaskIdle) {
        [IDKUtilities reset];
    }
    else if ([key isEqualTo:kIDKCohNoiseFrameMSKey]) {
        float msPerFrame = 1000.0 / self.stimController.frameRateHz;
        float noisePeriodMS = [[NSUserDefaults standardUserDefaults] floatForKey:kIDKCohNoiseFrameMSKey];
        float roundedMS = round(noisePeriodMS / msPerFrame) * msPerFrame;
        if (roundedMS != noisePeriodMS) {
            [self.frameRoundingText setStringValue:[NSString stringWithFormat:
                    @"At video rate (%.1f Hz) actual\nnoise period will be %.1f ms",
                    self.stimController.frameRateHz, roundedMS]];
        }
        else {
            [self.frameRoundingText setStringValue:@""];
        }
        // requestReset calls updateBlockStatus, but if we don't call first here, the tables won't get updated
        // after sorting.  Don't know why, but no harm in the additional call.
        [IDKUtilities updateBlockStatus];
        [IDKUtilities requestReset];
    }
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDKTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [IDKUtilities postFileEvents];
            [IDKTask.dataDoc putEvent:@"blockStatus" withData:IDKTask.pBS];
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
