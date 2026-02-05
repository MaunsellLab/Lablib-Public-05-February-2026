//
//  SpatialRFMap.m
//  SpatialRFMap
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2004. All rights reserved.
//

#import "SRFM.h"
#import "SpatialRFMap.h"
#import "Utilities.h"

// Behavior settings
NSString *SRFMBlocksNumKey = @"SRFMBlocksNum";
NSString *SRFMAcquireMSKey = @"SRFMAcquireMS";
NSString *SRFMDoFixateKey = @"SRFMDoFixate";
NSString *SRFMDoSoundsKey = @"SRFMDoSounds";
NSString *SRFMFixateMSKey = @"SRFMFixateMS";
NSString *SRFMFixateJitterPCKey = @"SRFMFixateJitterPC";

NSString *SRFMFixSpotColorKey = @"SRFMFixSpotColor";
NSString *SRFMFixWindowWidthDegKey = @"SRFMFixWindowWidthDeg";
NSString *SRFMIntertrialMSKey = @"SRFMIntertrialMS";
NSString *SRFMRewardMSKey = @"SRFMRewardMS";
NSString *SRFMTaskStatusKey = @"SRFMTaskStatus";

// Stimulus settings
NSString *SRFMStimTypeKey = @"SRFMStimType";
NSString *SRFMTaskTypeKey = @"SRFMTaskType";
NSString *SRFMPreIntervalMSKey = @"SRFMPreIntervalMS";
NSString *SRFMStimDurMSKey = @"SRFMStimDurMS";
NSString *SRFMInterIntervalMSKey = @"SRFMInterIntervalMS";
NSString *SRFMAzimuthRFDegKey = @"SRFMAzimuthRFDeg";
NSString *SRFMElevationRFDegKey = @"SRFMElevationRFDeg";
NSString *SRFMDirectionDegKey = @"SRFMDirectionDeg";
NSString *SRFMDotsDirectionDegKey = @"SRFMDotsDirectionDeg";
NSString *SRFMDotsSpeedDPSKey = @"SRFMDotsSpeedDPS";
NSString *SRFMGaborSigmaDegKey = @"SRFMGaborSigmaDeg";
NSString *SRFMGaborRadiusDegKey = @"SRFMGaborRadiusDeg";
NSString *SRFMGaborDirectionDegKey = @"SRFMGaborDirectionDeg";
NSString *SRFMGaborSpatialFreqCPDKey = @"SRFMGaborSpatialFreqCPD";
NSString *SRFMGaborTemporalFreqHzKey = @"SRFMGaborTemporalFreqHz";
NSString *SRFMNumOfDirKey = @"SRFMNumOfDir";
NSString *SRFMDirMinDegKey = @"SRFMDirMinDeg";
NSString *SRFMDirMaxDegKey = @"SRFMDirMaxDeg";
NSString *SRFMNumOfSpeedsKey = @"SRFMNumOfSpeeds";
NSString *SRFMSpeedMaxDPSKey = @"SRFMSpeedMaxDPS";
NSString *SRFMSpeedMinDPSKey = @"SRFMSpeedMinDPS";
NSString *SRFMNumOfSpatialFreqKey = @"SRFMNumOfSpatialFreq";
NSString *SRFMSpatialFreqMinKey = @"SRFMSpatialFreqMin";
NSString *SRFMSpatialFreqMaxKey = @"SRFMSpatialFreqMax";
NSString *SRFMNumOfTempFreqKey = @"SRFMNumOfTempFreq";
NSString *SRFMTemporalFreqHzKey = @"SRFMTemporalFreqHz";
NSString *SRFMSpatialFreqCPDKey = @"SRFMSpatialFreqCPD";
NSString *SRFMTempFreqMinKey = @"SRFMTempFreqMin";
NSString *SRFMTempFreqMaxKey = @"SRFMTempFreqMax";
NSString *SRFMNumOfPresentPRowKey = @"SRFMNumOfPresentPRow";
NSString *SRFMNumOfRowsKey = @"SRFMNumOfRows";
NSString *SRFMBetweenRowsKey = @"SRFMBetweenRows";
NSString *SRFMRangeDegKey = @"SRFMRangeDeg";
NSString *SRFMPresentationSeqKey = @"SRFMPresentationSeq";


