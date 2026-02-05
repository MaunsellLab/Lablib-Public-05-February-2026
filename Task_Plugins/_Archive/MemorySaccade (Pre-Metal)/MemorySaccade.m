//
//  MemorySaccade.m
//  MemorySaccade
//
//  Copyright 2006-2020 All rights reserved.
//

#import "MS.h"
#import "MemorySaccade.h"
#import "MSSummaryController.h"
#import "MSSignalController.h"
#import "MSSpikeController.h"
#import "MSXTController.h"
#import "MSUtilities.h"

#define        kRewardBit                0x0001

// Task settings

NSString *MSAcquireMSKey = @"MSAcquireMS";
NSString *MSBlockLimitKey = @"MSBlockLimit";
NSString *MSBreakPunishMSKey = @"MSBreakPunishMS";
NSString *MSDelayJitterPCKey = @"MSDelayJitterPC";
NSString *MSDelayMSKey = @"MSDelayMS";
NSString *MSDelayAlphaKey = @"MSDelayAlpha";
NSString *MSDoSoundsKey = @"MSDoSounds";
NSString *MSEyeToUseKey = @"MSEyeToUse";
NSString *MSFixateKey = @"MSFixate";
NSString *MSFixateMSKey = @"MSFixateMS";
NSString *MSFixJitterPCKey = @"MSFixJitterPC";
NSString *MSFixWindowWidthDegKey = @"MSFixWindowWidthDeg";
NSString *MSGoalMSKey = @"MSGoalMS";
NSString *MSIntertrialMSKey = @"MSIntertrialMS";
NSString *MSRedoErrorKey = @"MSRedoError";
NSString *MSRedoIncompleteKey = @"MSRedoIncomplete";
NSString *MSRespTimeMSKey = @"MSRespTimeMS";
NSString *MSRespWindowWidthDegKey = @"MSRespWindowWidthDeg";
NSString *MSRewardMSKey = @"MSRewardMS";
NSString *MSSaccadeTimeMSKey = @"MSSaccadeTimeMS";
NSString *MSTaskStatusKey = @"MSTaskStatus";
NSString *MSTooFastMSKey = @"MSTooFastMS";
NSString *MSTrialsToBonusKey = @"MSTrialsToBonus";
NSString *MSVisuallyGuidedFractKey = @"MSVisuallyGuidedFract";

//NSString *keyPaths[] = {@"values.MSPosition0Deg", @"values.MSNumPositions", @"values.MSRepsPerPosition", \
//    @"values.MSVisualRepsPerPosition", @"values.MSEccentricityDeg", nil}; //@"values.MSSubjectNumber", nil};

#define keys @[kMSPosition0DegKey, kMSNumPositionsKey, kMSRepsPerPositionKey, kMSVisualRepsPerPositionKey,\
    kMSEccentricityDegKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numPositions", 1, offsetof(BlockStatus, numPositions)},
    {"float",  "polarDeg", kMaxPositions, offsetof(BlockStatus, polarDeg)},
    {"float",  "azimuthDeg", kMaxPositions, offsetof(BlockStatus, azimuthDeg)},
    {"float",  "elevationDeg", kMaxPositions, offsetof(BlockStatus, elevationDeg)},
    {"long",   "repsPerPosition", 1, offsetof(BlockStatus, repsPerPosition)},
    {"long",   "visualRepsPerPosition", 1, offsetof(BlockStatus, visualRepsPerPosition)},
    {"long",   "repsRemaining", kMaxPositions, offsetof(BlockStatus, repsRemaining)},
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
    {"float",    "fixWinWidthDeg", 1, offsetof(TaskSetting, fixWinWidthDeg)},
    {"float",    "respWinWidthDeg", 1, offsetof(TaskSetting, respWinWidthDeg)},
    {nil}};

