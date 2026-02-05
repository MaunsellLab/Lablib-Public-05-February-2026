//
// MemorySaccade.m
// MemorySaccade
//
// Copyright 2006-2024. All rights reserved.
//

#import "MS.h"
#import "MemorySaccade.h"
#import "MSSummaryController.h"
#import "MSSignalController.h"
#import "MSSpikeController.h"
#import "MSUtilities.h"
#import <Lablib/LLEyeXYController.h>

#define        kRewardBit                0x0001

#define keys @[kMSPosition0DegKey, kMSNumPositionsKey, kMSRepsPerPositionKey, kMSVisualRepsPerPositionKey, \
    kMSEccentricityDegKey, kMSPostResponseMSKey, kMSDelayMSKey, kMSGoalMSKey, kMSFixateMSKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numPositions", 1, offsetof(BlockStatus, numPositions)},
    {"float",  "polarDeg", kMaxPositions, offsetof(BlockStatus, polarDeg)},
    {"float",  "azimuthDeg", kMaxPositions, offsetof(BlockStatus, azimuthDeg)},
    {"float",  "elevationDeg", kMaxPositions, offsetof(BlockStatus, elevationDeg)},
    {"long",   "repsPerPosition", 1, offsetof(BlockStatus, repsPerPosition)},
    {"long",   "visualRepsPerPosition", 1, offsetof(BlockStatus, visualRepsPerPosition)},
    {"long",    "repsRemaining", kMaxPositions, offsetof(BlockStatus, repsRemaining)},
    {"long",    "visualRepsRemaining", kMaxPositions, offsetof(BlockStatus, visualRepsRemaining)},
    {"long",    "repsDone", 1, offsetof(BlockStatus, repsDone)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"float",    "stimFrames", 1, offsetof(StimDesc, stimFrames)},
    {"float",  "delayAlpha", 1, offsetof(StimDesc, delayAlpha)},
    {"float",  "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",  "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",  "outerRadiusDeg", 1, offsetof(StimDesc, outerRadiusDeg)},
    {"float",  "innerRadiusDeg", 1, offsetof(StimDesc, innerRadiusDeg)},
    {"long",    "shape", 1, offsetof(StimDesc, shape)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",       "positionIndex", 1, offsetof(TrialDesc, positionIndex)},
    {"float",      "polarDeg", 1, offsetof(TrialDesc, polarDeg)},
    {"float",      "azimuthDeg", 1, offsetof(TrialDesc, azimuthDeg)},
    {"float",      "elevationDeg", 1, offsetof(TrialDesc, elevationDeg)},
    {"long",       "fixateMS", 1, offsetof(TrialDesc, fixateMS)},
    {"long",       "goalDurMS", 1, offsetof(TrialDesc, goalDurMS)},
    {"long",       "delayMS", 1, offsetof(TrialDesc, delayMS)},
    {"long",       "tooFastMS", 1, offsetof(TrialDesc, tooFastMS)},
    {"long",       "maxSaccadeDurMS", 1, offsetof(TrialDesc, maxSaccadeDurMS)},
    {"long",       "reactMS", 1, offsetof(TrialDesc, reactMS)},
    {"long",       "rewardMS", 1, offsetof(TrialDesc, rewardMS)},
    {"boolean",    "redoingError", 1, offsetof(TrialDesc, redoingError)},
    {"boolean",    "redoingIncomplete", 1, offsetof(TrialDesc, redoingIncomplete)},
    {"boolean",    "goalRemains", 1, offsetof(TrialDesc, goalRemains)},
    {"boolean",    "visuallyGuided", 1, offsetof(TrialDesc, visuallyGuided)},
    {"float",      "delayAlpha", 1, offsetof(TrialDesc, delayAlpha)},
    {nil}};

