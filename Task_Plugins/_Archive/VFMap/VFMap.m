//
//  VFMap.m
//  VFMap
//
//  Copyright 2006-2023. All rights reserved.
//

#import "VF.h"
#import "VFMap.h"
#import "VFSummaryController.h"
#import "VFUtilities.h"
#import "VFStimuli.h"
#import "VFMapStimTable.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>

#define        kRewardBit                0x0001
#define keys @[kVFStimTableCountsKey, kVFStimTablesKey, kVFMapStimDurationMSKey, kVFMapInterstimDurationMSKey,\
    kVFMappingBlocksKey, kVFMapStimRadiusSigmaRatioKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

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
    {"float",   "contrastPC", 1, offsetof(StimDesc, contrastPC)},
    {"float",   "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",   "sigmaDeg", 1, offsetof(StimDesc, sigmaDeg)},
    {"float",   "radiusDeg", 1, offsetof(StimDesc, radiusDeg)},
    {"float",   "spatialFreqCPD", 1, offsetof(StimDesc, spatialFreqCPD)},
    {"float",   "directionDeg", 1, offsetof(StimDesc, directionDeg)},
    {"float",   "temporalFreqHz", 1, offsetof(StimDesc, temporalFreqHz)},
    {"long",    "azimuthIndex", 1, offsetof(StimDesc, azimuthIndex)},
    {"long",    "elevationIndex", 1, offsetof(StimDesc, elevationIndex)},
    {"long",    "sigmaIndex", 1, offsetof(StimDesc, sigmaIndex)},
    {"long",    "spatialFreqIndex", 1, offsetof(StimDesc, spatialFreqIndex)},
    {"long",    "directionIndex", 1, offsetof(StimDesc, directionIndex)},
    {"long",    "contrastIndex", 1, offsetof(StimDesc, contrastIndex)},
    {"long",    "temporalFreqIndex", 1, offsetof(StimDesc, temporalFreqIndex)},
    {"long",    "temporalModulation", 1, offsetof(StimDesc, temporalModulation)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "rewardSchedule", 1, offsetof(BehaviorSetting, rewardSchedule)},
    {"long",    "rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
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
    {"struct",  "spatialFreqCPD", 1, offsetof(MapSettings, spatialFreqCPD), sizeof(MapParams), mapParamsDef},
    {"struct",  "sigmaDeg", 1, offsetof(MapSettings, sigmaDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "contrastPC", 1, offsetof(MapSettings, contrastPC), sizeof(MapParams), mapParamsDef},
    {"struct",  "temporalFreqHz", 1, offsetof(MapSettings, temporalFreqHz), sizeof(MapParams), mapParamsDef},
    {nil}};
    
EventDefinition VFEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"mappingGabor",    sizeof(Gabor),          {"struct", "mappingGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting),{"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"mapSettings",     sizeof(MapSettings),    {"struct", "mapSettings", 1, 0, sizeof(MapSettings), mapSettingsDef}},
    {"eccentricityDeg", sizeof(float),          {"float"}},
    {"polarAngleDeg",   sizeof(float),          {"float"}},
    // timing parameters
    {"mapStimDurationMS",       sizeof(long),               {"long"}},
    {"mapInterstimDurationMS",  sizeof(long),               {"long"}},
    {"mappingBlockStatus",      sizeof(MappingBlockStatus), {"struct", "mappingBlockStatus", 1, 0, sizeof(MappingBlockStatus), mappingBlockStatusDef}},
    {"meanTargetTimeMS",        sizeof(long),               {"long"}},
    {"minTargetTimeMS",         sizeof(long),               {"long"}},
    {"maxTargetTimeMS",         sizeof(long),               {"long"}},
    // marking the course of each trial
    {"stimulus",                sizeof(StimDesc),        {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"stimulusOffTime",         0,                          {"no data"}},
    {"stimulusOnTime",          0,                          {"no data"}},
    {"taskMode",                sizeof(long),               {"long"}},
    {"reset",                   sizeof(long),               {"long"}},
};

MappingBlockStatus  mappingBlockStatus;
BOOL                resetFlag;
LLTaskPlugIn        *task = nil;
long                trialCounter;

@implementation VFMap

@synthesize name = _name;
@synthesize prefix = _prefix;

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];

    self.stimuli = [[VFStimuli alloc] init]; // Erase the stimulus display
    
//    // Insert Actions and Settings menus into menu bar
//
//    [NSApp.mainMenu insertItem:actionsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
//    [NSApp.mainMenu insertItem:settingsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
//
    // Make sure that the task status is in the right state
    
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    _mapStimTable = [[VFMapStimTable alloc] initWithIndex:0];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"VFControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"VFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    summaryController = [[VFSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:VFEvents count:(sizeof(VFEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                                                            object:self.controlPanel];
    
    [VFUtilities postFileEvents];
    longValue = 0;
    [task.self.dataDoc putEvent:@"reset" withData:&longValue];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];              // Start the experiment state system
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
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
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"VFControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
    self.stimuli = nil;
//    [self.settingsController extractSettings];

    // Remove Actions and Settings menus from menu bar
         
    [super deactivate:self];
//    if (settingsMenuItem != nil) {
//        [NSApp.mainMenu removeItem:self.settingsMenuItem];
//    }
//    if (actionsMenuItem != nil) {
//        [NSApp.mainMenu removeItem:self.actionsMenuItem];
//    }
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.observerKeys = nil;
    self.controlPanel = nil;
}

- (IBAction)doReset:(id)sender;
{
    [VFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[VFStimuli alloc] init];
}

- (instancetype)init;
{
    if ((self = [super init])) {
        _name = @"VFMap";
        _prefix = @"VF";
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

//    self.settingsController = [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"VF"];
    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"VFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[VFStateSystem alloc] init];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"VFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"VFControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"VFMap", @"VFMap")];
}

- (TaskMode)mode;
{
    return self.taskStatus.mode;
}

- (NSString *)name;
{
    return @"VFMap";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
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
    if ([key isEqualTo:kVFStimTablesKey] || [key isEqualTo:kVFStimTableCountsKey]) {
        [self.mapStimTable updateBlockParameters];
        settings = [self.mapStimTable mapSettings];
        [self.dataDoc putEvent:@"mapSettings" withData:&settings];
        [VFUtilities requestReset];
    }
    else if ([key isEqualTo:kVFMapStimDurationMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMapStimDurationMSKey];
        [self.dataDoc putEvent:@"mapStimDurationMS" withData:&longValue];
        [VFUtilities requestReset];
    }
    else if ([key isEqualTo:kVFMapInterstimDurationMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMapInterstimDurationMSKey];
        [self.dataDoc putEvent:@"mapInterstimDurationMS" withData:&longValue];
        [VFUtilities requestReset];
    }
    else if ([key isEqualTo:kVFMappingBlocksKey]) {
        mappingBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMappingBlocksKey];
        [task.self.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    }
    else if ([key isEqualTo:kVFMapStimContrastPCKey])    {
        [self.stimuli clearStimList];
    }
}

- (NSString *)prefix;
{
    return @"VF";
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1280; //1024;
    displayMode.heightPix = 720; //768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 100;
    return displayMode;
}

- (void)setMode:(TaskMode)newMode;
{
    self.taskStatus.mode = newMode;
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kVFTaskStatusKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kVFTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [VFUtilities postFileEvents];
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
