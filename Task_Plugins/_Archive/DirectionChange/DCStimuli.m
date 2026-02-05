/*
DCStimuli.m
Stimulus generation for DirectionChange
March 29, 2003 JHRM
*/

#import "DC.h"
#import "DCStimuli.h"
#import "UtilityFunctions.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kMidGray				0.5
#define kPI						(atan(1) * 4)
#define kTargetRed				1.0
#define kDegPerRad				57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"DirectionChange Stimulus";

@implementation DCStimuli

- (void)addStimToList:(TrialDesc *)pTrial center:(short)center surround:(short)surround directionDeg:(float)directionDeg;
{
	BOOL changeRemains;
	StimDesc stimDesc;
	
	stimDesc.center = center;
	stimDesc.speedDPS = pTrial->stimulusSpeed;
	stimDesc.surround = surround;
	
	changeRemains = [[task defaults] boolForKey:DCChangeRemainKey];
	if (changeRemains == YES){
		stimDesc.directionDeg = ((center == kTargetStim) || (center == kBackPadding)) ?
									pTrial->targetDirectionDeg : pTrial->directionDeg;
		stimDesc.directionDeg = ((center == kTargetStim) || (center == kBackPadding)) ?
									pTrial->targetDirectionDeg - pTrial->directionDeg : 0.0;
	}
	else {
		stimDesc.directionDeg = (center == kTargetStim) ? pTrial->targetDirectionDeg : pTrial->directionDeg;
		stimDesc.directionChangeDeg = (center == kTargetStim) ? 
								pTrial->targetDirectionDeg - pTrial->directionDeg : 0.0;
	}
	
	stimDesc.nSurround = pTrial->nSurround;
	stimDesc.surDistanceDeg = pTrial->surDistanceDeg;
	stimDesc.surDirectionDeg = pTrial->directionDeg - 180.0;
	stimDesc.contrastPC = pTrial->contrastPC;
	stimDesc.surContrastPC = pTrial->surContrastPC;

	[stimList addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
}

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[fixSpot release];
    [nGabor release];
    [pGabor release];
    [super dealloc];
}


- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGaborSettings;
{
	[pGabor runSettingsDialog];
}

