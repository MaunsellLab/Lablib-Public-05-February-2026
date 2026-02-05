//
// ARFMap.m
// ARFMap
//
// Copyright 2004-2025. All rights reserved.
//

#import "ARF.h"
#import "ARFMap.h"
#import "ARFSummaryController.h"
#import "ARFXTController.h"
#import "ARFUtilities.h"
#import <Lablib/LLEyeXYController.h>
//#import <LablibITC18/LLITC18PulseTrainDevice.h>

NSString *ARFAcquireMSKey = @"ARFAcquireMS";
NSString *ARFDoFixateKey = @"ARFDoFixate";
NSString *ARFDoSoundsKey = @"ARFDoSounds";
NSString *ARFDoARFMapKey = @"ARFDoARFMap";
NSString *ARFFixateJitterPCKey = @"ARFFixateJitterPC";
NSString *ARFFixateMSKey = @"ARFFixateMS";
NSString *ARFFixForeColorKey = @"ARFFixForeColor";
NSString *ARFFixBackColorKey = @"ARFFixBackColor";
NSString *ARFFixWindowWidthDegKey = @"ARFFixWindowWidthDeg";
NSString *ARFIntertrialMSKey = @"ARFIntertrialMS";
NSString *ARFRewardMSKey = @"ARFRewardMS";
NSString *ARFTaskModeKey = @"ARFTaskMode";
NSString *ARFToneDurationMSKey = @"ARFToneDurationMS";
NSString *ARFSubjectNumberKey = @"ARFSubjectNumber";
NSString *ARFBlockLimitKey = @"ARFBlockLimit";
NSString *ARFToneIntensityKey = @"ARFToneIntensity";
NSString *ARFNoRepsKey = @"ARFNoReps";
NSString *ARFNoRepsLaserKey = @"ARFNoRepsLaser";
NSString *ARFNoRepsToneLaserKey = @"ARFNoRepsToneLaser";
NSString *ARFToneDelayMSKey = @"ARFToneDelayMS";

NSString *keyPaths[] = {@"values.ARFToneDurationMS",
                        nil};

LLDataDef taskSettingDef[] = {
    {@"long",	@"toneDurationMS", 1, offsetof(TaskSetting, toneDurationMS)},
    {@"long",	@"intertrialMS", 1, offsetof(TaskSetting, intertrialMS)},
    {@"long",	@"acquireMS", 1, offsetof(TaskSetting, acquireMS)},
    {@"long",	@"fixateMS", 1, offsetof(TaskSetting, fixateMS)},
    {@"long",	@"fixateJitterPC", 1, offsetof(TaskSetting, fixateJitterPC)},
    {@"float",	@"fixWinWidthDeg", 1, offsetof(TaskSetting, fixWinWidthDeg)},
         {nil}};

LLDataDef blockStatusDef[] = {
    {@"long",   @"noReps", 1, offsetof(BlockStatus, noReps)},
    {@"long",   @"noLaserReps", 1, offsetof(BlockStatus, noLaserReps)},
    {@"long",   @"noToneLaserReps", 1, offsetof(BlockStatus, noToneLaserReps)},
    {@"long",	@"toneRepsRemaining", 1, offsetof(BlockStatus, toneRepsRemaining)},
    {@"long",	@"laserRepsRemaining", 1, offsetof(BlockStatus, laserRepsRemaining)},
    {@"long",	@"toneLaserRepsRemaining", 1, offsetof(BlockStatus, toneLaserRepsRemaining)},
    {@"long",	@"repsDone", 1, offsetof(BlockStatus, repsDone)},
    {@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

LLDataDef pulseTrainDataDef[] = {
    {@"long",    @"pulseType", 1, offsetof(PulseTrainData, pulseType)},
    {@"float",   @"amplitude", 1, offsetof(PulseTrainData, amplitude)},
    {@"long",    @"DAChannel", 1, offsetof(PulseTrainData, DAChannel)},
    {@"boolean", @"doPulseMarkers", 1, offsetof(PulseTrainData, doPulseMarkers)},
    {@"boolean", @"doGate", 1, offsetof(PulseTrainData, doGate)},
    {@"long",    @"durationMS", 1, offsetof(PulseTrainData, durationMS)},
    {@"float",   @"frequencyHZ", 1, offsetof(PulseTrainData, frequencyHZ)},
    {@"float",   @"fullRangeV", 1, offsetof(PulseTrainData, fullRangeV)},
    {@"long",    @"gateBit", 1, offsetof(PulseTrainData, gateBit)},
    {@"long",    @"gatePorchMS", 1, offsetof(PulseTrainData, gatePorchMS)},
    {@"boolean", @"pulseBiphasic", 1, offsetof(PulseTrainData, pulseBiphasic)},
    {@"long",    @"pulseMarkerBit", 1, offsetof(PulseTrainData, pulseMarkerBit)},
    {@"long",    @"pulseWidthUS", 1, offsetof(PulseTrainData, pulseWidthUS)},
    {@"float",   @"UAPerV", 1, offsetof(PulseTrainData, UAPerV)},
    {nil}};

LLDataDef trialDescDef[] = {
    {@"long",       @"toneDuration", 1, offsetof(TrialDesc, toneDuration)},
    {@"long",       @"toneIntensity", 1, offsetof(TrialDesc, toneIntensity)},
    {@"long",       @"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
    
    {@"boolean",    @"stimTrial", 1, offsetof(TrialDesc, stimTrial)},
    {@"boolean",    @"toneTrial", 1, offsetof(TrialDesc, toneTrial)},
    {@"float",      @"laserPowerMW", 1, offsetof(TrialDesc, laserPowerMW)},
    {@"long",       @"toneDelayMS", 1, offsetof(TrialDesc, toneDelayMS)},
    
    //{@"boolean",    @"redoingError", 1, offsetof(TrialDesc, redoingError)},
    //{@"boolean",    @"redoingIncomplete", 1, offsetof(TrialDesc, redoingIncomplete)},
    {nil}};

LLScheduleController	*scheduler = nil;

DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};	
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};	
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};	
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};	
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};	
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};	
DataAssignment spike0Assignment =   {@"spike0",     @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};