LLScheduleController	*scheduler = nil;
SRFMStimuli				*stimuliSRFM = nil;

DataAssignment eyeDataAssignment[] = {{@"eyeData",	@"Synthetic", 0, 5.0},
									 {nil,			@"Synthetic", 1, 5.0}};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};

LLDataDef	SRFMStimParamsDef[]= {
{@"long",		@"stimIndex",		1, offsetof(SRFMStimParams, stimIndex)},
{@"double",		@"stimAzi",			1, offsetof(SRFMStimParams, stimAzi)},
{@"double",		@"stimEle",			1, offsetof(SRFMStimParams, stimEle)},
{@"double",		@"stimDirection",	1, offsetof(SRFMStimParams, stimDirection)},
{@"double",		@"stimSpeed",		1, offsetof(SRFMStimParams, stimSpeed)},
{@"double",		@"stimSF",			1, offsetof(SRFMStimParams, stimSF)},
{@"double",		@"stimTF",			1, offsetof(SRFMStimParams, stimTF)},
{@"long",		@"stimStateRows",	1, offsetof(SRFMStimParams, stimStateRows)},
{@"long",		@"stimStateEach",	1, offsetof(SRFMStimParams,	stimStateEach)},
{nil}
};

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef randomDotsStructDef[] = kLLRandomDotsEventDesc;