- (void)dumpStimList;
{
	StimDesc stimDesc;
	long index;
	
	NSLog(@"\ncIndex center speedDPS surround stimOnFrame stimOffFrame");
	for (index = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		NSLog(@"%4ld:\t%4d %.1f\t%4d\t %ld %ld",
			index,
			stimDesc.center, stimDesc.speedDPS, stimDesc.surround,
			stimDesc.stimOnFrame, stimDesc.stimOffFrame);
	}
	NSLog(@"\n");
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (LLGabor *)gabor;
{
	return pGabor;
}

- (id)init;
{
	float frameRateHz = [[task stimWindow] frameRateHz]; 
	
	if (!(self = [super init])) {
		return nil;
	}
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID 
					description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize a gabor stimulus
	pGabor = [self initGabor];
	nGabor = [self initGabor];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"DCFix"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)initGabor;
{
	LLGabor *gabor;
	
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborAzimuthDegKey, LLGaborElevationDegKey, 
								LLGaborDirectionDegKey, LLGaborTemporalPhaseDegKey, LLGaborContrastKey,
								LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
	[gabor bindValuesToKeysWithPrefix:@"DC"];
	return gabor;
}

/*
makeStimList()

Make a stimulus list for one trial, with the target in the specified targetIndex position 
(0 based counting).  The list is constructed so that each stimulus contrast
appears n times before any appears (n+1).  In the simplest case, we just draw n unused entries 
from the done table.  If there are fewer than n entries remaining, we take them all, clear 
the table, and then proceed.  We also make a provision for the case where several full table 
worth's will be needed to make the list.  Whenever we take all the entries remaining in the table, 
we simply draw them in order and then use shuffleStimList() to randomize their order.  Shuffling 
does not span the borders between successive doneTables, to ensure that each stimulus pairing will 
be presented n times before any appears n + 1 times, even if each appears several times within 
one trial.

Two types of padding stimuli are used.  Padding stimuli are inserted in the list after the target, so
that the stream of stimuli continues through the reaction time.  Padding stimuli are also optionally
put at the start of the trial.  This is so the first few stimulus presentations, which might have 
response transients, are not counted.  The number of padding stimuli at the end of the trial is 
determined by stimRateHz and reactTimeMS.  The number of padding stimuli at the start of the trial
is determined by rate of presentation and stimLeadMS.  Note that it is possible to set parameters 
so that there will never be anything except targets and padding stimuli (e.g., with a short 
maxTargetS and a long stimLeadMS).

*/

- (void)makeStimList:(TrialDesc *)pTrial;
{
	long targetIndex, stimSpeed;
	long stim, frontPadStim, nextStimOnFrame;
	long stimDurFrames, interDurFrames, stimJitterPC, interJitterPC, stimJitterFrames, interJitterFrames;
	long stimDurBase, interDurBase, stimListLength;
	float stimRateHz, frameRateHz;
	short nSurround;
	float surDistanceDeg;
	StimDesc stimDesc;
	
	targetIndex = pTrial->targetIndex;
	stimSpeed = pTrial->stimulusSpeed;
	stimListLength = pTrial->numStim;
	nSurround = pTrial->nSurround;
	surDistanceDeg = pTrial->surDistanceDeg;
		
	stimRateHz = 1000.0 / ([[task defaults] integerForKey:DCStimDurationMSKey] + 
					[[task defaults] integerForKey:DCInterstimMSKey]);

// To make our list, we will first build it up to targetIndex, and then add back padding
// characters.  However, targetIndex may be beyond stimListLength.  If that happens, 
// set targetIndex to stimListLength so we can use it as a limit in either case.

	targetIndex = MIN(targetIndex, stimListLength);
	
// frontPadStim are stimuli at the beginning of the sequence that are not counted
// This serves to eliminate response transients at the start of the sequence.  
// There is always at least one pad stimulus, so that a non-zero contrast
// starting stimulus can be a reference if the target is to come in the second
// position

	frontPadStim = MAX(1, MIN(targetIndex, 
			ceil([[task defaults] integerForKey:DCStimLeadMSKey] / 1000.0 * stimRateHz)));
	

	[stimList removeAllObjects];
		
// The start of the list must begin with the number of requested padding stimuli.  These are 
// simply taken at random from all stimuli.  We don't scramble this section, because it is random.
// The very first stimulus in the sequence is always a padding stimulus, and we make this highly 
// visible.

	for (stim = 0; stim < frontPadStim; stim++) {
		[self addStimToList:pTrial center:kFrontPadding 
						surround:kFrontPadding directionDeg:180.0];
	}
	
	
	while ([stimList count] < targetIndex) {
		[self addStimToList:pTrial center:kValidStim surround:kValidStim directionDeg:180.0];
	}
	
// If this is not a catch trial, load the target stimulus
	if (pTrial->catchTrial == NO) {	
		[self addStimToList:pTrial center:kTargetStim surround:kValidStim directionDeg:0.0];
	}
	else {
		[self addStimToList:pTrial center:kValidStim surround:kValidStim directionDeg:180.0];
	}

// Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.
	while ([stimList count] < stimListLength) {
		[self addStimToList:pTrial center:kBackPadding surround:kBackPadding directionDeg:180.0];
	}

// Now the list is complete.  We make a pass through the list loading the stimulus presention
// frames.  At the same time, for instruction trials we set all the distractor stimulus types
// to kNull, so nothing will appear there

	frameRateHz = [[task stimWindow] frameRateHz];
	stimJitterPC = [[task defaults] integerForKey:DCStimJitterPCKey];
	interJitterPC = [[task defaults] integerForKey:DCInterstimJitterPCKey];
	stimDurFrames = ceil([[task defaults] integerForKey:DCStimDurationMSKey] / 1000.0 * frameRateHz);
	interDurFrames = ceil([[task defaults] integerForKey:DCInterstimMSKey] / 1000.0 * frameRateHz);
	stimJitterFrames = round(stimDurFrames / 100.0 * stimJitterPC);
	interJitterFrames = round(interDurFrames / 100.0 * interJitterPC);
	stimDurBase = stimDurFrames - stimJitterFrames;
	interDurBase = interDurFrames - interJitterFrames;

	pTrial->targetOnTimeMS = 0;
 	for (stim = nextStimOnFrame = 0; stim < [stimList count]; stim++) {
		[[stimList objectAtIndex:stim] getValue:&stimDesc];
		stimDesc.index = stim;
		stimDesc.stimOnFrame = nextStimOnFrame;
		if (stimJitterFrames > 0) {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame + 
					MAX(1, stimDurBase + (rand() % (2 * stimJitterFrames + 1)));
		}
		else {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame +  MAX(0, stimDurFrames);
		}
		if (interJitterFrames > 0) {
			nextStimOnFrame = stimDesc.stimOffFrame + 
				MAX(1, interDurBase + (rand() % (2 * interJitterFrames + 1)));
		}
		else {
			nextStimOnFrame = stimDesc.stimOffFrame + MAX(0, interDurFrames);
		}

		[stimList replaceObjectAtIndex:stim withObject:
				[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];

		if (stimDesc.center == kTargetStim) {
			pTrial->targetOnTimeMS = stimDesc.stimOnFrame / frameRateHz * 1000.0;	// this is a theoretical value
		}
	}
//	[self dumpStimList];
}
	
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
{
	long index;
	NSPoint aziEle;
	LLGabor *gabors[] = {pGabor, nGabor, nil};
	
	for (index = 0; gabors[index] != nil; index++) {
		aziEle = azimuthAndElevationForStim();
		[gabors[index] directSetAzimuthDeg:aziEle.x	elevationDeg:aziEle.y];
		[gabors[index] directSetTemporalPhaseDeg:(180.0 * (rand() % 2))];		// random odd phase
		[gabors[index] directSetDirectionDeg:((index == 0) ? pSD->directionDeg : pSD->surDirectionDeg)];
		[gabors[index] directSetTemporalFreqHz:([gabors[index] spatialFreqCPD] * 
					((index == 0) ? pSD->speedDPS : pSD->speedDPS))];
	}	
	
// Blank any null stimuli (which appear on instruction trials

	if (pSD->center == kNullStim) {
		[pGabor directSetContrast:0.0]; 
	}
	else {
		[pGabor directSetContrast:(pSD->contrastPC / 100)]; 
	}
	if (pSD->surround == kNullStim) {
		[nGabor directSetContrast:0.0]; 
	}
	else {
		[nGabor directSetContrast:(pSD->surContrastPC / 100)]; 
	}
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}


/*
- (short)randomHighContrastIndex:(short)contrasts;
{
	switch (contrasts) {
	case 1:
		return(0);
		break;
	case 2:
		return(1);
		break;
	default:
		return((contrasts + 1) / 2 + (rand() % (contrasts / 2)));
		break;
	}
}
*/

- (void)presentStimList;
{
    long trialFrame, gaborFrame, stimIndex, interDurFrames;
	long frameRateHz;
	short nSurround, idxSurround;
	NSMutableArray *times = [[NSMutableArray alloc] init];
	
	StimDesc stimDesc;
    NSAutoreleasePool *threadPool;
	NSPoint aziEle;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the gabors

	stimIndex = 0;
	[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
	[self loadGaborsWithStimDesc:&stimDesc];

	nSurround = stimDesc.nSurround;
	
	frameRateHz = [[task stimWindow] frameRateHz];
	interDurFrames = [[task defaults] integerForKey:DCInterstimMSKey] / 1000.0 * frameRateHz;
	if (interDurFrames == 0){                           // When stim is continuous, 
		[pGabor directSetTemporalPhaseDeg:180.0];				// fix the initial phase of the gabor
		[nGabor directSetTemporalPhaseDeg:180.0];				// fix the initial phase of the gabor
	}

    for (trialFrame = gaborFrame = 0; !abortStimuli; trialFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if (trialFrame >= stimDesc.stimOnFrame && trialFrame < stimDesc.stimOffFrame) {
			[pGabor directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
			[pGabor draw];
			[nGabor directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
			for (idxSurround = 0; idxSurround < nSurround; idxSurround++){
				aziEle = azimuthAndElevationForSurround(idxSurround);
				[nGabor directSetAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
				[nGabor draw];
			}
			gaborFrame++;
		}

		[fixSpot draw];

		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		if (trialFrame == 0) {
			[monitor reset];
		}
		else {
			[monitor recordEvent];
		}
		[times addObject:[NSNumber numberWithDouble:([LLSystemUtil getTimeS] * 1000.0)]];			// get the time now

		if (trialFrame == stimDesc.stimOnFrame) {
			[[task dataDoc] putEvent:@"stimulusOnTime"]; 
			[[task dataDoc] putEvent:@"stimulus" withData:&stimDesc];
			[[task dataDoc] putEvent:@"stimulusOn" withData:&trialFrame]; 
			if (stimDesc.center == kTargetStim) {
				targetPresented = YES;
			}
		}
		
		else if ((trialFrame == stimDesc.stimOffFrame - 1) && (interDurFrames == 0)) {
			if (++stimIndex >= [stimList count]) {
				break;
			}
			[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
			[self loadGaborsWithStimDesc:&stimDesc];
			[pGabor directSetTemporalPhaseDeg:180.0];				// fix the phase when gabor is continuous
			[nGabor directSetTemporalPhaseDeg:180.0];				// fix the phase when gabor is continuous
			gaborFrame = trialFrame + 1; 
		}
		
		else if (trialFrame == stimDesc.stimOffFrame) {
			[[task dataDoc] putEvent:@"stimulusOffTime"]; 
			[[task dataDoc] putEvent:@"stimulusOff" withData:&trialFrame];
			
			if (++stimIndex >= [stimList count]) {
				break;
			}
			[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
			[self loadGaborsWithStimDesc:&stimDesc];
			gaborFrame = 0; 
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = abortStimuli = NO;

//	for (index = 0; index < 5; index++) {
//		NSLog(@"presentStim: %d %.0f", index, [[times objectAtIndex:index] doubleValue]);
//	}
	[times release];
    [threadPool release];
}

// Return a random contrast index that will not correspond to 0% contrast

- (short)randomVisibleContrastIndex:(short)contrasts;
{
	if (contrasts <= 1) {
		return(0);
	}
	else {
		return((rand() % (contrasts - 1)) + 1);
	}
}


- (void)setFixSpot:(BOOL)state;
{
	[fixSpot setState:state];
	if (state) {
		if (!stimulusOn) {
			[[task stimWindow] lock];
			[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
			[[task stimWindow] scaleDisplay];
			glClear(GL_COLOR_BUFFER_BIT);
			[fixSpot draw];
			[[NSOpenGLContext currentContext] flushBuffer];
			[[task stimWindow] unlock];
		}
	}
}

// Shuffle the stimulus sequence by repeated passed along the list and paired substitution

- (void)shuffleStimListFrom:(short)start count:(short)count;
{
	long rep, reps, stim, index, temp, indices[kMaxDirChanges];
	NSArray *block;
	
	reps = 5;	
	for (stim = 0; stim < count; stim++) {			// load the array of indices
		indices[stim] = stim;
	}
	for (rep = 0; rep < reps; rep++) {				// shuffle the array of indices
		for (stim = 0; stim < count; stim++) {
			index = rand() % count;
			temp = indices[index];
			indices[index] = indices[stim];
			indices[stim] = temp;
		}
	}
	block = [stimList subarrayWithRange:NSMakeRange(start, count)];
	for (index = 0; index < count; index++) {
		[stimList replaceObjectAtIndex:(start + index) withObject:[block objectAtIndex:index]];
	}
}

- (void)startStimList;
{
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	targetPresented = NO;
	[NSThread detachNewThreadSelector:@selector(presentStimList) toTarget:self
				withObject:nil];
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
	if (stimulusOn) {
		abortStimuli = YES;
		while (stimulusOn) {};
	}
	else {
		[stimuli setFixSpot:NO];
		[self erase];
	}
}


- (BOOL)targetPresented;
{
	return targetPresented;
}

@end