EventDefinition ARFEvents[] = {
    // recorded at start of file, these need to be announced using [ARFUtilities postFileEvents]
    {@"taskSetting",        sizeof(TaskSetting),    {@"struct", @"taskSetting", 1, 0, sizeof(TaskSetting), taskSettingDef}},
    {@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {@"subjectNumber",      sizeof(long),			{@"long"}}, // not being used
    
    // declared at start of each trial
    {@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {@"pulseTrainData",     sizeof(PulseTrainData), {@"struct", @"pulseTrainData", 1, 0, sizeof(PulseTrainData), pulseTrainDataDef}},
   
    // marking the specific events in each trial
    {@"toneOn",             0,                      {@"no data"}},
    {@"laserOn",            0,                      {@"no data"}},
    {@"laserAloneOn",       0,                      {@"no data"}},
    {@"toneAloneOn",        0,                      {@"no data"}},
    {@"toneLaserOn",        0,                      {@"no data"}},
    {@"juiceOn",			0,						{@"no data"}},
    {@"stimulusOnTime",		0,						{@"no data"}},
	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}},
    };

BlockStatus             blockStatus = {};
ARFDigitalOut            *digitalOut = nil;
short                   keyCode = -1;
BOOL                    resetFlag;
ARFStimuli               *stimuli = nil;
LLTaskPlugIn	         *task = nil;
long                    trialCounter;
long                    subjN;
//LLITC18PulseTrainDevice *stimTrainDevice;             // Device for laser stimulation
LLPulseTrainDevice *stimTrainDevice;             // Device for laser stimulation

@implementation ARFMap
{
    LLEyeXYController           *eyeXYController;
}

+ (NSInteger)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{
    long index, longValue;
	NSMenu *mainMenu;

    if (self.active) {
        return;
    }
    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];
    
    // Insert Actions and Settings menus into menu bar
    mainMenu = NSApp.mainMenu;
    [mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    [mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    
    // Erase the stimulus display
    stimuli = [[ARFStimuli alloc] init];
    [stimuli erase];

    // laser stimulation
    stimTrainDevice = [[LLPulseTrainDevice alloc]
                       initWithDataDevice:[task.self.dataController deviceWithName:@"ITC-18 1"]];

   // Create on-line display windows
    
	[[self.controlPanel window] orderFront:self];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [task.dataDoc addObserver:eyeXYController];

    summaryController = [[ARFSummaryController alloc] initWithTask:self];
    [task.dataDoc addObserver:summaryController];
 
	xtController = [[ARFXTController alloc] init];
    [task.dataDoc addObserver:xtController];
    
    // Set up data events (after setting up windows to receive them)
    [task.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [task.dataDoc defineEvents:ARFEvents count:(sizeof(ARFEvents) / sizeof(EventDefinition))];
    // Set up to respond to changes to the values
    
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
                                                                     options:NSKeyValueObservingOptionNew context:nil];
    }
    [ARFUtilities postFileEvents];
    
    longValue = 0;
    [task.dataDoc putEvent:@"reset" withData:&longValue];

    // Set up the data collector to handle our data types
	[task.dataController assignSampleData:eyeRXDataAssignment];
	[task.dataController assignSampleData:eyeRYDataAssignment];
	[task.dataController assignSampleData:eyeRPDataAssignment];
	[task.dataController assignSampleData:eyeLXDataAssignment];
	[task.dataController assignSampleData:eyeLYDataAssignment];
	[task.dataController assignSampleData:eyeLPDataAssignment];
    [task.dataController assignTimestampData:spike0Assignment];
    [task.dataController assignTimestampData:VBLDataAssignment];
	[task.dataController assignDigitalInputDevice:@"Synthetic"];
	[task.dataController assignDigitalOutputDevice:@"Synthetic"];

    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kDataCollectPeriodS target:self selector:@selector(dataCollect:) userInfo:nil repeats:YES];

	[task.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
    
    [matlabController activate:self];
    [matlabController doDParams];
    [ARFUtilities updateBlockStatus];

	
	self.active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
    if (actionsMenuItem == nil) {
        actionsMenuItem = [[NSMenuItem alloc] init];
        [actionsMenu setTitle:NSLocalizedString(@"Actions", @"Actions")];
        [actionsMenuItem setSubmenu:actionsMenu];
        [actionsMenuItem setEnabled:YES];
    }
    if (settingsMenuItem == nil) {
        settingsMenuItem = [[NSMenuItem alloc] init];
        [settingsMenu setTitle:NSLocalizedString(@"Settings", @"Settings")];
        [settingsMenuItem setSubmenu:settingsMenu];
        [settingsMenuItem setEnabled:YES];
    }
}

