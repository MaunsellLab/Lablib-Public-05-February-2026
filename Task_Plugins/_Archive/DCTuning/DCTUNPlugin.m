//
//  DCTUNPlugin.m
//  DCTuning
//
//  Copyright 2006. All rights reserved.
//

#import "DCTUN.h"
#import "DCTUNPlugin.h"
#import "DCTUNSummaryController.h"
#import "DCTUNSpikeController.h"
#import "DCTUNXTController.h"
#import "UtilityFunctions.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *DCTUNAcquireMSKey = @"DCTUNAcquireMS";
NSString *DCTUNBlockLimitKey = @"DCTUNBlockLimit";
NSString *DCTUNBreakPunishMSKey = @"DCTUNBreakPunishMS";
NSString *DCTUNDoSoundsKey = @"DCTUNDoSounds";
NSString *DCTUNFixateKey = @"DCTUNFixate";
NSString *DCTUNFixateMSKey = @"DCTUNFixateMS";
NSString *DCTUNFixGraceMSKey = @"DCTUNFixGraceMS";
NSString *DCTUNFixWindowWidthDegKey = @"DCTUNFixWindowWidthDeg";
NSString *DCTUNIntertrialMSKey = @"DCTUNIntertrialMS";
NSString *DCTUNNumInstructTrialsKey = @"DCTUNNumInstructTrials";
NSString *DCTUNPreStimMSKey = @"DCTUNPreStimMS";
NSString *DCTUNRespTimeMSKey = @"DCTUNRespTimeMS";
NSString *DCTUNRewardMSKey = @"DCTUNRewardMS";
NSString *DCTUNSpeedDPSKey = @"DCTUNSpeedDPS";
NSString *DCTUNTaskStatusKey = @"DCTUNTaskStatus";
NSString *DCTUNTooFastMSKey = @"DCTUNTooFastMS";

// Stimulus Parameters

NSString *DCTUNInterstimJitterPCKey = @"DCTUNInterstimJitterPC";
NSString *DCTUNInterstimMSKey = @"DCTUNInterstimMS";
NSString *DCTUNStimDurationMSKey = @"DCTUNStimDurationMS";
NSString *DCTUNStimJitterPCKey = @"DCTUNStimJitterPC";
NSString *DCTUNStimPerTrialKey = @"DCTUNStimPerTrial";

// Visual Stimulus Parameters 

NSString *DCTUNContrastPCKey = @"DCTUNContrastPC";
NSString *DCTUNEccentricityDegKey = @"DCTUNEccentricityDeg";
NSString *DCTUNPolarAngleDegKey = @"DCTUNPolarAngleDeg";
NSString *DCTUNKdlPhiDegKey = @"DCTUNKdlPhiDeg";
NSString *DCTUNKdlThetaDegKey = @"DCTUNKdlThetaDeg";
NSString *DCTUNDirectionDegKey = @"DCTUNDirectionDeg";
NSString *DCTUNRadiusDegKey = @"DCTUNRadiusDeg";
NSString *DCTUNSigmaDegKey = @"DCTUNSigmaDeg";
NSString *DCTUNSpatialFreqCPDKey = @"DCTUNSpatialFreqCPD";
NSString *DCTUNSpatialPhaseDegKey = @"DCTUNSpatialPhaseDeg";
NSString *DCTUNStimTypeIndexKey = @"DCTUNStimTypeIndex";
NSString *DCTUNTemporalFreqHzKey = @"DCTUNTemporalFreqHz";

NSString *DCTUNGaborModeKey = @"DCTUNGaborMode";

// DCTuning test parameters

NSString *DCTUNCircularKey = @"DCTUNCircular";
NSString *DCTUNStimNameKey = @"DCTUNStimName";
NSString *DCTUNStimValuesKey = @"DCTUNStimValues";
NSString *DCTUNTestValuesKey = @"DCTUNTestValues";
NSString *DCTUNTestNameKey = @"DCTUNTestName";
NSString *DCTUNTestSpacingTypeKey = @"DCTUNTestSpacingType";
NSString *DCTUNTestStepsKey = @"DCTUNTestSteps";
NSString *DCTUNMaxValueKey = @"DCTUNMaxValue";
NSString *DCTUNMinValueKey = @"DCTUNMinValue";


// Local keys

NSString *DCTUNSelectionIndexKey = @"selectionIndex";


