//
// Fixate.m
// Fixate
//
// Copyright 2004-2026 All rights reserved.
//

#import "Fixate.h"
#import "FT.h"
#import <Lablib/LLEyeXYController.h>
#import "FTSummaryController.h"

EventDefinition FTEvents[] = {    
    {"taskMode",    sizeof(long),   {"long"}},
    {"reset",       sizeof(long),   {"long"}},
};

LLTaskPlugIn    *task = nil;

@implementation Fixate
{
    LLEyeXYController *eyeXYController;
}

- (void)activate;
{
    [super activate];
    self.stimuli = [[FTStimuli alloc] init];
    [self.stimuli erase];
    // Make sure that the task status is in the right state
    self.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"FTControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Fixate: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:FTEvents count:(sizeof(FTEvents) / sizeof(EventDefinition))];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[FTSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    self.active = YES;
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
}

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

    [eyeXYController deactivate];        // requires special method
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window close];
    [self.stimuli.fixSpot unbindValues];
    self.stimuli = nil;
    [self.controlPanel.window saveFrameUsingName:@"FTControlPanel"];
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    self.controlPanel = nil;
}

- (IBAction)doFixSettings:(id)sender;
{
    [[self.stimuli fixSpot] runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    long resetType = 0;
    
    [self.dataDoc putEvent:@"reset" withData:&resetType];
}

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.fixSpot unbindValues];
    [self.settingsController selectSettings];
    [self.stimuli.fixSpot bindValuesToKeysWithPrefix:@"FT"];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"FT"])) {
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimController, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    task = self;
    [self registerDefaults];
    
    // Set up the task mode object.  We need to do this before loading the nib,
    // because some items in the nib are bound to the task mode. We also need
    // to set the mode, because the value in defaults will be the last entry made
    // which is typically kTaskEnding.
    self.taskStatus = [[LLTaskStatus alloc] init];
    self.mode = kTaskIdle;
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"Fixate" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
    // The LLRewardCompute needs us to maintain two variables related to fixation time.  We do that by observing
    // the on variable we use
    [[NSUserDefaultsController sharedUserDefaultsController]
                addObserver:self forKeyPath:[NSString stringWithFormat:@"values.%@", kFTFixateMSKey]
                options:NSKeyValueObservingOptionNew context:nil];

    // Initialize other task objects
    self.stateSystem = [[FTStateSystem alloc] init];

    // Set up control panel and observer for control panel
    task.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"FTControlPanel";
    [self.controlPanel.window setFrameUsingName:@"FTControlPanel"];
    self.controlPanel.window.title = NSLocalizedString(@"Fixate", @"Fixate");
}

// The only thing we're observing is our fix time.  We need to distribute changes when they occur so the
// LLRewardCompute will have them

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    long fixTimeMS = [task.defaults integerForKey:kFTFixateMSKey];
    [task.defaults setInteger:fixTimeMS forKey:kFTPreStimMinMSKey];
    [task.defaults setInteger:fixTimeMS forKey:kFTPreStimMaxMSKey];
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        if (self.taskStatus.dataFileOpen) {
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
