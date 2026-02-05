//
//  MicrostimRecord.m
//  MicrostimRecord
//
//  Copyright 2006. All rights reserved.
//

#import "MR.h"
#import "MicrostimRecord.h"
#import "MRITC18StimTrainDevice.h"
#import "MRSummaryController.h"
#import "MRBehaviorController.h"
#import "MRSpikeController.h"
#import "MRXTController.h"
#import "UtilityFunctions.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *MRAcquireMSKey = @"MRAcquireMS";
NSString *MRBlockLimitKey = @"MRBlockLimit";
NSString *MRBreakPunishMSKey = @"MRBreakPunishMS";
NSString *MRDoSoundsKey = @"MRDoSounds";
NSString *MRFixateKey = @"MRFixate";
NSString *MRFixateMSKey = @"MRFixateMS";
NSString *MRFixGraceMSKey = @"MRFixGraceMS";
NSString *MRFixJitterPCKey = @"MRFixJitterPC";
NSString *MRFixWindowWidthDegKey = @"MRFixWindowWidthDeg";
NSString *MRIntertrialMSKey = @"MRIntertrialMS";
NSString *MRRewardMSKey = @"MRRewardMS";
NSString *MRMinRewardMSKey = @"MRMinRewardMS";
NSString *MRTaskStatusKey = @"MRTaskStatus";

// Stimulus Parameters

NSString *MRStimDurationMSKey = @"MRStimDurationMS";
NSString *MRStimJitterPCKey = @"MRStimJitterPC";

// Visual Stimulus Parameters 

NSString *MRSpatialPhaseDegKey = @"MRSpatialPhaseDeg";
NSString *MRTemporalFreqHzKey = @"MRTemporalFreqHz";

// Electrical Stimulus Parameters

NSString *MRMinCurrentAmpUAKey = @"MRMinCurrentAmpUA";
NSString *MRMaxCurrentAmpUAKey = @"MRMaxCurrentAmpUA";
NSString *MRNumCurrentAmpKey = @"MRNumCurrentAmp";
NSString *MRMinElecPulsesKey = @"MRMinElecPulses";
NSString *MRMaxElecPulsesKey = @"MRMaxElecPulses";
NSString *MRNumElecPulsesKey = @"MRNumElecPulses";

NSString *MRElecDurationMSKey = @"MRElecDurationMS";
NSString *MRElecOffsetMSKey = @"MRElecOffsetMS";
NSString *MRUAPerVKey = @"MRUAPerV";

// Keys for change array

NSString *MRChangeKey = @"change";
NSString *MRValidRepsKey = @"validReps";
NSString *MRInvalidRepsKey = @"invalidReps";

NSString *keyPaths[] = {@"values.MRBlockLimit", @"values.MRMinCurrentAmpUA", @"values.MRMaxCurrentAmpUA", @"values.MRNumElecPulses",
					@"values.MRMinElecPulses", @"values.MRMaxElecPulses", @"values.MRNumCurrentAmp",
					@"values.MRStimDurationMS", 
					@"values.MRStimRepsPerBlock", @"values.MRFixateMS",
					nil};

LLScheduleController	*scheduler = nil;
MRStimuli				*stimuli = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef stimTrainDataStructDef[] = kLLStimTrainDataEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"numPulses", 1, offsetof(BlockStatus, numPulses)},
	{@"long",	@"numCurrents", 1, offsetof(BlockStatus, numCurrents)},
	{@"long",	@"stimDone", 1, offsetof(BlockStatus, stimDone)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{nil}};

LLDataDef stimDescDef[] = {
	{@"long",	@"index", 1, offsetof(StimDesc, index)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"stim0Type", 1, offsetof(StimDesc, stim0Type)},
	{@"short",	@"stim1Type", 1, offsetof(StimDesc, stim1Type)},
	{@"float",	@"contrast0PC", 1, offsetof(StimDesc, contrast0PC)},
	{@"float",	@"contrast1PC", 1, offsetof(StimDesc, contrast1PC)},
	{@"float",	@"direction0Deg", 1, offsetof(StimDesc, direction0Deg)},
	{@"float",	@"direction1Deg", 1, offsetof(StimDesc, direction1Deg)},
	{@"float",	@"orientationChangeDeg", 1, offsetof(StimDesc, orientationChangeDeg)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"long",	@"gaborDurationMS", 1, offsetof(TrialDesc, gaborDurationMS)},
	{@"long",	@"elecDurationMS", 1, offsetof(TrialDesc, elecDurationMS)},
	{@"long",	@"elecOffsetMS", 1, offsetof(TrialDesc, elecOffsetMS)},
	{@"long",	@"pulseIndex", 1, offsetof(TrialDesc, pulseIndex)},
	{@"float",	@"frequencyHz", 1, offsetof(TrialDesc, frequencyHz)},
	{@"long",	@"currentIndex", 1, offsetof(TrialDesc, currentIndex)},
	{@"float",	@"currentUA", 1, offsetof(TrialDesc, currentUA)},
	{nil}};