NSString *keyPaths[] = {@"values.DCTUNBlockLimit", @"values.DCTUNRespTimeMS", 
					@"values.DCTUNStimDurationMS", @"values.DCTUNInterstimMS", @"values.DCTUNStimValues", 
					@"values.DCTUNStimTypeIndex", @"values.DCTUNStimPerTrial", @"values.DCTUNSpatialFreqCPD",
					@"values.DCTUNTemporalFreqHz", @"values.DCTUNDirectionDeg", @"values.DCTUNSigmaDeg",
					@"values.DCTUNRadiusDeg", @"values.DCTUNEccentricityDeg", @"values.DCTUNGaborMode",
					nil};

LLScheduleController	*scheduler = nil;
DCTUNStimuli				*stimuli = nil;

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef randomDotsStructDef[] = kLLRandomDotsEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef blockStatusDef[] = {
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{@"long",	@"stimDoneThisBlock", 1, offsetof(BlockStatus, stimDoneThisBlock)},
	{nil}};
LLDataDef testParamsDef[] = {
	{@"char",	@"stimTypeName", kMaxNameChar, offsetof(TestParams, stimTypeName)},
	{@"char",	@"testTypeName", kMaxNameChar, offsetof(TestParams, testTypeName)},
	{@"long",	@"stimTypeIndex", 1, offsetof(TestParams, stimTypeIndex)},
	{@"long",	@"testTypeIndex", 1, offsetof(TestParams, testTypeIndex)},
	{@"long",	@"spacingType", 1, offsetof(TestParams, spacingType)},
	{@"long",	@"steps", 1, offsetof(TestParams, steps)},
	{@"float",	@"maxValue", 1, offsetof(TestParams, maxValue)},
	{@"float",	@"minValue", 1, offsetof(TestParams, minValue)},
	{@"float",	@"values", kMaxSteps, offsetof(TestParams, values)},
	{nil}};
LLDataDef stimDescDef[] = {
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"stimTypeIndex", 1, offsetof(StimDesc, stimTypeIndex)},
	{@"long",	@"stimIndex", 1, offsetof(StimDesc, stimIndex)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimDesc, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimDesc, polarAngleDeg)},
	{@"float",	@"testValue", 1, offsetof(StimDesc, testValue)},
	{nil}};
LLDataDef trialDescDef[] = {
	{@"long",	@"stimPerTrial", 1, offsetof(TrialDesc, stimPerTrial)},
	{nil}};
	