DataAssignment eyeRXDataAssignment = {"eyeRXData",     "Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {"eyeRYData",     "Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {"eyeRPData",     "Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {"eyeLXData",     "Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {"eyeLYData",     "Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {"eyeLPData",     "Synthetic", 7, 5.0};
DataAssignment spike0Assignment =   {"spike0",     "Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {"VBLData",    "Synthetic", 1, 1};
    
EventDefinition MSEvents[] = {
// recorded at start of file, these need to be announced using [MSUtilities postFileEvents]
    {"taskSetting",        sizeof(TaskSetting),    {"struct", "taskSetting", 1, 0, sizeof(TaskSetting), taskSettingDef}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"subjectNumber",      sizeof(long),            {"long"}}, // not being used

// declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",        sizeof(FixWindowData),    {"struct", "responseWindowData", 1, 0, sizeof(FixWindowData),
                                                        eyeWindowStructDef}},
    {"tooFastMS",            sizeof(long),            {"no data"}},
    
// marking the specific events in each trial
    {"stimulus",        sizeof(StimDesc),   {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"goalOn",          0,                  {"no data"}},
    {"goalOff",         0,                  {"no data"}},
    {"stimulusOffTime", 0,                  {"no data"}},
    {"stimulusOnTime",  0,                  {"no data"}},
    {"delay",           0,                  {"no data"}},
    {"saccade",         0,                  {"no data"}},
    {"tooFast",         0,                  {"no data"}},
    {"react",           0,                  {"no data"}},
    {"juiceOn",         0,                  {"no data"}},
    {"taskMode",        sizeof(long),       {"long"}},
    {"incompleteCode",  sizeof(long),       {"long"}},
    {"reset",           sizeof(long),       {"long"}},
};

long                    attendLoc = 0;
BlockStatus             blockStatus = {};
MSDigitalOut            *digitalOut = nil;
short                   keyCode = -1;
BOOL                    resetFlag;
LLScheduleController    *scheduler = nil;
LLTaskPlugIn            *task = nil;
long                    trialCounter;


@implementation MemorySaccade

+ (NSInteger)version;
{
    return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;
    NSMenu *mainMenu;
    
    if (self.active) {
        return;
    }

    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];

    self.stimuli = [[MSStimuli alloc] init];

// Insert Actions and Settings menus into menu bar
     
    mainMenu = NSApp.mainMenu;
    [mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    [mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    
// Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"MSControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MemorySaccade: %@",
                                                                    self.settingsController.settingsFileName];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                               object:self.controlPanel];

    signalController = [[MSSignalController alloc] init];
    [self.dataDoc addObserver:signalController];
    
    spikeController = [[MSSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[MSEyeXYController alloc] init];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[MSSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
    xtController = [[MSXTController alloc] init];
    [self.dataDoc addObserver:xtController];

    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:MSEvents count:(sizeof(MSEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [MSUtilities postFileEvents];

    longValue = 0;
    [task.self.dataDoc putEvent:@"reset" withData:&longValue];
    

// Set up the data collector to handle our data types

    [self.dataController assignSampleData:eyeRXDataAssignment];
    [self.dataController assignSampleData:eyeRYDataAssignment];
    [self.dataController assignSampleData:eyeRPDataAssignment];
    [self.dataController assignSampleData:eyeLXDataAssignment];
    [self.dataController assignSampleData:eyeLYDataAssignment];
    [self.dataController assignSampleData:eyeLPDataAssignment];
    [self.dataController assignTimestampData:spike0Assignment];
    [self.dataController assignTimestampData:VBLDataAssignment];
    [self.dataController assignDigitalInputDevice:@"Synthetic"];
    [self.dataController assignDigitalOutputDevice:@"Synthetic"];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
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

- (void)awakeFromNib;
{
    if (actionsMenuItem == nil) {
        actionsMenuItem = [[NSMenuItem alloc] init]; 
        [actionsMenu setTitle:NSLocalizedString(@"Actions", @"Actions")];
        actionsMenuItem.submenu = actionsMenu;
        [actionsMenuItem setEnabled:YES];
    }
    if (settingsMenuItem == nil) {
        settingsMenuItem = [[NSMenuItem alloc] init]; 
        [settingsMenu setTitle:NSLocalizedString(@"Settings", @"Settings")];
        settingsMenuItem.submenu = settingsMenu;
        [settingsMenuItem setEnabled:YES];
    }
}

- (void)dataCollect:(NSTimer *)timer;
{
    long spikeIndex, spikes;
    short *spikePtr;
    TimestampData spikeData;
    NSData *data;
    NSPoint newEyeDeg;
    float eyeFilter = [[NSUserDefaults standardUserDefaults] floatForKey:@"MSEyeFilter"];
    
    if ((data = [self.dataController dataOfType:@"eyeLXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeLYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        newEyeDeg = [task.eyeCalibrator degPointFromUnitPoint:currentEyesUnits[kLeftEye] forEye:kLeftEye];
        self.currentEyesDeg[kLeftEye].x = newEyeDeg.x * eyeFilter + self.currentEyesDeg[kLeftEye].x * (1 - eyeFilter);
        self.currentEyesDeg[kLeftEye].y = newEyeDeg.y * eyeFilter + self.currentEyesDeg[kLeftEye].y * (1 - eyeFilter);
    }
    if ((data = [self.dataController dataOfType:@"eyeLPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"eyeRXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeRYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        newEyeDeg = [task.eyeCalibrator degPointFromUnitPoint:currentEyesUnits[kRightEye] forEye:kRightEye];
        self.currentEyesDeg[kRightEye].x = newEyeDeg.x * eyeFilter + self.currentEyesDeg[kRightEye].x * (1 - eyeFilter);
        self.currentEyesDeg[kRightEye].y = newEyeDeg.y * eyeFilter + self.currentEyesDeg[kRightEye].y * (1 - eyeFilter);
    }
    if ((data = [self.dataController dataOfType:@"eyeRPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"VBLData"]) != nil) {
        [self.dataDoc putEvent:@"VBLData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    //if ((data = [self.dataController dataOfType:@"spikeData"]) != nil) {
    //    [self.dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
    //}
    if ((data = [self.dataController dataOfType:@"spike0"]) != nil) {
        spikeData.channel = 0;
        spikes = data.length / sizeof(short);
        spikePtr = (short *)data.bytes;
        for (spikeIndex = 0; spikeIndex < spikes; spikeIndex++) {
            spikeData.time = *spikePtr++;
            [self.dataDoc putEvent:@"spike" withData:(Ptr)&spikeData];
            [self.dataDoc putEvent:@"spike0" withData:(Ptr)&spikeData.time];
        }
    }

}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    
    [matlabController deactivate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:signalController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc removeObserver:xtController];
    [self.dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
     
    [NSApp.mainMenu removeItem:settingsMenuItem];
    [NSApp.mainMenu removeItem:actionsMenuItem];

// Release all the display windows

    [signalController close];
    signalController = nil;
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [xtController close];
    xtController = nil;
    [self.controlPanel.window saveFrameUsingName:@"MSControlPanel"];
    [self.controlPanel.window close];


    // Must force stimuli to unbind the settings before we extract settings

    [self.stimuli unbindAll];
    self.stimuli = nil;
    [self.settingsController extractSettings];
     self.active = NO;
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"MSControlPanel"];
    self.controlPanel = nil;
    self.settingsController = nil;
}

- (void)doControls:(NSNotification *)notification;
{
    if ([notification.name isEqualToString:LLTaskModeButtonKey]) {
        [self doRunStop:self];
    }
    else if ([notification.name isEqualToString:LLJuiceButtonKey]) {
        [self doJuice:self];
    }
    if ([notification.name isEqualToString:LLResetButtonKey]) {
        [self doReset:self];
    }
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doGoalSettings:(id)sender;
{
    [self.stimuli doGoalSettings];
}

- (IBAction)doJuice:(id)sender;
{
    long juiceMS;
    NSSound *juiceSound;
    IMP imp;
    SEL selector = NSSelectorFromString(@"juiceMS");
    SEL juiceOffSelector = NSSelectorFromString(@"doJuiceOff");

    if ([sender respondsToSelector:selector]) {                   // was this initiated by endTrial?
        imp = [sender methodForSelector:selector];
        NSNumber *(*func)(id, SEL) = (void *)imp;
        juiceMS = [func(sender, selector) floatValue];
    }
    else {                                                                  // otherwise it's keyboard or mouse driven
        juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSRewardMSKey];    // use valid hit size
    }
    [task.self.dataController digitalOutputBitsOff:kRewardBit];
    [scheduler schedule:juiceOffSelector toTarget:self withObject:nil delayMS:juiceMS];
    if (juiceMS > 0) {
        if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
        juiceSound = [NSSound soundNamed:@"Correct"];
        if (juiceSound.playing) {   // won't play again if it's still playing
            [juiceSound stop];
        }
        [juiceSound play];            // play juice sound
        }
    }
}

- (void)doJuiceOff;
{
    [task.self.dataController digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    [MSUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.stimuli unbindAll];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    [self.stimuli bindAll];
    self.controlPanel.window.title = [NSString stringWithFormat:@"MemorySaccade: %@",
                                                                (self.settingsController).settingsFileName];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    long keyHit;
    
    if (theEvent.type == NSEventTypeKeyDown) {
        keyHit = theEvent.keyCode;
        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
            keyCode = keyHit;
            return YES;
        }
    }
    return NO;
}

- (BOOL)handlesEvents;
{
    return ![[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey];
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
    self.settingsController = [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"MS"];

// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    digitalOut = [[MSDigitalOut alloc] init];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"MemorySaccade" owner:self
                                                  topLevelObjects:&theArray];
    topLevelObjects = theArray;

// Initialize other task objects

    scheduler = [[LLScheduleController alloc] init];
    self.stateSystem = [[MSStateSystem alloc] init];

    //matlabController = [[MSMatlabController alloc] initWithMatFile:@"MSMatlab"
     //                       subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:MSSubjectNumberKey]];
    
    long subjN = rand();

    matlabController = [[MSMatlabController alloc] initWithMatFile:@"MSMatlab" subjectNumber:subjN];
    
// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"MSControlPanel";
    [self.controlPanel.window setFrameUsingName:@"MSControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"MemorySaccade", @"MemorySaccade")];

// initilize arg for randUnitInterval()
    srand((unsigned int)time(nil));
}

- (long)mode;
{
    return self.taskStatus.mode;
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
    if ([key isEqualTo:kMSPosition0DegKey]) {
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
    else if ([key isEqualTo:kMSNumPositionsKey]) {
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
    else if ([key isEqualTo:kMSEccentricityDegKey]) {
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
    else if ([key isEqualTo:kMSRepsPerPositionKey]) {
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
    else if ([key isEqualTo:kMSVisualRepsPerPositionKey]) {
        [self.dataDoc putEvent:@"taskSetting" withData:(Ptr)[MSUtilities getTaskSetting]];
        [MSUtilities requestReset];
    }
    //else if ([key isEqualTo:MSSubjectNumberKey]) {
    //    longValue = [defaults integerForKey:MSSubjectNumberKey];
    //    if (lastSubjectNumber != longValue) {           // called twice for each change if we don't stop it.
   //         lastSubjectNumber = longValue;
   //         [[task dataDoc] putEvent:@"subjectNumber" withData:&longValue];
   //     }
   // }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1024;
    displayMode.heightPix = 768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 100;
    return displayMode;
}

- (void)setMode:(long)newMode;
{
    self.taskStatus.mode = newMode;
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:MSTaskStatusKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:MSTaskStatusKey];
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