LLDataDef behaviorSettingDef[] = {
	{@"long",	@"blocks", 1, offsetof(BehaviorSetting, blocks)},
	{@"long",	@"intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
	{@"long",	@"acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
	{@"long",	@"fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
	{@"long",	@"fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
	{@"long",	@"fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
	{@"long",	@"responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
	{@"long",	@"tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
	{@"long",	@"minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
	{@"long",	@"breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
	{@"long",	@"rewardSchedule", 1, offsetof(BehaviorSetting, rewardSchedule)},
	{@"long",	@"rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
	{@"float",	@"fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
	{@"float",	@"respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
	{nil}};

LLDataDef stimSettingDef[] = {
	{@"long",	@"stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
	{@"long",	@"stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
	{@"long",	@"interStimMS", 1, offsetof(StimSetting, interStimMS)},
	{@"long",	@"interStimJitterPC", 1, offsetof(StimSetting, interStimJitterPC)},
	{@"long",	@"stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
	{@"float",	@"stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
	{@"long",	@"stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
	{@"long",	@"minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
	{@"long",	@"meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
	{@"long",	@"maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
	{@"float",	@"driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
	{@"float",	@"contrastPC", 1, offsetof(StimSetting, contrastPC)},
	{@"short",	@"numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
	{@"long",	@"changeScale", 1, offsetof(StimSetting, changeScale)},
	{@"long",	@"orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
	{@"float",	@"maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
	{@"float",	@"minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
	{@"long",	@"changeRemains", 1, offsetof(StimSetting, changeRemains)},
	{nil}};

DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition MREvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"behaviorSetting",	sizeof(BehaviorSetting),{@"struct", @"behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
	{@"stimSetting",		sizeof(StimSetting),	{@"struct", @"stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
// timing parameters
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"interstimMS",		sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"fixateMS",			sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},

// marking the course of each trial
	{@"fixGrace",			0,						{@"no data"}},
	{@"preStimuli",			0,						{@"no data"}},
	{@"electStim",			sizeof(StimTrainData),	{@"struct", @"stimTrainData", 1, 0, sizeof(Gabor), stimTrainDataStructDef}},
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gaborOnTime",		0,						{@"no data"}},
	{@"gaborOffTime",		0,						{@"no data"}},
	{@"elecOnTime",			0,						{@"no data"}},
	{@"elecOffTime",		0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
//	{@"myTrialEnd",			sizeof(long),			{@"long"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

BOOL			brokeDuringStim;
LLTaskPlugIn	*task = nil;


@implementation MicrostimRecord

+ (int)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	long longValue;
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	stimTrainDevice = [[MRITC18StimTrainDevice alloc] initUsingDataDeviceController:dataController];
	trialBlock = [[LLTrialBlock alloc] init];
	[trialBlock setTriesCount:1];
	
// Create on-line display windows

	[[controlPanel window] orderFront:self];
  
    eyeXYController = [[MREyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[MRSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[MRXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:MREvents count:(sizeof(MREvents) / sizeof(EventDefinition))];
	announceEvents();
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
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
	
	if ((data = [dataController dataOfType:@"eyeXData"]) != nil) {
		[dataDoc putEvent:@"eyeXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeYData"]) != nil) {
		[dataDoc putEvent:@"eyeYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyeUnits.y = *(short *)([data bytes] + [data length] - sizeof(short));
		currentEyeDeg = [eyeCalibrator degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [dataController dataOfType:@"VBLData"]) != nil) {
		[dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"spikeData"]) != nil) {
		[dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
}
	
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
	if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
	[trialBlock release];
	[stimTrainDevice release];

	active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:stateSystem];
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[controlPanel release];
	[taskStatus dealloc];
	[super dealloc];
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

- (IBAction)doFixSettings:(id)sender;
{
	[stimuli doFixSettings];
}

- (IBAction)doGabor0Settings:(id)sender;
{
	[stimuli doGabor0Settings];
}

- (IBAction)doGabor1Settings:(id)sender;
{
	[stimuli doGabor1Settings];
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:MRRewardMSKey];
	}

// For invalid trials, apply invalid multiplier

	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:MRDoSoundsKey]) {
		juiceSound = [NSSound soundNamed:@"Correct"];
		if ([juiceSound isPlaying]) {   // won't play again if it's still playing
			[juiceSound stop];
		}
		[juiceSound play];			// play juice sound
	}
}

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    requestReset();
}

- (IBAction)doRFMap:(id)sender;
{
	[host performSelector:@selector(switchToTaskWithName:) withObject:@"RFMap"];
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
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	NSBundle *ourBundle;
	
	extern long argRand;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	ourBundle = [NSBundle bundleForClass:[self class]];
	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];

	[NSValueTransformer 
			setValueTransformer:[[[MRRoundToStimCycle alloc] init] autorelease]
			forName:@"RoundToStimCycle"];


// Set up to respond to changes to the values

	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
				options:NSKeyValueObservingOptionNew context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[MRStimuli alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"MicrostimRecord" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[MRStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"MRControlPanel"];
	[[controlPanel window] setFrameUsingName:@"MRControlPanel"];
	[[controlPanel window] setTitle:@"MicrostimRecord"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// initilize arg for randUnitInterval()
	srand(time(nil));
	argRand = -1 * abs(rand());
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"MicrostimRecord";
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

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:MRStimDurationMSKey]) {
		longValue = [defaults integerForKey:MRStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:MRMinCurrentAmpUAKey] || [key isEqualTo:MRMaxCurrentAmpUAKey] ||
			 [key isEqualTo:MRNumElecPulsesKey]|| [key isEqualTo:MRMinElecPulsesKey] ||
			 [key isEqualTo:MRMaxElecPulsesKey]|| [key isEqualTo:MRNumCurrentAmpKey]) {
		requestReset();
	}
	else if ([key isEqualTo:MRFixateMSKey]) {
		longValue = [defaults integerForKey:MRFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;
	displayMode.heightPix = 768;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 75;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:MRTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:MRTaskStatusKey];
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

- (MRStimuli *)stimuli;
{
	return stimuli;
}

@end
