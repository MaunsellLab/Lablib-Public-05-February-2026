//
//  OrientationChange.m
//  OrientationChange
//
//  Copyright 2012 All rights reserved.
//

#import "OC.h"
#import "OrientationChange.h"
#import "OCSummaryController.h"
#import "OCBehaviorController.h"
#import "OCXTController.h"
#import "UtilityFunctions.h"

// Behavioral parameters

NSString *OCAcquireMSKey = @"OCAcquireMS";
NSString *OCBlockLimitKey = @"OCBlockLimit";
NSString *OCBreakPunishMSKey = @"OCBreakPunishMS";
NSString *OCChangeDirScaleKey = @"OCChangeDirScale";
NSString *OCChangeSFScaleKey = @"OCChangeSFScale";
NSString *OCCatchTrialPCKey = @"OCCatchTrialPC";
NSString *OCCueMSKey = @"OCCueMS";
NSString *OCCueInstructMSKey = @"OCCueInstructMS";
NSString *OCDoSoundsKey = @"OCDoSounds";
NSString *OCDriftAllowedDegKey = @"OCDriftAllowedDeg";
NSString *OCFixateKey = @"OCFixate";
NSString *OCFixateMSKey = @"OCFixateMS";
NSString *OCFixGraceMSKey = @"OCFixGraceMS";
NSString *OCFixJitterPCKey = @"OCFixJitterPC";
NSString *OCFixWindowWidthDegKey = @"OCFixWindowWidthDeg";
NSString *OCInstructionTrialsKey = @"OCInstructionTrials";
NSString *OCIntertrialMSKey = @"OCIntertrialMS";
NSString *OCInvalidRewardFactorKey = @"OCInvalidRewardFactor";
NSString *OCMinTargetMSKey = @"OCMinTargetMS";
NSString *OCMaxTargetMSKey = @"OCMaxTargetMS";
NSString *OCMeanTargetMSKey = @"OCMeanTargetMS";
NSString *OCNontargetContrastPCKey = @"OCNontargetContrastPC";
NSString *OCPrestimMSKey = @"OCPrestimMS";
NSString *OCRespSpotSizeDegKey = @"OCRespSpotSizeDeg";
NSString *OCRespTimeMSKey = @"OCRespTimeMS";
NSString *OCRespWindowWidthDegKey = @"OCRespWindowWidthDeg";
NSString *OCRewardMSKey = @"OCRewardMS";
NSString *OCRewardSplitPCKey = @"OCRewardSplitPC";
NSString *OCRewardTimeFactorKey = @"OCRewardTimeFactor";
NSString *OCRewardOrientationFactorKey = @"OCRewardOrientationFactor";
NSString *OCSaccadeTimeMSKey = @"OCSaccadeTimeMS";
NSString *OCStimRepsPerBlockKey = @"OCStimRepsPerBlock";
NSString *OCStimDistributionKey = @"OCStimDistribution";
NSString *OCTaskStatusKey = @"OCTaskStatus";
NSString *OCTooFastMSKey = @"OCTooFastMS";

// Stimulus Parameters

NSString *OCChangeRemainKey = @"OCChangeRemain";
NSString *OCChangeDirArrayKey = @"OCChangeDirArray";
NSString *OCChangeSFArrayKey = @"OCChangeSFArray";
NSString *OCOriChangesKey = @"OCOriChanges";
NSString *OCMaxDirChangeDegKey = @"OCMaxDirChangeDeg";
NSString *OCMaxSFChangeCPDKey = @"OCMaxSFChangeCPD";
NSString *OCMinDirChangeDegKey = @"OCMinDirChangeDeg";
NSString *OCMinSFChangeCPDKey = @"OCMinSFChangeCPD";
NSString *OCSFChangesKey = @"OCSFChanges";
NSString *OCStimDurationMSKey = @"OCStimDurationMS";
NSString *OCStimJitterPCKey = @"OCStimJitterPC";

// Visual Stimulus Parameters 

NSString*OCDistContrastPCKey = @"OCDistContrastPC";
NSString *OCSpatialPhaseDegKey = @"OCSpatialPhaseDeg";
NSString *OCTemporalFreqHzKey = @"OCTemporalFreqHz";

// Keys for change array

NSString *OCChangeKey = @"change";
NSString *OCValidRepsKey = @"validReps";
NSString *OCInvalidRepsKey = @"invalidReps";

