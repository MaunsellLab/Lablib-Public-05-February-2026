//
// DotsRFMap.m
// DotsRFMap
//
// Copyright 2006-2026. All rights reserved.
//

#import "DRF.h"
#import "DotsRFMap.h"
#import "DRFSummaryController.h"
#import "DRFSpikeController.h"
#import "DRFUtilities.h"
#import "DRFStimuli.h"
#import "DRFMapStimTable.h"
#import <Lablib/LLSystemUtil.h>

#define keys @[kDRFStimTableCountsKey, kDRFStimTablesKey, kDRFStimDurationMSKey, \
    kDRFMapStimDurationMSKey, kDRFMapInterstimDurMSKey,kDRFInterstimMSKey,\
    kDRFMappingBlocksKey, kDRFStimRepsPerBlockKey,\
    kDRFMapStimDurationMSKey, kDRFMapInterstimDurMSKey, kDRFMapStimPerTrialKey, kDRFSpikeChannelKey]

EventDataDef dotsStructDef[] = kLLRandomDotsEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef mappingBlockStatusDef[] = {
    {"long",    "stimDone", 1, offsetof(MappingBlockStatus, stimDone)},
    {"long",    "stimLimit", 1, offsetof(MappingBlockStatus, stimLimit)},
    {"long",    "blocksDone", 1, offsetof(MappingBlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(MappingBlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"long",    "sequenceIndex", 1, offsetof(StimDesc, sequenceIndex)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"long",    "frameRendered", 1, offsetof(StimDesc, frameRendered)},
    {"long",    "frameRateHz", 1, offsetof(StimDesc, frameRateHz)},
    {"float",   "cohChangePC", 1, offsetof(StimDesc, cohChangePC)},
    {"float",   "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",   "directionDeg", 1, offsetof(StimDesc, directionDeg)},
    {"float",   "speedDPS", 1, offsetof(StimDesc, speedDPS)},
    {"float",   "radiusDeg", 1, offsetof(StimDesc, radiusDeg)},
    {"long",    "azimuthIndex", 1, offsetof(StimDesc, azimuthIndex)},
    {"long",    "elevationIndex", 1, offsetof(StimDesc, elevationIndex)},
    {"long",    "directionIndex", 1, offsetof(StimDesc, directionIndex)},
    {"long",    "speedIndex", 1, offsetof(StimDesc, speedIndex)},
    {"long",    "radiusIndex", 1, offsetof(StimDesc, radiusIndex)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",    "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",    "fixateMS", 1, offsetof(TrialDesc, fixateMS)},
    {"float",   "driftDirDeg", 1, offsetof(TrialDesc, driftDirDeg)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "blocks", 1, offsetof(BehaviorSetting, blocks)},
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"float",    "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {nil}};

EventDataDef mapParamsDef[] = {
    {"long",    "n", 1, offsetof(MapParams, n)},
    {"float",   "minValue", 1, offsetof(MapParams, minValue)},
    {"float",   "maxValue", 1, offsetof(MapParams, maxValue)},
    {nil}};

EventDataDef mapSettingsDef[] = {
    {"struct",  "azimuthDeg", 1, offsetof(MapSettings, azimuthDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "elevationDeg", 1, offsetof(MapSettings, elevationDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "directionDeg", 1, offsetof(MapSettings, directionDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "speedDPS", 1, offsetof(MapSettings, speedDPS), sizeof(MapParams), mapParamsDef},
    {"struct",  "radiusDeg", 1, offsetof(MapSettings, radiusDeg), sizeof(MapParams), mapParamsDef},
    {nil}};
 
EventDefinition DRFEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"mappingDots",     sizeof(RandomDots),     {"struct", "mappingDots", 1, 0, sizeof(RandomDots), dotsStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting),{"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"mapSettings",     sizeof(MapSettings),    {"struct", "mapSettings", 1, 0, sizeof(MapSettings), mapSettingsDef}},
    {"eccentricityDeg", sizeof(float),          {"float"}},
    {"polarAngleDeg",   sizeof(float),          {"float"}},
    {"spikeChannel",    sizeof(long),           {"long"}},             // which stim are driving spikes

    // timing parameters
    {"stimDurationMS",          sizeof(long),               {"long"}},
    {"interstimMS",             sizeof(long),               {"long"}},
    {"mapStimDurationMS",       sizeof(long),               {"long"}},
    {"mapInterstimDurationMS",  sizeof(long),               {"long"}},
    {"stimLeadMS",              sizeof(long),               {"long"}},
    {"fixateMS",                sizeof(long),               {"long"}},
    {"tooFastTimeMS",           sizeof(long),               {"long"}},
    {"blockStatus",             sizeof(BlockStatus),        {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"mappingBlockStatus",      sizeof(MappingBlockStatus), {"struct", "mappingBlockStatus", 1, 0, sizeof(MappingBlockStatus), mappingBlockStatusDef}},

    // declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    // marking the course of each trial
    {"preStimuli",          0,                      {"no data"}},
    {"stimulusOnFrame", sizeof(long),       {"long"}},
    {"stimulusOffFrame",sizeof(long),       {"long"}},
    {"dotsOn",          sizeof(long),       {"long"}},
    {"stimDesc",            sizeof(StimDesc),       {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"stimulusOffTime",     0,                      {"no data"}},
    {"stimulusOnTime",      0,                      {"no data"}},
    {"postStimuli",         0,                      {"no data"}},
    {"targetOn",            0,                      {"no data"}},
    {"tooFast",             0,                      {"no data"}},
    {"react",               0,                      {"no data"}},
    {"fixGrace",            0,                      {"no data"}},
    {"numMapStim",          sizeof(long),           {"long"}},
    {"taskMode",            sizeof(long),           {"long"}},
    {"reset",               sizeof(long),           {"long"}},
};

LLTaskPlugIn        *task = nil;

@interface DotsRFMap()

@property (strong) NSArray *observerKeyArray;
@property (strong) IBOutlet NSButton *mapDotsButton;

@end

@implementation DotsRFMap

BlockStatus blockStatus;

DRFSpikeController *spikeController;

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];
    _stimuli = [[DRFStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    _mapStimTable = [[DRFMapStimTable alloc] init];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"DRFControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"DotsRFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    spikeController = [[DRFSpikeController alloc] init];
    spikeController.matlabEngine = self.matlabEngine;
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[DRFSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:DRFEvents count:(sizeof(DRFEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [DRFUtilities updateBlockStatus];
    [DRFUtilities postFileEvents];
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
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

    // Release all the display windows
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"DRFControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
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
}

- (IBAction)doDotsSettings:(id)sender;
{
    [self.stimuli.mappingDots runSettingsDialog];
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doReset:(id)sender;
{
    [DRFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[DRFStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"DotsRFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [DRFUtilities postFileEvents];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"DRF"])) {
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
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:task.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"DotsRFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[DRFStateSystem alloc] init];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"DRFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"DRFControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"DotsRFMap", @"DotsRFMap")];

    // initilize arg for randUnitInterval

    srand((unsigned int)time(nil));
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html). This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    static BOOL tested = NO;
    NSString *key;
    id newValue;
    long longValue;
    MapSettings settings;

    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kDRFStimTablesKey] || [key isEqualTo:kDRFStimTableCountsKey]) {
        [self.mapStimTable updateBlockStatus];
        settings = [self.mapStimTable mapSettings];
        [self.dataDoc putEvent:@"mapSettings" withData:&settings];
    }
    else if ([key isEqualTo:kDRFSpikeChannelKey]) {
        longValue = [task.defaults integerForKey:kDRFSpikeChannelKey];
        [self.dataDoc putEvent:@"spikeStim" withData:&longValue];
        [DRFUtilities requestReset];
    }
    else if ([key isEqualTo:kDRFMapStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kDRFMapStimDurationMSKey];
        [self.dataDoc putEvent:@"mapStimDurationMS" withData:&longValue];
        [DRFUtilities requestReset];
    }
    else if ([key isEqualTo:kDRFMapInterstimDurMSKey]) {
        longValue = [task.defaults integerForKey:kDRFMapInterstimDurMSKey];
        [self.dataDoc putEvent:@"mapInterstimDurationMS" withData:&longValue];
        [DRFUtilities requestReset];
    }
    else if ([key isEqualTo:kDRFStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kDRFStimDurationMSKey];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        [DRFUtilities requestReset];
    }
    else if ([key isEqualTo:kDRFInterstimMSKey]) {
        longValue = [task.defaults integerForKey:kDRFInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        [DRFUtilities requestReset];
    }
    else if ([key isEqualTo:kDRFStimRepsPerBlockKey]) {
        [DRFUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kDRFMappingBlocksKey]) {
        [_mapStimTable updateBlockStatus];
        MappingBlockStatus status = self.mapStimTable.blockStatus;
        [self.dataDoc putEvent:@"mappingBlockStatus" withData:&status];
    }
    else if ([key isEqualTo:kDRFMapStimDurationMSKey] || [key isEqualTo:kDRFMapInterstimDurMSKey] ||
             [key isEqualTo:kDRFMapStimPerTrialKey]) {
        longValue = ([task.defaults integerForKey:kDRFMapStimDurationMSKey] +
                [task.defaults integerForKey:kDRFMapInterstimDurMSKey]) * [task.defaults integerForKey:kDRFMapStimPerTrialKey];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kDRFTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [DRFUtilities postFileEvents];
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