EventDataDef taskSettingDef[] = {
    {"long",    "intertrialMS", 1, offsetof(TaskSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(TaskSetting, acquireMS)},
    {"long",    "fixateMS", 1, offsetof(TaskSetting, fixateMS)},
    {"long",    "fixateJitterPC", 1, offsetof(TaskSetting, fixateJitterPC)},
    {"long",    "goalDurMS", 1, offsetof(TaskSetting, goalDurMS)},
    {"long",    "delayMS", 1, offsetof(TaskSetting, delayMS)},
    {"long",    "delayJitterPC", 1, offsetof(TaskSetting, delayJitterPC)},
    {"float",   "fixWinWidthDeg", 1, offsetof(TaskSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(TaskSetting, respWinWidthDeg)},
    {nil}};

EventDefinition MSEvents[] = {
// recorded at start of file, these need to be announced using [MSUtilities postFileEvents]
    {"taskSetting", sizeof(TaskSetting), {"struct", "taskSetting", 1, 0, sizeof(TaskSetting), taskSettingDef}},
    {"blockStatus", sizeof(BlockStatus),  {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

// declared at start of each trial    
    {"trial",               sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"settingsCode",        sizeof(long),           {"long"}},
    {"responseWindow",      sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData),
                                                        eyeWindowStructDef}},
// marking the specific events in each trial
    {"stimulus",            sizeof(StimDesc),       {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"goalOn",              0,                      {"no data"}},
    {"goalOff",             0,                      {"no data"}},
    {"stimulusOffTime",     0,                      {"no data"}},
    {"stimulusOnTime",      0,                      {"no data"}},
    {"stimulusOnFrame",     sizeof(long),           {"long"}},
    {"stimulusOffFrame",    sizeof(long),           {"long"}},
    {"delay",               0,                      {"no data"}},
    {"saccade",             0,                      {"no data"}},
    {"tooFast",             0,                      {"no data"}},
    {"reactTimeMS",         sizeof(long),           {"long"}},
    {"juiceOn",             0,                      {"no data"}},
    {"taskMode",            sizeof(long),           {"long"}},
    {"targetOff",           0,                      {"no data"}},
    {"incompleteCode",      sizeof(long),           {"long"}},
    {"reset",               sizeof(long),           {"long"}},
    {"stopDataCollection",  0,                      {"no data"}},
    {"memorySaccadeResult", sizeof(long),           {"long"}},
};

short                   keyCode = -1;
MemorySaccade           *msTask;

@interface MemorySaccade()
{
    BlockStatus     blockStatus;
    NSArray         *topLevelObjects;
    TrialDesc       trial;
}

@property (strong) NSArray *observerKeyArray;

@end

@implementation MemorySaccade
{
    LLEyeXYController           *eyeXYController;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    [super activate];
    _stimuli = [[MSStimuli alloc] init];

// Create on-line display windows

    [self.self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MS: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    signalController = [[MSSignalController alloc] init];
    [self.dataDoc addObserver:signalController];
    
    spikeController = [[MSSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];
    _respWindow = [[LLEyeWindow alloc] initWithCalibrator:self.eyeCalibrator];
    _respWindow.color = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
    _respWindow.index = 0;
    [eyeXYController addEyeWindow:_respWindow];

    summaryController = [[MSSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MSEvents count:(sizeof(MSEvents) / sizeof(EventDefinition))];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];     // Respond to changes in values

    [MSUtilities updateBlockStatus];
    [MSUtilities postFileEvents];
    [MSUtilities reset];
//    /*longValue*/ = 0;
//    [self.dataDoc putEvent:@"reset" withData:&longValue];
//    [self.digitalOut outputEventName:@"reset" withData:longValue];
    

// Set up the data collector to handle our data types

    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
    [matlabController activate:self];
    [matlabController doDParams];
    [MSUtilities updateBlockStatus];
    
    self.active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
    NSData *data = [self.dataController dataOfType:@"spike0"];
    if (data != nil) {
        [self postSpikeData:data channel:0];
        long numSpikes = data.length / sizeof(short);
        short *spikePtr = (short *)data.bytes;
        for (long spikeIndex = 0; spikeIndex < numSpikes; spikeIndex++) {
            long spikeTimestamp = *spikePtr++;
            [self.dataDoc putEvent:@"spike0" withData:(Ptr)&spikeTimestamp];
        }
    }
}

// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    
    [matlabController deactivate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:signalController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

    // Release all the display windows
    [signalController close];
    signalController = nil;
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController  = nil;
    [summaryController close];
    summaryController  = nil;
    [self.controlPanel.window close];

    [self.stimuli cleanup];
    _stimuli  = nil;
     self.active = NO;
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};

    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.observerKeys = nil;
    matlabController  = nil;
    [self.controlPanel.window saveFrameUsingName:@"MSControlPanel"];
    self.controlPanel = nil;
    topLevelObjects= nil;
    self.settingsController = nil;
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doGoalSettings:(id)sender;
{
    [self.stimuli doGoalSettings];
}

- (IBAction)doReset:(id)sender;
{
    [MSUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[MSStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MS: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [MSUtilities postFileEvents];
}


// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise

//- (BOOL)handleEvent:(NSEvent *)theEvent;
//{
//    long keyHit;
//    
//    if (theEvent.type == NSEventTypeKeyDown) {
//        keyHit = theEvent.keyCode;
//        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
//            _keyCode = keyHit;
//            return YES;
//        }
//    }
//    return NO;
//}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"MS"])) {
        _trialCounter = 0;
        _pBS = &blockStatus;
        _pT = &trial;
        [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
                forName:@"FactorToOctaveStepTransformer"];
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimController, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    //keyCode = -1;

    msTask = self;
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;

    self.taskStatus = [[LLTaskStatus alloc] init];

    // Set up the task status object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [self.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
         @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [self.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:self.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MemorySaccade" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[MSStateSystem alloc] init];
    long subjN = rand();
    matlabController = [[MSMatlabController alloc] initWithMatFile:@"MSMatlab" subjectNumber:subjN];
    
// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"MSControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MSControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MemorySaccade", @"MemorySaccade")];
    
// initilize arg for randUnitInterval()
    srand((unsigned int)time(nil));
}

- (NSString *)name;
{
    return @"MemorySaccade";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
	static BOOL tested = NO;
	NSString *key;
	id newValue;
    //long longValue;
    //static long lastSubjectNumber = -1;
    
    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kMSPosition0DegKey] || [key isEqualTo:kMSNumPositionsKey] ||
        [key isEqualTo:kMSEccentricityDegKey] || [key isEqualTo:kMSRepsPerPositionKey] ||
        [key isEqualTo:kMSVisualRepsPerPositionKey] || [key isEqualTo:kMSGoalMSKey]){
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
//    displayMode.widthPix = 1024;
//    displayMode.heightPix = 768;
//    displayMode.pixelBits = 32;
//    displayMode.frameRateHz = 100;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kMSTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [MSUtilities postFileEvents];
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