DataAssignment eyeXDataAssignment = {@"eyeXData",	@"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",	@"Synthetic", 1, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition DCTUNEvents[] = {
// recorded at start of file
	{@"gabor",				sizeof(Gabor),			{@"struct", @"gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"randomDots",			sizeof(RandomDots),		{@"struct", @"randomDots", 1, 0, sizeof(RandomDots), randomDotsStructDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
	{@"testParams",			sizeof(TestParams),		{@"struct", @"testParams", 1, 0, sizeof(TestParams), testParamsDef}},
// timing parameters
	{@"preStimMS",			sizeof(long),			{@"long"}},
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"stimJitterPC",		sizeof(long),			{@"long"}},
	{@"interstimMS",		sizeof(long),			{@"long"}},
	{@"interstimJitterPC",	sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"stimRepsPerBlock",	sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
// marking the course of each trial
	{@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"stimOn",				0,						{@"no data"}},
	{@"stimOff",			0,						{@"no data"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

BlockStatus		blockStatus;
DCTUNDigitalOut	*digitalOut = nil;
long			stimDone[kMaxSteps] = {};
TestParams		testParams;
LLTaskPlugIn	*task = nil;


@implementation DCTUNPlugin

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
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	spikeController = [[DCTUNSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[DCTUNEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[DCTUNSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[DCTUNXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:DCTUNEvents count:(sizeof(DCTUNEvents) / sizeof(EventDefinition))];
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
	[stimController addObserver:self forKeyPath:DCTUNSelectionIndexKey 
		options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
	[testController addObserver:self forKeyPath:DCTUNSelectionIndexKey 
		options:(NSKeyValueObservingOptionNew | NSKeyValueObservingOptionOld) context:nil];
	[self loadTestParams];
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
    [dataDoc removeObserver:spikeController];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [spikeController close];
    [spikeController release];
    [eyeXYController deactivate];			// requires a special call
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
	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[stimController removeObserver:self forKeyPath:DCTUNSelectionIndexKey];
	[testController removeObserver:self forKeyPath:DCTUNSelectionIndexKey];
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:stateSystem];
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[digitalOut release];
	[controlPanel release];
	[taskStatus dealloc];
	[super dealloc];
}

// Take the number of steps and set the minimum and maximum test values to span a full 
// 360° range.  This is only valid for direction tuning tests

- (IBAction)do360DegTest:(id)sender;
{
	long steps;
	long testTypeIndex;
	NSArray *testArray;
	NSMutableDictionary *testDict;

	testTypeIndex = [testController selectionIndex];
	if (testParams.testTypeIndex == NSNotFound) {
		return;
	}
	testArray = [testController arrangedObjects];					// get the array of test values
	testDict = [NSMutableDictionary dictionaryWithDictionary:[testArray objectAtIndex:testTypeIndex]];							
																	// get the direction test values
	steps =  [[testDict objectForKey:DCTUNTestStepsKey] intValue];	// get number of steps
	[testDict setValue:[NSNumber numberWithFloat:0.0] forKey:DCTUNMinValueKey];	// set minimum (zero)
	[testDict setValue:[NSNumber numberWithFloat:(360.0 / steps * (steps - 1))] forKey:DCTUNMaxValueKey];
	[testDict setValue:[NSNumber numberWithInt:kLinearSpacing] forKey:DCTUNTestSpacingTypeKey];

	[testController setSelectsInsertedObjects:YES];
	[testController insertObject:testDict atArrangedObjectIndex:testTypeIndex + 1];
	[testController removeObjectAtArrangedObjectIndex:testTypeIndex];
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

- (IBAction)doCueSettings:(id)sender;
{
	[stimuli doCueSettings];
}

- (IBAction)doFixSettings:(id)sender;
{
	[stimuli doFixSettings];
}


/*
- (void)doDirectSetGabor;
{
	NSLog(@"testing an doDirectSetGabor!");
	[gabor directSetDirectionDeg:30.0];
	[gabor runSettingsDialog];
}
*/


- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [[task defaults] integerForKey:DCTUNRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:DCTUNDoSoundsKey]) {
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

- (IBAction)doStimSettings:(id)sender;
{
	[stimuli doStimSettings:[stimController selectionIndex]];
}




//- (LLGabor *)gabor;
//{
//	return gabor;
//}




// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	LLNumberNonMatchTransformer *transformer;
	NSString *transformerNames[] = {@"DirectionTestTransformer",
									@"SpeedTestTransformer",
									@"ContrastTestTransformer",
									};
enum {kDirectionTest = 0, kSpeedTest, kContrastTest, kTestTypes};
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	[LLSystemUtil registerDefaultsFromFilePath:
			[[NSBundle bundleForClass:[self class]] pathForResource:@"UserDefaults" ofType:@"plist"] defaults:defaults];

// Make the LLTransformers we need to control the dialog fields (via binding)

	for (index = 0; index < kTestTypes; index++) {
		transformer = [[[LLNumberMatchTransformer alloc] init] autorelease];
		[transformer addNumber:[NSNumber numberWithInt:index]];
		[NSValueTransformer setValueTransformer:transformer
					forName:transformerNames[index]];
	}
	transformer = [[[LLNumberNonMatchTransformer alloc] init] autorelease];
	[transformer addNumber:[NSNumber numberWithInt:kDirectionTest]];
	[NSValueTransformer setValueTransformer:transformer
				forName:@"NotDirectionTestTransformer"];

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
	stimuli = [[DCTUNStimuli alloc] init];
	digitalOut = [[DCTUNDigitalOut alloc] init];

// Load the items in the nib

	[NSBundle loadNibNamed:@"DCTuning" owner:self];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[DCTUNStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"DCTUNControlPanel"];
	[[controlPanel window] setFrameUsingName:@"DCTUNControlPanel"];
	[[controlPanel window] setTitle:@"DCTuning"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
}

- (void)loadTestParams;
{
	long index;
	double increment;
	NSString *stimTypeName, *testTypeName;
	NSArray *stimArray, *testArray;
	NSDictionary *stimDict, *testDict;

// Get the stimulus type index and name
	
	testParams.stimTypeIndex = [stimController selectionIndex];
	if (testParams.stimTypeIndex == NSNotFound) {
		return;
	}
	stimArray = [[task defaults] arrayForKey:DCTUNStimValuesKey];
	stimDict = [stimArray objectAtIndex:testParams.stimTypeIndex];
	stimTypeName = [stimDict objectForKey:DCTUNStimNameKey];
	[stimTypeName getCString:testParams.stimTypeName maxLength:kMaxNameChar encoding:NSUTF8StringEncoding];

// Get the rest of the test parameters

	testParams.testTypeIndex = [testController selectionIndex];
	if (testParams.testTypeIndex == NSNotFound) {
		return;
	}
//	testArray = [[task defaults] arrayForKey:DCTUNTestValuesKey];
	testArray = [stimDict objectForKey:DCTUNTestValuesKey];
	testDict = [testArray objectAtIndex:testParams.testTypeIndex];
	testTypeName = [testDict objectForKey:DCTUNTestNameKey];
	[testTypeName getCString:testParams.testTypeName maxLength:kMaxNameChar encoding:NSUTF8StringEncoding];
	testParams.steps =  [[testDict objectForKey:DCTUNTestStepsKey] intValue];
	testParams.maxValue =  [[testDict objectForKey:DCTUNMaxValueKey] floatValue];
	testParams.minValue =  [[testDict objectForKey:DCTUNMinValueKey] floatValue];
	testParams.spacingType =  [[testDict objectForKey:DCTUNTestSpacingTypeKey] intValue];
	switch (testParams.spacingType) {
	case kLogSpacing:
		increment = (log(testParams.maxValue) - log(testParams.minValue)) / (testParams.steps - 1);
		break;
	case kLinearSpacing:
	default:
		increment = (testParams.maxValue - testParams.minValue) / (testParams.steps - 1);
		break;
	}
	for (index = 0; index < testParams.steps; index++) {
		switch (testParams.spacingType) {
		case kLogSpacing:
			testParams.values[index] = exp(log(testParams.minValue) + index * increment);
			break;
		case kLinearSpacing:
		default:
			testParams.values[index] = testParams.minValue + index * increment;
			break;
		}
	}
	while (index < kMaxSteps) {
		testParams.values[index++] = 0.0;
	}
	[valuesString setStringValue:[self valuesString]];
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"DCTuning";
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
//	float floatValue;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualToString:@""]) {
		key = keyPath;
	}
	if ([key isEqualTo:DCTUNStimDurationMSKey]) {
		longValue = [defaults integerForKey:DCTUNStimDurationMSKey];
		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:DCTUNInterstimMSKey]) {
		longValue = [defaults integerForKey:DCTUNInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
		requestReset();
	}
	else if ([key isEqualTo:DCTUNStimPerTrialKey]) {
//		longValue = [defaults integerForKey:DCTUNTestValuesKey];
//		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
	else if ([key isEqualTo:DCTUNStimValuesKey] || [key isEqualTo:DCTUNSelectionIndexKey]) {
		NSLog(@"chosen!");
		[self loadTestParams];
		[[task dataDoc] putEvent:@"testParams" withData:&testParams];
		requestReset();
	}
	else if ([key isEqualTo:DCTUNEccentricityDegKey] || [key isEqualTo:DCTUNGaborModeKey]) {
		if ([[task defaults] integerForKey:DCTUNGaborModeKey] == kAuto) {
			updateGaborScaling();
			[stimuli doDirectSetGabor];
		}
		else if([[task defaults] integerForKey:DCTUNGaborModeKey] == 2) {
			[[task defaults] setFloat: 3.0 forKey: DCTUNSigmaDegKey];
			[[task defaults] setFloat: 0.125 forKey: DCTUNSpatialFreqCPDKey];
			[[task defaults] setFloat: 8.0 forKey: DCTUNTemporalFreqHzKey];
			if ([[task defaults] floatForKey:DCTUNRadiusDegKey]	== 15.0) {
				[[task defaults] setFloat: 14.0 forKey: DCTUNRadiusDegKey];
			}
			else {
				[[task defaults] setFloat: 15.0 forKey: DCTUNRadiusDegKey];
			}
			[stimuli doDirectSetGabor];
		}
	}
//	else if ([key isEqualTo:DCTUNTemporalFreqHzKey] || [key isEqualTo:DCTUNDirectionDegKey] 
//			|| [key isEqualTo:DCTUNSpatialFreqCPDKey] || [key isEqualTo:DCTUNRadiusDegKey]
//			|| [key isEqualTo:DCTUNSigmaDegKey]) {
//			NSLog(@"else if is in!");
//			floatValue = [[task defaults] floatForKey:DCTUNSpatialFreqCPDKey];
//				[stimuli doDirectSetGabor];
//	}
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
	[defaults setInteger:[taskStatus status] forKey:DCTUNTaskStatusKey];
	NSLog(@"DCTUN setting status to %d, now %d", newMode, [defaults integerForKey:DCTUNTaskStatusKey]);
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
		[defaults setInteger:[taskStatus status] forKey:DCTUNTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[stimuli doDirectSetGabor];		// to make sure to update Gabor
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

- (DCTUNStimuli *)stimuli;
{
	return stimuli;
}

// Return a string with all the values that will be tested

- (NSString *)valuesString;
{
	long index;
	NSMutableString *string = [NSMutableString string];
	
	for (index = 0; index < testParams.steps; index++) {
		[string appendString:[NSString stringWithFormat:@"%.*f",  
					[LLTextUtil precisionForValue:testParams.values[index] significantDigits:2], 
					testParams.values[index]]];
		if (index < testParams.steps - 1) {
			[string appendString:@", "];
		}
	}
	return string;
}


@end