EventDefinition SRFMEvents[] = {
{@"taskMode", 			sizeof(long),			{@"long"}},
{@"blocksDone",			sizeof(long),			{@"long"}},
{@"blocksNum",			sizeof(long),			{@"long"}},
{@"stimType",			sizeof(long),			{@"long"}},
{@"taskType",			sizeof(long),			{@"long"}},
{@"preInterval",		sizeof(long),			{@"long"}},
{@"stimDur",			sizeof(long),			{@"long"}},
{@"interInterval",		sizeof(long),			{@"long"}},
{@"azimuthDeg",			sizeof(double),			{@"double"}},
{@"elevationDeg",		sizeof(double),			{@"double"}},
{@"dirParam",			0,						{@"no data"}},
{@"speedParam",			0,						{@"no data"}},
{@"tfParam",			0,						{@"no data"}},
{@"sfParam",			0,						{@"no data"}},
{@"srfParam",			0,						{@"no data"}},
{@"gaborOn",			sizeof(SRFMStimParams),	{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
{@"gaborOff",			sizeof(SRFMStimParams),	{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
{@"dotsOn",				sizeof(RandomDots),		{@"struct", @"randomDots", 1, 0, sizeof(RandomDots), randomDotsStructDef}},
{@"dotsOff",			sizeof(RandomDots),		{@"struct", @"randomDots", 1, 0, sizeof(RandomDots), randomDotsStructDef}},
{@"visualStimOn",		sizeof(SRFMStimParams),	{@"struct", @"stimParams", 1, 0, sizeof(SRFMStimParams), SRFMStimParamsDef}},
{@"prestim",			0,						{@"no data"}},
{@"reset",				0,						{@"no data"}},
};

BOOL                    initListFlag;
LLTaskPlugIn            *task = nil;
SRFMDigitalOut          *digitalOut = nil;
BOOL                    resetFlag;
SRFMStimListController	*stimlistcontrol;

@implementation SpatialRFMap

// Start the method that will collect data from the event buffer

+ (NSInteger)version;
{
    return kLLPluginVersion;
} 

- (void)activate;
{ 
	NSMenu *mainMenu = [NSApp mainMenu];
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Make sure that the task status is in the right state
    
    [taskStatus setMode:kTaskIdle];
    [taskStatus setDataFileOpen:NO];
	
// Clear the stimulus

	[stimuliSRFM erase];
	
// Create on-line display windows

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents count]];
	[dataDoc defineEvents:SRFMEvents count:(sizeof(SRFMEvents) / sizeof(EventDefinition))];

	[[controlPanel window] orderFront:self];

	spikeWindowController = [[SRFMSpikeController alloc] init];
	[dataDoc addObserver:spikeWindowController];

    eyeXYController = [[SRFMEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[SRFMSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[SRFMXTController alloc] init];
    [dataDoc addObserver:xtController];
	announceEvents();
	
	[dataController assignGroupedSampleData:eyeDataAssignment groupCount:2];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];

	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kSamplePeriodS target:self 
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];

	[dataDoc addObserver:stateSystem];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
	if (actionsMenuItem == nil) {
		actionsMenuItem = [[NSMenuItem alloc] init]; 
		[actionsMenu setTitle:@"Actions"];
		[actionsMenuItem setSubmenu:actionsMenu];
		[actionsMenuItem setEnabled:YES];
	}
	if (settingsMenuItem == nil) {
		settingsMenuItem = [[NSMenuItem alloc] init]; 
		[settingsMenu setTitle:@"Settings"];
		[settingsMenuItem setSubmenu:settingsMenu];
		[settingsMenuItem setEnabled:YES];
	}
}

- (void)dataCollect:(NSTimer *)timer;
{
	NSData *data;
	short *pEyeData;
	
	if ((data = [dataController dataOfType:@"eyeData"]) != nil) {
		[dataDoc putEvent:@"eyeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		pEyeData = (short *)([data bytes] + [data length] - 2 * sizeof(short));
		currentEyeDeg = [eyeCalibrator degPointFromUnitPoint:NSMakePoint(pEyeData[0], pEyeData[1])];
	}
	if ((data = [dataController dataOfType:@"VBLData"]) != nil) {
		[dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"spikeData"]) != nil) {
		[dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
}

- (void)deactivate:(id)sender;
{
	if (!active) {
		return;
	}
	
// Stop data collection

    [dataController setDataEnabled:NO];
    [stateSystem stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
	[dataDoc removeObserver:spikeWindowController];	
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

	[spikeWindowController close];
	[spikeWindowController release];
    [eyeXYController deactivate];		// requires special method
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
	
	active = NO;
}

- (void)dealloc;
{
    while ([stateSystem running]) {};		// wait for state system to stop, then release it
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	
	[scheduler release];
	[stimuliSRFM release];
	[digitalOut release];
	[controlPanel release];
	[taskStatus release];

	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

	[super dealloc];
}

- (IBAction)doFixSettings:(id)sender;
{
	[[stimuliSRFM fixSpot] runSettingsDialog];
}

- (IBAction)doDotsSettings:(id)sender;
{
	[[stimuliSRFM dots] runSettingsDialog];
}

- (IBAction)doGaborSettings:(id)sender;
{
	[[stimuliSRFM gabor] runSettingsDialog];
}

- (void)doControls:(NSNotification *)notification;
{
	if ([[notification name] isEqualToString:LLTaskModeButtonKey]) {
		[self doRunStop:self];
	}
	else if ([[notification name] isEqualToString:LLJuiceButtonKey]) {
		[self doJuice:self];
	}
	if ([[notification name] isEqualToString:LLResetButtonKey]) {
		[self doReset:self];
	}
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	NSLog(@"Juice");
	juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMRewardMSKey];
	[dataController digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:Nil delayMS:juiceMS];
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (void)doJuiceOff;
{
	[dataController digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
	[dataDoc putEvent:@"reset"];
}

- (IBAction)doRunStop:(id)sender;
{
	long newMode;
	
    switch ([taskStatus mode]) {
    case kTaskIdle:
		newMode = kTaskRunning;
        break;
    case kTaskRunning:
		newMode = kTaskStopping;
        break;
    case kTaskStopping:
    default:
		newMode = kTaskIdle;
        break;
    }
	[self setMode:newMode];
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[NSUserDefaults standardUserDefaults] registerDefaults:userDefaultsValuesDict];

// Set up to respond to changes to the behavior values


// Set up to respond to changes of the stimulus values

	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMTaskType"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMPreIntervalMS"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMStimDurMS"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMInterIntervalMS"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMAzimuthRFDeg"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMElevationRFDeg"
		options:NSKeyValueObservingOptionNew context:nil];
		
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMNumOfPresentPRow"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMNumOfRows"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMRangeDeg"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMBetweenRows"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMPresentationSeq"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMNumOfDir"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMDirMinDeg"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMDirMaxDeg"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMNumOfSpatialFreq"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMSpatialFreqMin"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMSpatialFreqMax"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMNumOfTempFreq"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMTempFreqMin"
		options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMTempFreqMax"
		options:NSKeyValueObservingOptionNew context:nil];

	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMBlocksNum"
																 options:NSKeyValueObservingOptionNew context:nil];

// Monitor stimulus changes
	
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMDotsSpeedDPS"
																 options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMDotsDirectionDeg"
																 options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMGaborDirectionDeg"
																 options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMGaborTemporalFreqHz"
																 options:NSKeyValueObservingOptionNew context:nil];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SRFMGaborSpatialFreqCPD"
																 options:NSKeyValueObservingOptionNew context:nil];


// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	[taskStatus setMode:kTaskIdle];
	stimuliSRFM = [[SRFMStimuli alloc] init];
	digitalOut = [[SRFMDigitalOut alloc] init];

// Load the items in the nib

	[[NSBundle bundleForClass:[self class]] loadNibNamed:@"SpatialRFMap" owner:self topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[SRFMStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"SRFMControlPanel"];
	[[controlPanel window] setFrameUsingName:@"SRFMControlPanel"];
	[[controlPanel window] setTitle:@"SRFMap"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"SRFMap";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	static BOOL		tested = NO;
	NSString	*key;
	id			newValue;
	long		longValue;
	double		doubleValue;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];

	if ([key isEqualTo:SRFMTaskTypeKey]) {
		longValue = [defaults integerForKey:SRFMTaskTypeKey];
		[dataDoc putEvent:@"taskType" withData:&longValue];
		if ([self mode] == kTaskRunning) {
			initListFlag = YES;
			resetFlag = YES;
		}
		else {
			[stimlistcontrol initVar];
			[[task dataDoc] putEvent:@"reset"];
		}
	}
	if ([key isEqualTo:SRFMStimTypeKey]) {
		longValue = [defaults integerForKey:SRFMStimTypeKey];
		[dataDoc putEvent:@"stimType" withData:&longValue];
		if ([self mode] == kTaskRunning) {
			initListFlag = YES;
			resetFlag = YES;
		}
		else {
			[stimlistcontrol initVar];
			[[task dataDoc] putEvent:@"reset"];
		}
	}
	
	else if ([key isEqualTo:SRFMPreIntervalMSKey]) {
		longValue = [defaults integerForKey:SRFMPreIntervalMSKey];
		[dataDoc putEvent:@"preInterval" withData:&longValue];
	}
	else if ([key isEqualTo:SRFMStimDurMSKey]) {
		longValue = [defaults integerForKey:SRFMStimDurMSKey];
		[dataDoc putEvent:@"stimDur" withData:&longValue];
	}
	else if ([key isEqualTo:SRFMInterIntervalMSKey]) {
		longValue = [defaults integerForKey:SRFMInterIntervalMSKey];
		[dataDoc putEvent:@"interInterval" withData:&longValue];
	}
	else if ([key isEqualTo:SRFMAzimuthRFDegKey]) {
		doubleValue = [defaults floatForKey:SRFMAzimuthRFDegKey];
		[dataDoc putEvent:@"azimuthDeg" withData:&doubleValue];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMElevationRFDegKey]) {
		doubleValue = [defaults floatForKey:SRFMElevationRFDegKey];
		[dataDoc putEvent:@"elevationDeg" withData:&doubleValue];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMNumOfPresentPRowKey]) {
		[dataDoc putEvent:@"srfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMNumOfRowsKey]) {
	}
	else if ([key isEqualTo:SRFMRangeDegKey]) {
		[dataDoc putEvent:@"srfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMBetweenRowsKey]) {
		[dataDoc putEvent:@"srfParam"];
		[self requestReset];
	}	
	else if ([key isEqualTo:SRFMNumOfDirKey] || [key isEqualTo:SRFMDirMinDegKey] ||
														[key isEqualTo:SRFMDirMaxDegKey]) {
		[dataDoc putEvent:@"dirParam"];
		[self requestReset];
	}		
	else if ([key isEqualTo:SRFMNumOfSpeedsKey] || [key isEqualTo:SRFMSpeedMaxDPSKey] ||
														[key isEqualTo:SRFMSpeedMinDPSKey]) {
		[dataDoc putEvent:@"speedParam"];
		[self requestReset];
	}		
	else if ([key isEqualTo:SRFMNumOfSpatialFreqKey] ||[key isEqualTo:SRFMSpatialFreqMinKey] ||
														[key isEqualTo:SRFMSpatialFreqMaxKey]) {
		[dataDoc putEvent:@"sfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMNumOfTempFreqKey]) {
		[dataDoc putEvent:@"tfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMTempFreqMinKey]) {
		[dataDoc putEvent:@"tfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMTempFreqMaxKey]) {
		[dataDoc putEvent:@"tfParam"];
		[self requestReset];
	}
	else if ([key isEqualTo:SRFMBlocksNumKey]) {
		longValue = [defaults integerForKey:SRFMBlocksNumKey];
		[dataDoc putEvent:@"blocksNum" withData:&longValue];
	}
	else if ([key isEqualTo:SRFMDotsSpeedDPSKey] || [key isEqualTo:SRFMDotsDirectionDegKey] || [key isEqualTo:SRFMGaborDirectionDegKey] ||
				[key isEqualTo:SRFMGaborTemporalFreqHzKey] || [key isEqualTo:SRFMGaborSpatialFreqCPDKey]) {
		[self requestReset];
	}
}

- (void)requestReset;
{
	if (!active) {
		return;
	}
	if ([self mode] == kTaskRunning) {
		resetFlag = YES;
	}
	else {
		[dataDoc putEvent:@"reset"];
	}
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:SRFMTaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[dataDoc putEvent:@"taskMode" withData:&newMode];
	switch ([taskStatus mode]) {
	case kTaskRunning:
	case kTaskStopping:
		[runStopMenuItem setKeyEquivalent:@"."];
		break;
	case kTaskIdle:
		[runStopMenuItem setKeyEquivalent:@"r"];
		break;
	default:
		break;
	}
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
	if ([taskStatus dataFileOpen] != state) {
		[taskStatus setDataFileOpen:state];
		if ([taskStatus dataFileOpen]) {
			announceEvents();
			[controlPanel displayFileName:[[[dataDoc filePath] lastPathComponent] 
												stringByDeletingPathExtension]];
			[controlPanel setResetButtonEnabled:NO];
		}
		else {
			[controlPanel displayFileName:@""];
			[controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (SRFMStimuli *)stimuliSRFM;
{
	return stimuliSRFM;
}


- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;					
	displayMode.heightPix = 768;								// don't care 
	displayMode.pixelBits = 32;								// don't care 
	displayMode.frameRateHz = 85;							// don't care 
	return displayMode;
}

@end