- (void)dataCollect:(NSTimer *)timer;
{
	
    long spikeIndex, spikes;
    short *spikePtr;
    TimestampData spikeData;
    NSData *data;
    
	
	if ((data = [task.dataController dataOfType:@"eyeLXData"]) != nil) {
		[task.dataDoc putEvent:@"eyeLXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [task.dataController dataOfType:@"eyeLYData"]) != nil) {
		[task.dataDoc putEvent:@"eyeLYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		task.currentEyesDeg[kLeftEye] = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kLeftEye] forEye:kLeftEye];
	}
	if ((data = [task.dataController dataOfType:@"eyeLPData"]) != nil) {
		[task.dataDoc putEvent:@"eyeLPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [task.dataController dataOfType:@"eyeRXData"]) != nil) {
		[task.dataDoc putEvent:@"eyeRXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [task.dataController dataOfType:@"eyeRYData"]) != nil) {
		[task.dataDoc putEvent:@"eyeRYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		task.currentEyesDeg[kRightEye] = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kRightEye]
                                                                         forEye:kRightEye];
	}
	if ((data = [task.dataController dataOfType:@"eyeRPData"]) != nil) {
		[task.dataDoc putEvent:@"eyeRPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [task.dataController dataOfType:@"VBLData"]) != nil) {
		[task.dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
    //if ((data = [task.dataController dataOfType:@"spikeData"]) != nil) {
    //	[task.dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
    //}
    if ((data = [task.dataController dataOfType:@"spike0"]) != nil) {
        spikeData.channel = 0;
        spikes = [data length] / sizeof(short);
        spikePtr = (short *)[data bytes];
        for (spikeIndex = 0; spikeIndex < spikes; spikeIndex++) {
            spikeData.time = *spikePtr++;
            [task.dataDoc putEvent:@"spike" withData:(Ptr)&spikeData];
            [task.dataDoc putEvent:@"spike0" withData:(Ptr)&spikeData.time];
        }
        //NSLog(@"spike timeStamp %.0ld", spikeData.time);
    }
}

// Stop data collection and shut down the plug in
- (void)deactivate:(id)sender;
{
    long index;
    
	if (!self.active) {
		return;
	}
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
    }
    
    [task.dataController disableDevices];
    [self.stateSystem stop];
	[self.collectorTimer invalidate];
    [stimTrainDevice close];                        // note -- this closes the LLStimTrainDevice only, not its LLITC18DataDevice.
    [stimTrainDevice release];
    
    [matlabController deactivate];
    [task.dataDoc removeObserver:self.stateSystem];
    [task.dataDoc removeObserver:eyeXYController];
    [task.dataDoc removeObserver:summaryController];
    [task.dataDoc removeObserver:xtController];
	[task.dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [eyeXYController deactivate];		// requires special method
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[self.controlPanel window] close];

    // Must release the stimuli to unbind the settings before we extract settings
    [stimuli release];
    
    [task.settingsController extractSettings];
	self.active = NO;
}

- (void)dealloc;
{
    while ([self.stateSystem running]) {};		// wait for state system to stop, then release it
    
    [task.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
	
	[actionsMenuItem release];
    [matlabController release];
	[settingsMenuItem release];
	[scheduler release];
    [digitalOut release];
    self.laserCalibrator = nil;
    self.controlPanel = nil;
    [taskStatus release];
    [topLevelObjects release];
    task.settingsController = nil;

	//[[NSNotificationCenter defaultCenter] removeObserver:self];

	[super dealloc];
}

- (IBAction)doFixSettings:(id)sender;
{
	[[stimuli fixSpot] runSettingsDialog];
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFRewardMSKey];
	[task.dataController digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:Nil delayMS:juiceMS];
	if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (IBAction)doLaserCalibrator:(id)sender;
{
    [self.laserCalibrator doDialog];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", self.laserCalibrator.maximumMW];
}

- (void)doJuiceOff;
{
	[task.dataController digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    long resetType = 0;
    
	[task.dataDoc putEvent:@"reset" withData:&resetType];
    [ARFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    [stimuli release];
    [task.settingsController selectSettings];
    stimuli = [[ARFStimuli alloc] init];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    long keyHit;
    
    if ([theEvent type] == NSEventTypeKeyDown) {
        keyHit = [theEvent keyCode];
        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
            keyCode = keyHit;
            return YES;
        }
    }

    return NO;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    task = self;
    self.settingsController = [[[LLSettingsController alloc]
                                initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"ARF"]autorelease];
    
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults
    
    [NSValueTransformer setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
                                    forName:@"FactorToOctaveStepTransformer"];
	
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    taskStatus = [[LLTaskStatus alloc] init];
    digitalOut = [[ARFDigitalOut alloc] init];
	[taskStatus setMode:kTaskIdle];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"ARFMap" owner:self topLevelObjects:&topLevelObjects];
    [topLevelObjects retain];
	
    _laserCalibrator = [[LLLaserCalibrator alloc] init];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", self.laserCalibrator.maximumMW];
    
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	self.stateSystem = [[[ARFStateSystem alloc] init]autorelease];
    //matlabController = [[ARFMatlabController alloc] initWithMatFile:@"ARFMatlab"
    //                                                  subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:ARFSubjectNumberKey]];
    subjN = arc4random();
    matlabController = [[ARFMatlabController alloc] initWithMatFile:@"ARFMatlab" subjectNumber:subjN];
    
    
// Set up control panel and observer for control panel

	self.controlPanel = [[[LLControlPanel alloc] initWithTask:self]];
	[self.controlPanel setWindowFrameAutosaveName:@"ARFControlPanel"];
	[[self.controlPanel window] setFrameUsingName:@"ARFControlPanel"];
    [[self.controlPanel window] setTitle:NSLocalizedString(@"ARFMap", @"ARFMap")];

// initilize arg for randUnitInterval()
    srand((unsigned int)time(nil));
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"ARFMap";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
  // long longValue;
  // static long lastSubjectNumber = -1;
    
    key = [keyPath pathExtension];
    //if ([key isEqualTo:ARFToneDurationMSKey]) {
    //    longValue = [task.defaults integerForKey:ARFToneDurationMSKey];
    //    [[task task.dataDoc] putEvent:@"toneDurationMS" withData:&longValue];
    //    [task.dataDoc putEvent:@"taskSetting" withData:(Ptr)[ARFUtilities getTaskSetting]];
    //    [ARFUtilities requestReset];
    //}
    if ([key isEqualTo:ARFToneDurationMSKey]) {
        [task.dataDoc putEvent:@"taskSetting" withData:(Ptr)[ARFUtilities getTaskSetting]];
        [ARFUtilities requestReset];
    }
    if ([key isEqualTo:ARFToneIntensityKey]) {
        [task.dataDoc putEvent:@"taskSetting" withData:(Ptr)[ARFUtilities getTaskSetting]];
    }
    //else if ([key isEqualTo:ARFSubjectNumberKey]) {
    //    longValue = [task.defaults integerForKey:ARFSubjectNumberKey];
    //    if (lastSubjectNumber != longValue) {           // called twice for each change if we don't stop it.
    //        lastSubjectNumber = longValue;
    //        [[task task.dataDoc] putEvent:@"subjectNumber" withData:&longValue];
    //   }
   // }
}

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
	if ([taskStatus dataFileOpen] != state) {
		[taskStatus setDataFileOpen:state];
		if ([taskStatus dataFileOpen]) {
			[ARFUtilities postFileEvents];
			[self.controlPanel displayFileName:[[[task.dataDoc filePath] lastPathComponent] 
												stringByDeletingPathExtension]];
			[self.controlPanel setResetButtonEnabled:NO];
		}
		else {
			[self.controlPanel displayFileName:@""];
			[self.controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (ARFStimuli *)stimuli;
{
	return stimuli;
}
@end