NSString *keyPaths[] = {@"values.OCBlockLimit", @"values.OCRespTimeMS", @"values.OCInterstimMS", 
                    @"values.OCOriChanges", @"values.OCMinDirChangeDeg", @"values.OCMinSFChangeCPD",
                    @"values.OCMaxDirChangeDeg", @"values.OCMaxSFChangeCPD", @"values.OCSFChanges",
                    @"values.OCStimRepsPerBlock", @"values.OCChangeDirArray", @"values.OCChangeSFArray",
                    @"values.OCChangeDirScale", @"values.OCChangeSFScale",
                    @"values.OCFixateMS", nil};

LLScheduleController	*scheduler = nil;
OCStimuli2				*stimuli = nil;
OCDigitalOut			*digitalOut = nil;

LLDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef gaborStructDef[] = kLLGaborEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"numChanges", kTasks, offsetof(BlockStatus, numChanges)},
	{@"float",	@"changes", kMaxChanges * kTasks, offsetof(BlockStatus, changes)},
	{@"long",	@"validReps", kMaxChanges * kTasks, offsetof(BlockStatus, validReps)},
	{@"long",	@"validRepsDone", kMaxChanges * kTasks, offsetof(BlockStatus, validRepsDone)},
	{@"long",	@"invalidReps", kMaxChanges * kTasks, offsetof(BlockStatus, invalidReps)},
	{@"long",	@"invalidRepsDone", kMaxChanges * kTasks, offsetof(BlockStatus, invalidRepsDone)},
	{@"long",	@"taskType", 1, offsetof(BlockStatus, taskType)},
	{@"long",	@"attendLoc", 1, offsetof(BlockStatus, attendLoc)},
	{@"long",	@"instructDone", 1, offsetof(BlockStatus, instructDone)},
	{@"long",	@"instructTrials", 1, offsetof(BlockStatus, instructTrials)},
	{@"long",	@"sidesDone", 1, offsetof(BlockStatus, sidesDone)},
	{@"long",	@"tasksDone", 1, offsetof(BlockStatus, tasksDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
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
	{@"float",	@"SF0CPD", 1, offsetof(StimDesc, SF0CPD)},
	{@"float",	@"SF1CPD", 1, offsetof(StimDesc, SF1CPD)},
	{@"float",	@"oriChangeDeg", 1, offsetof(StimDesc, oriChangeDeg)},
	{@"float",	@"SFChangeCPD", 1, offsetof(StimDesc, SFChangeCPD)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"boolean",@"validTrial", 1, offsetof(TrialDesc, validTrial)},
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
	{@"long",	@"taskType", 1, offsetof(TrialDesc, taskType)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"correctLoc", 1, offsetof(TrialDesc, correctLoc)},
	{@"long",	@"numCycles", 1, offsetof(TrialDesc, numCycles)},
	{@"long",	@"targetIndex", 1, offsetof(TrialDesc, targetIndex)},
	{@"long",	@"targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
	{@"float",	@"temporalFreqHz", 1, offsetof(TrialDesc, temporalFreqHz)},
	{@"long",	@"framesPerCycle", 1, offsetof(TrialDesc, framesPerCycle)},
	{@"long",	@"changeIndex", 1, offsetof(TrialDesc, changeIndex)},
	{@"float",	@"change", 1, offsetof(TrialDesc, change)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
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
	{@"float",	@"temporalFreqHz", 1, offsetof(StimSetting, temporalFreqHz)},
	{@"long",	@"stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
	{@"float",	@"stimTFHz", 1, offsetof(StimSetting, stimTFHz)},
	{@"long",	@"stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
	{@"long",	@"minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
	{@"long",	@"meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
	{@"long",	@"maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
	{@"float",	@"driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
	{@"float",	@"contrastPC", 1, offsetof(StimSetting, contrastPC)},
	{@"short",	@"numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
	{@"long",	@"changeDirScale", 1, offsetof(StimSetting, changeDirScale)},
	{@"long",	@"dirChanges", 1, offsetof(StimSetting, dirChanges)},
	{@"float",	@"maxDirChangeDeg", 1, offsetof(StimSetting, maxDirChangeDeg)},
	{@"float",	@"minDirChangeDeg", 1, offsetof(StimSetting, minDirChangeDeg)},
	{@"long",	@"SFChanges", 1, offsetof(StimSetting, SFChanges)},
	{@"float",	@"maxSFChangeCPD", 1, offsetof(StimSetting, maxSFChangeCPD)},
	{@"float",	@"minSFChangeCPD", 1, offsetof(StimSetting, minSFChangeCPD)},
	{@"long",	@"changeRemains", 1, offsetof(StimSetting, changeRemains)},
	{nil}};

DataAssignment eyeXDataAssignment = {@"eyeXData",       @"Synthetic", 0, 5.0};	
DataAssignment eyeYDataAssignment = {@"eyeYData",       @"Synthetic", 1, 5.0};	
DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};	
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};	
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};	
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};	
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};	
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};	
DataAssignment spikeDataAssignment = {@"spikeData",     @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",       @"Synthetic", 1, 1};	
	
EventDefinition OCEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"behaviorSetting",	sizeof(BehaviorSetting),{@"struct", @"behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
	{@"stimSetting",		sizeof(StimSetting),	{@"struct", @"stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
// timing parameters
	{@"temporalFreqHz",		sizeof(float),			{@"float"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"fixateMS",			sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
	{@"meanTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"minTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"maxTargetTimeMS",	sizeof(long),			{@"long"}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), eyeWindowStructDef}},
	{@"wrongWindow",		sizeof(FixWindowData),	{@"struct", @"wrongWindow", 1, 0, sizeof(FixWindowData), eyeWindowStructDef}},

// marking the course of each trial

    {@"cueOn",              0,						{@"no data"}},
    {@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"target",             sizeof(StimDesc),		{@"struct", @"target", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"stimulusOffTime",	0,						{@"no data"}},
	{@"stimulusOnTime",		0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"tooFast",			0,						{@"no data"}},
	{@"react",				0,						{@"no data"}},
	{@"fixGrace",			0,						{@"no data"}},
	{@"myTrialEnd",			sizeof(long),			{@"long"}},
	{@"reward",             sizeof(long),			{@"long"}},

	{@"taskMode",           sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};


long                    argRand;
BlockStatus             blockStatus;
BOOL                    brokeDuringStim;
OCEyeLinkXYController	*eyeLinkXYController;			// binocular eye position display
short                   keyboardDetect = -1;
BOOL                    resetFlag;
LLNormDist              *rewardAverage;
LLTaskPlugIn            *task = nil;


@implementation OrientationChange

+ (NSInteger)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
//	long longValue;
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];

// Make sure that the task status is in the right state
    
    [taskStatus setMode:kTaskIdle];
    [taskStatus setDataFileOpen:NO];
	
// Erase the stimulus display

	[stimuli erase];
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	behaviorOriController = [[OCBehaviorController alloc] initForTask:kOri];
    [dataDoc addObserver:behaviorOriController];
	behaviorSFController = [[OCBehaviorController alloc] initForTask:kSF];
    [dataDoc addObserver:behaviorSFController];

    //	spikeController = [[OCSpikeController alloc] init];
    //   [dataDoc addObserver:spikeController];

    eyeXYController = [[OCEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];
    
    eyeLinkXYController = [[OCEyeLinkXYController alloc] init];
    [dataDoc addObserver:eyeLinkXYController];
    
    summaryController = [[OCSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[OCXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents 
                                                                           countOfEventsWithDataDefs]];
	[dataDoc defineEvents:OCEvents count:(sizeof(OCEvents) / sizeof(EventDefinition))];
	announceEvents();
//	longValue = 0;
//	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeXDataAssignment];
	[dataController assignSampleData:eyeYDataAssignment];
	[dataController assignSampleData:eyeRXDataAssignment];
	[dataController assignSampleData:eyeRYDataAssignment];
	[dataController assignSampleData:eyeRPDataAssignment];
	[dataController assignSampleData:eyeLXDataAssignment];
	[dataController assignSampleData:eyeLYDataAssignment];
	[dataController assignSampleData:eyeLPDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.005 target:self selector:@selector(dataCollect:) 
                                                    userInfo:nil repeats:YES];
	[dataDoc addObserver:stateSystem];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	active = YES;
    reset();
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
		currentEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyeUnits];
	}
	if ((data = [dataController dataOfType:@"eyeRXData"]) != nil) {
		[dataDoc putEvent:@"eyeRXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeRYData"]) != nil) {
		[dataDoc putEvent:@"eyeRYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeRPData"]) != nil) {
		[dataDoc putEvent:@"eyeRPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeLXData"]) != nil) {
		[dataDoc putEvent:@"eyeLXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeLYData"]) != nil) {
		[dataDoc putEvent:@"eyeLYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeLPData"]) != nil) {
		[dataDoc putEvent:@"eyeLPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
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
    [dataDoc removeObserver:behaviorOriController];
    [dataDoc removeObserver:behaviorSFController];
    //    [dataDoc removeObserver:spikeController];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:eyeLinkXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [behaviorOriController close];
    [behaviorOriController release];
    [behaviorSFController close];
    [behaviorSFController release];
    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
    [eyeLinkXYController deactivate];			// requires a special call
    [eyeLinkXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
	
 	[taskStatus setMode:kTaskIdle];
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
	[digitalOut release];
	[controlPanel release];
	[taskStatus dealloc];
    [rewardAverage release];
    [topLevelObjects release];

    [super dealloc];
}

//-(OCDigitalOut *)digitalOut;
//{
//	return digitalOut;
//}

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

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
    SEL selector = NSSelectorFromString(@"juiceMS");
	
	if ([sender respondsToSelector:selector]) {               // Give an adjusted reward
		juiceMS = (long)[sender performSelector:selector];
	}
	else {
		juiceMS = [[task defaults] integerForKey:OCRewardMSKey];        // Give an average-sized reward
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	[dataDoc putEvent:@"reward" withData:(long *)&juiceMS];
	if ([[task defaults] boolForKey:OCDoSoundsKey]) {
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

- (void)doRewardAverage:(NSString *)theString;
{
    [rewardAverageText setStringValue:theString];
}

- (IBAction)doRFMap:(id)sender;
{
    SEL selector = NSSelectorFromString(@"switchToTaskWithName:");

	[host performSelector:selector withObject:@"RFMap"];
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
	[stimuli doStimSettings];
}

#define kLeftArrowKey	123
#define kRightArrowKey	124

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
	long keyCode;
	
	if ([theEvent type] == NSKeyDown) {
//		if ([theEvent modifierFlags] & NSCommandKeyMask) {
			keyCode = [theEvent keyCode];
			if (keyCode == kLeftArrowKey || keyCode == kRightArrowKey) {
				keyboardDetect = keyCode - kLeftArrowKey;
				return YES;
			}
//		}
	}
	return NO;
}

- (BOOL)handlesEvents;
{
	return ![[task defaults] boolForKey:OCFixateKey];
}


// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]] 
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];

//	[NSValueTransformer 
//			setValueTransformer:[[[OCRoundToStimCycle alloc] init] autorelease]
//			forName:@"RoundToStimCycle"];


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
	stimuli = [[OCStimuli2 alloc] init];
	digitalOut = [[OCDigitalOut alloc] init];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"OrientationChange" owner:self
                                topLevelObjects:&topLevelObjects];
    [topLevelObjects retain];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
    rewardAverage = [[LLNormDist alloc] init];
	stateSystem = [[OCStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"OCControlPanel"];
	[[controlPanel window] setFrameUsingName:@"OCControlPanel"];
	[[controlPanel window] setTitle:@"OrientationChange"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
                                             selector:@selector(doControls:) name:nil object:controlPanel];
	
// initilize arg for randUnitInterval()
	srand((unsigned int)time(nil));
	argRand = -1 * abs(rand());
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"OrientationChange";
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
	if ([key isEqualTo:OCRespTimeMSKey]) {
		longValue = [defaults integerForKey:OCRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
//	else if ([key isEqualTo:OCStimDurationMSKey]) {
//		longValue = [defaults integerForKey:OCStimDurationMSKey];
//		[dataDoc putEvent:@"stimDurationMS" withData:&longValue];
//		if ([[task defaults] integerForKey:OCStimDistributionKey] == kExponential) {
//			updateCatchTrialPC();
//		}
//		requestReset();
//	}
//	else if ([key isEqualTo:OCMaxTargetMSKey]) {
//		longValue = [defaults integerForKey:OCMaxTargetMSKey];
//		[dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
//		if ([[task defaults] integerForKey:OCStimDistributionKey] == kUniform) {
//			longValue = [defaults integerForKey:OCMinTargetMSKey] +
//						([defaults integerForKey:OCMaxTargetMSKey] - [defaults integerForKey:OCMinTargetMSKey]) / 2.0;
//		}
//		requestReset();
//	}
//	else if ([key isEqualTo:OCMeanTargetMSKey]) {
//		longValue = [defaults integerForKey:OCMeanTargetMSKey];
//		[dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
//	}
//	else if ([key isEqualTo:OCMinTargetMSKey]) {
//		longValue = [defaults integerForKey:OCMinTargetMSKey];     // get new min target time
//        [dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
//        requestReset();
//	}
	else if ([key isEqualTo:OCOriChangesKey] || [key isEqualTo:OCMaxDirChangeDegKey] ||
             [key isEqualTo:OCMinDirChangeDegKey] || [key isEqualTo:OCChangeDirScaleKey]) {
		[self updateChangeDirTable];
	}
	else if ([key isEqualTo:OCSFChangesKey] || [key isEqualTo:OCMaxSFChangeCPDKey] ||
             [key isEqualTo:OCMinSFChangeCPDKey] || [key isEqualTo:OCChangeSFScaleKey]) {
		[self updateChangeSFTable];
	}
	else if ([key isEqualTo:OCChangeDirArrayKey] || [key isEqualTo:OCChangeSFArrayKey]) {
		loadBlockParameters();
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	}
	else if ([key isEqualTo:OCFixateMSKey]) {
		longValue = [defaults integerForKey:OCFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
//	else if ([key isEqualTo:OCStimRepsPerBlockKey]) {
//		longValue = [defaults integerForKey:OCOriChangesKey];
//		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
//	}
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
 	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:OCTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:OCTaskStatusKey];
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

- (OCStimuli2 *)stimuli;
{
	return stimuli;
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in the valid and invalid mode in each block

- (void)updateChangeDirTable;
{
	long index, changes, oldChanges;
	long changeScale;
	float minChange, maxChange;
	float logMinChange, logMaxChange;
	float newValue;
	NSMutableArray *changeArray;
	NSMutableDictionary *changeEntry;
    
	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.OCChangeDirArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:OCChangeDirArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:OCOriChangesKey];
    
	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       [NSNumber numberWithFloat:10.0], OCChangeKey,
                       [NSNumber numberWithLong:1], OCValidRepsKey,
                       [NSNumber numberWithLong:0], OCInvalidRepsKey,
                       nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:OCChangeDirScaleKey];
	minChange = [defaults floatForKey:OCMinDirChangeDegKey];
	maxChange = [defaults floatForKey:OCMaxDirChangeDegKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);
	for (index = 0; index < changes; index++) {
        newValue = minChange;
		if (changes > 1) {
			if (changeScale == kLinear) {
				newValue = minChange + index * (maxChange - minChange) / (changes - 1);
			}
			else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
			}
		}
		changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
		[changeEntry setDictionary:[changeArray objectAtIndex:index]];
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:OCChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}
    
	[defaults setObject:changeArray forKey:OCChangeDirArrayKey];
	loadBlockParameters();
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	requestReset();
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.OCChangeDirArray"
                                                                 options:NSKeyValueObservingOptionNew context:nil];
    
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in the valid and invalid mode in each block

- (void)updateChangeSFTable;
{
	long index, changes, oldChanges;
	long changeScale;
	float minChange, maxChange;
	float logMinChange, logMaxChange;
	float newValue;
	NSMutableArray *changeArray;
	NSMutableDictionary *changeEntry;
    
	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.OCChangeSFArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:OCChangeSFArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:OCSFChangesKey];
    
	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       [NSNumber numberWithFloat:10.0], OCChangeKey,
                       [NSNumber numberWithLong:1], OCValidRepsKey,
                       [NSNumber numberWithLong:0], OCInvalidRepsKey,
                       nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:OCChangeSFScaleKey];
	minChange = [defaults floatForKey:OCMinSFChangeCPDKey];
	maxChange = [defaults floatForKey:OCMaxSFChangeCPDKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);
	for (index = 0; index < changes; index++) {
        newValue = minChange;
		if (changes > 1) {
			if (changeScale == kLinear) {
				newValue = minChange + index * (maxChange - minChange) / (changes - 1);
			}
			else if (changeScale == kLogarithmic) {
				newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
			}
		}
		changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
		[changeEntry setDictionary:[changeArray objectAtIndex:index]];
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:OCChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}
    
	[defaults setObject:changeArray forKey:OCChangeSFArrayKey];
	loadBlockParameters();
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	requestReset();
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.OCChangeSFArray"
                                                                 options:NSKeyValueObservingOptionNew context:nil];
    
}

@end
