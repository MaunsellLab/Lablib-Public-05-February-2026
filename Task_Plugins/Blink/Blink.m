//
// Blink.m
// Blink
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "AB.h"
#import "Blink.h"
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "ABSummaryController.h"
#import "ABBehaviorController.h"
#import "ABUtilities.h"
#import "ABStimuli.h"

#define keys @[kABStimDurFramesKey, kABInterstimDurFramesKey, kABDelayArrayKey, kABStimDistributionKey, \
            kABMinPreStimSKey, kABMaxPreStimSKey, kABTargetTauSKey, kABNumDelaysKey, kABBlockLimitKey]

EventDataDef blockStatusDef[] = {
    {"long",    "numDelays", 1, offsetof(BlockStatus, numDelays)},
    {"long",    "delayStim", kMaxDelays, offsetof(BlockStatus, delayStim)},
    {"long",    "numRepsEachDelay", kMaxDelays, offsetof(BlockStatus, numRepsEachDelay)},
    {"long",    "repsDone", kMaxDelays * kNumTrialTypes, offsetof(BlockStatus, repsDone)},
    {"long",    "totalRepsPerBlock", 1, offsetof(BlockStatus, totalRepsPerBlock)},
    {"long",    "numDoneThisBlock", 1, offsetof(BlockStatus, numDoneThisBlock)},
    {"long",    "numDoneFutureBlocks", 1, offsetof(BlockStatus, numDoneFutureBlocks)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef questResultsDef[] = {
    {"boolean",    "valid", 1, offsetof(QuestResults, valid)},
    {"long",       "trials", 1, offsetof(QuestResults, trials)},
    {"float",      "threshold", 1, offsetof(QuestResults, threshold)},
    {"float",      "confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",    "type", 1, offsetof(TrialDesc, type)},
    {"long",    "numStim", 1, offsetof(TrialDesc, numStim)},
    {"long",    "rightRespIndex", 1, offsetof(TrialDesc, rightRespIndex)},
    {"long",    "leftRespIndex", 1, offsetof(TrialDesc, leftRespIndex)},
    {"long",    "delayStim", 1, offsetof(TrialDesc, delayStim)},
    {"long",    "delayIndex", 1, offsetof(TrialDesc, delayIndex)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "blocks", 1, offsetof(BehaviorSetting, blocks)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurFrames", 1, offsetof(StimSetting, stimDurFrames)},
    {"long",    "interstimDurFrames", 1, offsetof(StimSetting, interstimDurFrames)},
    {"long",    "stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
    {"float",   "minTargetOnTimeS", 1, offsetof(StimSetting, minTargetOnTimeS)},
    {"float",   "maxTargetOnTimeS", 1, offsetof(StimSetting, maxTargetOnTimeS)},
    {"float",   "targetTauS", 1, offsetof(StimSetting, targetTauS)},
    {"float",   "frameRateHz", 1, offsetof(StimSetting, frameRateHz)},
    {nil}};

EventDefinition ABEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"stimSetting",     sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"taskMode",        sizeof(long),       {"long"}},
    {"reset",           sizeof(long),       {"long"}},
    {"rightTargetChar",   sizeof(char),       {"char"}},
    {"leftTargetChar",   sizeof(char),       {"char"}},

    // timing parameters
    {"stimDurFrames",   sizeof(long),       {"long"}},
    {"interstimDurFrames", sizeof(long),    {"long"}},
    {"stimLeadMS",       sizeof(long),      {"long"}},
    {"tooFastTimeMS",    sizeof(long),      {"long"}},
    {"blockStatus",      sizeof(BlockStatus), {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"minTargetTimeS",  sizeof(float),      {"float"}},
    {"maxTargetTimeS",  sizeof(float),      {"float"}},
    {"targetTauTimeS",  sizeof(float),      {"float"}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),  {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"settingsCode",    sizeof(long),       {"long"}},

    // marking the course of each trial
    {"stimulusOnMS",    sizeof(long),       {"long"}},
    {"stimulusOffMS",   sizeof(long),       {"long"}},
    {"rightRespStimOn", sizeof(long),       {"long"}},
    {"leftRespStimOn",  sizeof(long),       {"long"}},
    {"rightReactMS",    sizeof(long),       {"long"}},
    {"leftReactMS",     sizeof(long),      {"long"}},
    {"keyResponse",     sizeof(short),      {"short"}},
    {"rewardMS",        sizeof(long),       {"long"}},
    {"questResults",    sizeof(QuestResults), {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
    {"rightRespEOT",    sizeof(long),       {"long"}},
    {"leftRespEOT",     sizeof(long),       {"long"}},
};

Blink *abTask = nil;

@interface Blink()
{
    NSWindowController      *behaviorController;
    IBOutlet NSTableView    *delayTable;
    NSArray                 *observerKeyArray;
    NSWindowController      *rightSummaryController;
    NSWindowController      *leftSummaryController;
    IBOutlet NSTextField    *stimPeriodText;
    NSArray                 *topLevelObjects;
}

@end

@implementation Blink

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    self.stimuli = [[ABStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"ABControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Blink: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[ABBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    rightSummaryController = [[ABSummaryController alloc] initWithTask:self targetType:kRightTarget];
    [self.dataDoc addObserver:rightSummaryController];
    leftSummaryController = [[ABSummaryController alloc] initWithTask:self targetType:kLeftTarget];
    [self.dataDoc addObserver:leftSummaryController];

    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:ABEvents count:(sizeof(ABEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values and start configuring values
    [self.observerKeys addObserver:self forKeyArray:observerKeyArray];

    // For reasons I never worked out, the binding to the delay array table uniquely fails to work in this
    // on plugin.  Oddly, adding it a second time seems to solve the problem.  It behaves exactly as if the
    // first binding is totally ignored.  The binding is subsequently added and removed during updateBlockStatus,
    // and that seems OK.
    [self.observerKeys addObserver:self forKey:kABDelayArrayKey];

    [ABUtilities updateBlockStatus];
    [ABUtilities reset];                                    // reset will make and load stimulus sequences
    [ABUtilities postFileEvents];
    longValue = 0;
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];          // start the experiment state system
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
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
    [self.dataDoc removeObserver:rightSummaryController];
    [self.dataDoc removeObserver:leftSummaryController];
    [self.dataDoc clearEventDefinitions];

    // Release all the display windows
    [behaviorController close];
    behaviorController = nil;
    [rightSummaryController close];
    rightSummaryController = nil;
    [leftSummaryController close];
    leftSummaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"ABControlPanel"];
    [self.controlPanel.window close];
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

- (IBAction)doReset:(id)sender;
{
    [ABUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:observerKeyArray alreadyLocked:YES];
    self.stimuli = [[ABStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Blink: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [ABUtilities reset];
    [ABUtilities postFileEvents];
}

// We count any of the relevant keystrokes as handled, so they don't generate a beep. We ignore
// those keystrokes if they occur before the minPrestimTime into each trial.  After that,
// we record the time and let the processing at endTrial decide whether the response was early
// or late. Left and right responses are processed independently.

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    // Ignore any events that are not keystrokes
    if (theEvent.type != NSEventTypeKeyDown) {
        return NO;
    }
    if (theEvent.keyCode == kSpaceKey || theEvent.keyCode == kDownArrowKey) {
        [self doRunStop:self];
        return YES;
    }
    // Ignore any keystrongs that are not one of ours
    if (theEvent.keyCode != kLeftArrowKey && theEvent.keyCode != kRightArrowKey) {
        return NO;
    }
    // save only the first response time within a valid portion of a trial
    if (self.stimuli.validTime) {
        switch (theEvent.keyCode) {
            case kLeftArrowKey:
                if (self.stimuli.leftArrowResponseS == 0) {
                    self.stimuli.leftArrowResponseS = [LLSystemUtil getTimeS];
                }
                break;
            case kRightArrowKey:
                if (self.stimuli.rightArrowResponseS == 0) {
                    self.stimuli.rightArrowResponseS = [LLSystemUtil getTimeS];
                }
                break;
        }
    }
    unsigned short keyCode = theEvent.keyCode;
    [self.dataDoc putEvent:@"keyResponse" withData:&keyCode];
    return YES;
}

- (BOOL)handlesEvents;
{
    return YES;                                        // declare that we want OS events
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"AB"])) {
        _trialCounter = 0;
        _pBS = &_blockStatus;
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    abTask = self;
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    observerKeyArray = keys;

    // Set up the task status object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [abTask.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [abTask.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"Blink" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // Initialize other task objects
    self.stateSystem = [[ABStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"ABControlPanel";
    [self.controlPanel.window setFrameUsingName:@"ABControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"Blink", @"Blink")];

    // Initialize QUEST
    self.q = (Quest *)malloc(sizeof(Quest));
    NSAssert(self.q != nil, @"Staircase: failed to allocate memory for QUEST object");
    [ABUtilities initializeQuest];         // everyone expects an open Quest, and we can't close unti we're open
    QuestOpen(self.q);                      // and we can't open until we're initialized
    
    long stimFrames = [[NSUserDefaults standardUserDefaults] integerForKey:kABStimDurFramesKey];
    [self.dataDoc putEvent:@"stimDurFrames" withData:&stimFrames];
    long interstimFrames = [[NSUserDefaults standardUserDefaults] integerForKey:kABInterstimDurFramesKey];
    [self.dataDoc putEvent:@"interstimDurFrames" withData:&interstimFrames];
    stimPeriodText.stringValue = [NSString stringWithFormat:@"Stimulus Period %.0f ms (%.1f Hz)",
                (stimFrames + interstimFrames) * 1000.0 / self.stimController.frameRateHz,
                self.stimController.frameRateHz];
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key = keyPath.pathExtension;
    if ([key isEqualToString:kABStimDistributionKey]) {
        [self reportTargetMean];
        [ABUtilities dumpArray:nil];
    }
    else if ([key isEqualToString:kABMinPreStimSKey]) {
        float minTargetS = [self.defaults floatForKey:kABMinPreStimSKey];
        [self.dataDoc putEvent:@"minTargetTimeS" withData:&minTargetS];
        [self reportTargetMean];
        [ABUtilities requestReset];
    }
    else if ([key isEqualToString:kABMaxPreStimSKey]) {
        float maxTargetS = [self.defaults integerForKey:kABMaxPreStimSKey];
        [self.dataDoc putEvent:@"maxTargetTimeS" withData:&maxTargetS];
        [self reportTargetMean];
        [ABUtilities requestReset];
    }
    else if ([key isEqualToString:kABTargetTauSKey]) {
        float tauS = [self.defaults integerForKey:key];
        [self.dataDoc putEvent:@"targetTauTimeS" withData:&tauS];
        [self reportTargetMean];
    }
    else if ([key isEqualToString:kABStimDurFramesKey] || [key isEqualToString:kABInterstimDurFramesKey]) {
        long stimFrames = [self.defaults integerForKey:kABStimDurFramesKey];
        [self.dataDoc putEvent:@"stimDurFrames" withData:&stimFrames];
        long interstimFrames = [self.defaults integerForKey:kABInterstimDurFramesKey];
        [self.dataDoc putEvent:@"interstimDurFrames" withData:&interstimFrames];
        stimPeriodText.stringValue = [NSString stringWithFormat:@"Stimulus Period %.0f ms (%.1f Hz)",
                    (stimFrames + interstimFrames) * 1000.0 / self.stimController.frameRateHz,
                    self.stimController.frameRateHz];
        [ABUtilities requestReset];
    }
    else if ([key isEqualToString:kABDelayArrayKey] || [key isEqualToString:kABNumDelaysKey] ||
             [key isEqualToString:kABBlockLimitKey]) {
        [ABUtilities updateBlockStatus];
    }

}

// Update the catch trial percent if the min, max or mean of exponentially distributed target times have changed
- (void)reportTargetMean;
{
    float meanS;
    float minTargetS = [self.defaults floatForKey:kABMinPreStimSKey];
    float maxTargetS = [self.defaults floatForKey:kABMaxPreStimSKey];
    if ([self.defaults integerForKey:kABStimDistributionKey] == kUniform) {
        meanS = (minTargetS + maxTargetS) / 2.0;
    }
    else {
        float tauS = [self.defaults floatForKey:kABTargetTauSKey];
        meanS = -tauS * logf(0.5 * (exp(-(maxTargetS - minTargetS) / tauS) + 1)) + minTargetS;
    }
    [self.defaults setValue:[NSString stringWithFormat:@"Mean target on %.1f s", meanS] forKey:kABMeanComputedKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kABTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [ABUtilities reset];
            [ABUtilities postFileEvents];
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
