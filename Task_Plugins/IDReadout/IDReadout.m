//
// IDReadout.m
// IDReadout
//
// Copyright 2025-2026. All rights reserved.
//

#include <dlfcn.h>

#import "IDR.h"
#import "IDReadout.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLRDKMixture.h>
#import <Lablib/LLForceToFrameTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "IDRBehaviorController.h"
#import "IDRLocBias.h"
#import "IDRKernelController.h"
#import "IDRSpikeController.h"
#import "IDRStimuli.h"
#import "IDRSummaryController.h"
#import "IDRUtilities.h"

#define keys @[kIDRFixateMSKey, kIDRPreStepMSKey, kIDRStepMSKey, kIDRDecBaseCohPCKey, kIDRIncBaseCohPCKey, \
    kIDRCohDecStepArrayKey, kIDRCohIncStepArrayKey, kIDRFixateMSKey, \
    kIDRDotsAziDegKey, kIDRDotsEleDegKey, kIDRTargetDelayMSKey, \
    kIDRNumCohIncStepsKey, kIDRNumCohDecStepsKey, kIDRResetCohStepsKey, \
    kIDRCohNoiseFrameMSKey, kIDRPrefCohNoisePCKey, kIDRProbeCohNoisePCKey];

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
    {"long",    "prefCohNoisePC", 1, offsetof(BlockStatus, prefCohNoisePC)},
    {"long",    "probeCohNoisePC", 1, offsetof(BlockStatus, probeCohNoisePC)},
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
    {"float",   "prefCohNoisePC", 1, offsetof(TrialDesc, prefCohNoisePC)},
    {"float",   "probeCohNoisePC", 1, offsetof(TrialDesc, probeCohNoisePC)},
    {"long",    "cohNoiseFrameMS", 1, offsetof(TrialDesc, cohNoiseFrameMS)},
    {nil}};

EventDefinition IDREvents[] = {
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
    {"probeDirDeg",     sizeof(long),       {"long"}},
    {"prefNoiseCohPC",  sizeof(long),       {"long"}},
    {"probeNoiseCohPC", sizeof(long),       {"long"}},
    {"changeDots",      sizeof(RDKData),    {"struct", "changeDots", 1, 0, sizeof(RDKData), dotsStructDef}},
    {"noChangeDots",    sizeof(RDKData),    {"struct", "noChangeDots", 1, 0, sizeof(RDKData), dotsStructDef}},
    {"changeTimesMS",   sizeof(long),       {"long", "changeTimesMS", -1}}, // coh noise step times re vis stimon
    {"noChangeTimesMS", sizeof(long),       {"long", "noChangeTimesMS", -1}}, // same for unchanging dot
    {"changePrefCohsPC",    sizeof(long),   {"long", "changePrefCohsPC", -1}},  // pref coh PC values
    {"noChangePrefCohsPC",  sizeof(long),   {"long", "noChangePrefCohsPC", -1}},
    {"changeProbeCohsPC",   sizeof(long),  {"long", "changeProbeCohsPC", -1}},  // probecoh PC values
    {"noChangeProbeCohsPC", sizeof(long),  {"long", "noChangeProbeCohsPC", -1}},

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

IDReadout *IDRTask = nil;

@interface IDReadout()

@property (strong) IBOutlet NSTableView *cohDecTable;
@property (strong) IBOutlet NSTableView *cohDecViolationsTable;
@property (strong) IBOutlet NSTableView *cohIncTable;
@property (strong) IBOutlet NSTableView *cohIncViolationsTable;
@property (strong) IBOutlet NSTextField *frameRoundingText;
@property (strong) NSArray *observerKeyArray;

- (IBAction)doDotsSettings:(id)sender;
- (IBAction)doDecFixSettings:(id)sender;
- (IBAction)doIncFixSettings:(id)sender;

@end

@implementation IDReadout
{
    NSWindowController          *behaviorController;
    BlockStatus                 blockStatus;
    LLEyeXYController           *eyeXYController;
    NSWindowController          *kernelController;
    NSWindowController          *spikeController;
    IDRSummaryController        *summaryController;
    NSArray                     *topLevelObjects;
}

// Start the method that will collect data from the event buffer
- (void)activate;
{
    long longValue;
    
    [super activate];
    self.stimuli = [[IDRStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];
    
    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"IDRControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDReadout: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    
    behaviorController = [[IDRBehaviorController alloc] init];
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
    kernelController = [[IDRKernelController alloc] init];
    [self.dataDoc addObserver:kernelController];
    spikeController = [[IDRSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];
    summaryController = [[IDRSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
    
    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                         count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:IDREvents count:(sizeof(IDREvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [IDRUtilities postFileEvents];
    [IDRUtilities updateBlockStatus];
    [IDRTask.dataDoc putEvent:@"blockStatus" withData:IDRTask.pBS];
    longValue = 0;
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
                                                selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
    [self postNoiseFrameRounding];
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
    [self.controlPanel.window saveFrameUsingName:@"IDRControlPanel"];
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
    [IDRUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[IDRStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDReadout: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [IDRUtilities postFileEvents];
    [IDRTask.dataDoc putEvent:@"blockStatus" withData:IDRTask.pBS];
}

- (IBAction)doTargetSettings:(id)sender;
{
    [self.stimuli.targetSpots[kRFDots] runSettingsDialog];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"IDR"])) {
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
    IDRTask = self;
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    [NSValueTransformer setValueTransformer:[[LLForceToFrameTransformer alloc]
            initWithFrameRate:self.stimController.frameRateHz]
            forName:@"IDRForceToFrameTransformer"];

    // Set up the task mode object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [IDRTask.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [IDRTask.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:IDRTask.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];
    self.behaveMonitor.fixWindow.fillMode = kFillNever;

    // Load the items in the nib
    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"IDReadout" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[IDRStateSystem alloc] init];
    self.locBias = [[IDRLocBias alloc] init];
    
    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"IDRControlPanel";
    [self.controlPanel.window setFrameUsingName:@"IDRControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"IDReadout", @"IDReadout")];

    _decViolations = [[IDRCohViolations alloc] initWithTable:_cohDecViolationsTable
                                              blockStatusPtr:(BlockStatus *)&blockStatus type:kDecChange];
    _incViolations = [[IDRCohViolations alloc] initWithTable:_cohIncViolationsTable
                                              blockStatusPtr:(BlockStatus *)&blockStatus type:kIncChange];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kIDRFixateMSKey]) {
        longValue = [IDRTask.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDRNumCohDecStepsKey] || [key isEqualTo:kIDRNumCohIncStepsKey]) {
        // requestReset calls updateBlockStatus, but if we don't call first here, the tables won't get updated
        // after sorting.  Don't know why, but no harm in the additional call.
        [IDRUtilities updateBlockStatus];
        [IDRUtilities requestReset];
    }
    else if ([key isEqualTo:kIDRDecBaseCohPCKey] || [key isEqualTo:kIDRIncBaseCohPCKey] ||
             [key isEqualTo:kIDRTargetDelayMSKey] || [key isEqualTo:kIDRPreStepMSKey] ||
             [key isEqualTo:kIDRStepMSKey]) {
        longValue = [IDRTask.defaults integerForKey:kIDRPreStepMSKey];
        [IDRTask.dataDoc putEvent:@"preStepMS" withData:&longValue];       // Behavior window needs these events
        longValue = [IDRTask.defaults integerForKey:kIDRStepMSKey];
        [IDRTask.dataDoc putEvent:@"stepMS" withData:&longValue];
        longValue = [IDRTask.defaults integerForKey:kIDRTargetDelayMSKey];
        [IDRTask.dataDoc putEvent:@"targetDelayMS" withData:&longValue];
        [IDRUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDRCohDecStepArrayKey] || [key isEqualTo:kIDRCohIncStepArrayKey]  ||
             [key isEqualTo:kIDRPrefCohNoisePCKey] || [key isEqualTo:kIDRProbeCohNoisePCKey]) {
        [IDRUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kIDRDotsAziDegKey] || [key isEqualTo:kIDRDotsEleDegKey]) {
        [self.stimuli scaleDots];
    }
    else if ([key isEqualTo:kIDRResetCohStepsKey] && IDRTask.mode == kTaskIdle) {
        [IDRUtilities reset];
    }
    else if ([key isEqualTo:kIDRCohNoiseFrameMSKey]) {
        [self postNoiseFrameRounding];
        // requestReset calls updateBlockStatus, but if we don't call first here, the tables won't get updated
        // after sorting.  Don't know why, but no harm in the additional call.
//        [IDRUtilities updateBlockStatus];
//        [IDRUtilities requestReset];
    }
}

- (void)postNoiseFrameRounding;
{
    float roundedMS = [self.stimuli roundedNoiseFrameMS];
    [self.frameRoundingText setStringValue:(roundedMS == [self.defaults floatForKey:kIDRCohNoiseFrameMSKey]) ? @"" :
                [NSString stringWithFormat: @"At video rate (%.1f Hz) actual noise frame period will be %.1f ms",
                self.stimController.frameRateHz, roundedMS]];
}

// Respond to changes in the stimulus settings
- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDRTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [IDRUtilities postFileEvents];
            [IDRTask.dataDoc putEvent:@"blockStatus" withData:IDRTask.pBS];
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
