/*
MTFStimuli.m
Stimulus generation for MTFeature
March 29, 2003 JHRM
*/

#import "MTF.h"
#import "MTFStimuli.h"
#import "UtilityFunctions.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		1000	// Height and width of stim window on main display

#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kMidGray				0.5
#define kTargetRed				1.0
#define kDegPerRad				57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"MTFeature Stimulus";
NSString *MTFDotsDensityKey = @"MTFDotsDensity";

@implementation MTFStimuli

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[cueSpot release];
	[fixSpot release];
    [nullDots release];
    [preferredDots release];
    [attendDots release];	
    [super dealloc];
}

// Run the cue settings dialog

- (void)doCueSettings;
{
	[cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doDotsSettings;
{
	[preferredDots runSettingsDialog];
}

- (LLRandomDots *)dots;
{
	return preferredDots;
}

- (DisplayParam *)displayParameters {

	return &display;
}

- (void)dumpStimList;
{
	StimDesc stimDesc; 
	long index;
	
	NSLog(@"StimList dump:");
	NSLog(@"      type\t\t   contrast\t\tdirection\t\t time");
	NSLog(@"      P N A\t P N P   N\t\t\tP N A\t\t\t on    off");

	for (index = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		NSLog(@"%4d:%2d%2d%2d\t%2d%2d%4.0f%4.0f\t%4.0f%4.0f%4.0f\t%6.0d%6.0d",
			index, stimDesc.typePreferred, stimDesc.typeNull, stimDesc.typeAttended, 
			stimDesc.contrastPreferredIndex, stimDesc.contrastNullIndex, 
			  stimDesc.contrastPreferredPC, stimDesc.contrastNullPC,
			  stimDesc.directionPreferredDeg, stimDesc.directionNullDeg, stimDesc.directionAttendDeg,
			stimDesc.stimOnFrame, stimDesc.stimOffFrame);
	}
	NSLog(@"\n");
}

- (void)erase;
{
	NSColor *dotBackColor = [preferredDots backColor];
	
	[[task stimWindow] lock];
	//   glClearColor(kMidGray, kMidGray, kMidGray, 0);
	glClearColor([dotBackColor redComponent], [dotBackColor greenComponent], [dotBackColor blueComponent], 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (id)init;
{
	if (!(self = [super init])) {
		return nil;
	}

	display = [[[task stimWindow] displays] displayParameters:[[task stimWindow] displayIndex]];
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID 
					description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / display.frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize a gabor stimulus

	preferredDots = [self initDots:YES];
	nullDots = [self initDots:YES];
	attendDots = [self initDots:NO];
	cueSpot = [[LLFixTarget alloc] init];
	[cueSpot bindValuesToKeysWithPrefix:@"MTFCue"];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"MTFFix"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLRandomDots *)initDots:(BOOL)bindDensityAndCoherence;
{
	LLRandomDots *dots;
	NSMutableArray *removedBindings;
	
	dots = [[LLRandomDots alloc] init];				// Create a gabor stimulus
	[dots setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[dots setBackgroundColorRed:kMidGray green:kMidGray blue:kMidGray];
	
// Bind all the stimuli to common parameters, which are set in the stimulus dialog, but let them have separate
// directions, locations and contrasts. 
	
	removedBindings = [NSMutableArray arrayWithObjects:LLRandomDotsAzimuthDegKey, LLRandomDotsElevationDegKey, 
						   LLRandomDotsDirectionDegKey, LLRandomDotsDotContrastKey, nil];
	if (!bindDensityAndCoherence) {
		[removedBindings addObject:LLRandomDotsDensityKey];
		[removedBindings addObject:LLRandomDotsCoherenceKey];
	}
	[dots removeKeysFromBinding:removedBindings];
	[dots bindValuesToKeysWithPrefix:@"MTF"];
	return dots;
}

// LLGaborRadiusDegKey, LLGaborSigmaDegKey, LLGaborTemporalFreqHzKey,

- (void)insertStimSettingsAtIndex:(long)index trial:(TrialDesc *)pTrial 
					typePreferred:(short)typePreferred typeNull:(short)typeNull typeAttended:(short)typeAttended
					contrastPreferredIndex:(short)cPIndex contrastNullIndex:(short)cNIndex;
{
	StimDesc stimDesc;
	
	stimDesc.typePreferred = typePreferred;
	stimDesc.directionPreferredDeg = [[task defaults] floatForKey:MTFDirectionDegKey];
	stimDesc.coherencePreferred = 1.0;
	stimDesc.contrastPreferredIndex = cPIndex;
	stimDesc.contrastPreferredPC = contrastFromIndex(cPIndex);

	stimDesc.typeNull = typeNull; 
	stimDesc.directionNullDeg = (stimDesc.directionPreferredDeg >= 180.0) ? 
								stimDesc.directionPreferredDeg - 180.0 : stimDesc.directionPreferredDeg + 180.0;
	stimDesc.coherenceNull = 1.0;
	stimDesc.contrastNullIndex = cNIndex;
	stimDesc.contrastNullPC = contrastFromIndex(cNIndex);

	stimDesc.typeAttended = typeAttended;
	switch (pTrial->experimentType) {
		case kExpAttend:
			stimDesc.directionAttendDeg = (typeAttended != kTargetStim) ? 
						pTrial->directionDeg : pTrial->directionDeg + pTrial->directionChangeDeg;
			stimDesc.coherenceAttend = 1.0;
			pTrial->targetCoherencePC = 100;
			break;
		case kExpNormalize:
			stimDesc.directionAttendDeg = (rand() % 360);
			stimDesc.coherenceAttend = (typeAttended != kTargetStim) ? 0.0 : pTrial->targetCoherencePC / 100.0;
			break;
	}
	if (index < 0 || index > [stimList count]) {
		index = [stimList count];
	}
	[stimList insertObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]
		atIndex:index];
}

- (void)loadDotsWithStimDesc:(StimDesc *)pSD;
{
	long stimDurFrames;
	
	stimDurFrames = [[task defaults] integerForKey:MTFStimDurationMSKey] / 1000.0 * display.frameRateHz;

//	[preferredDots directSetDotContrast:kMidGray * 
//	 ((pSD->typePreferred == kBlankStim) ? 1.0 : (1.0 + pSD->contrastPreferredPC / 100.0))];
	[preferredDots directSetDotContrast:((pSD->typePreferred == kBlankStim) ? 0 : pSD->contrastPreferredPC / 100.0)];
	[preferredDots directSetDirectionDeg:pSD->directionPreferredDeg];		
	[preferredDots makeMovieFrames:stimDurFrames];
	
//	[nullDots directSetDotContrast:kMidGray * 
//	 ((pSD->typeNull == kBlankStim) ? 1.0 : (1.0 + pSD->contrastNullPC / 100.0))];
	[nullDots directSetDotContrast:((pSD->typeNull == kBlankStim) ? 0 : pSD->contrastNullPC / 100.0)];
	[nullDots directSetDirectionDeg:pSD->directionNullDeg];		
	[nullDots makeMovieFrames:stimDurFrames];

	[attendDots directSetDotContrast:1.0];
	[attendDots directSetDensity:2.0 * [[task defaults] floatForKey:MTFDotsDensityKey]];
	[attendDots directSetDirectionDeg:pSD->directionAttendDeg];
	[attendDots directSetCoherence:pSD->coherenceAttend];
	[attendDots makeMovieFrames:stimDurFrames];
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
	long targetIndex;
	long cP, cN, contrasts, inPStart, cPIndex, inNStart, cNIndex, stim, sectionStart, frontPadStim, nextStimOnFrame;
	long stimDurFrames, interDurFrames, stimJitterPC, interJitterPC, stimJitterFrames, interJitterFrames;
	long stimDurBase, interDurBase, remaining, minStimDone;
	float stimRateHz;
	StimDesc stimDesc;
	
	experimentType = pTrial->experimentType;
	stimRateHz = 1000.0 / ([[task defaults] integerForKey:MTFStimDurationMSKey] + 
					[[task defaults] integerForKey:MTFInterstimMSKey]);
	
// To make our list, we will first build it up to targetIndex, and then add back padding
// characters.  However, targetIndex may be beyond pTrial->numStim.  If that happens, 
// set targetIndex to pTrial->numStim so we can use it as a limit in either case.

	targetIndex = MIN(pTrial->targetIndex, pTrial->numStim);
	
// frontPadStim are stimuli at the beginning of the sequence that are not counted
// This serves to eliminate response transients at the start of the sequence.  
// There is always at least one pad stimulus, so that a non-zero contrast
// starting stimulus can be a reference if the target is to come in the second
// position

	frontPadStim = MAX(1, MIN(targetIndex, 
			ceil([[task defaults] integerForKey:MTFStimLeadMSKey] / 1000.0 * stimRateHz)));

// Count the number of undone conditions in the done table
	
	contrasts = [[task defaults] integerForKey:MTFContrastsKey];
	for (cP = 0, minStimDone = LONG_MAX; cP < contrasts; cP++) {	// copy doneTable, get minimum
		for (cN = 0; cN < contrasts; cN++) {
			selectTable[cP][cN] = stimDone[cP][cN];
			minStimDone = MIN(minStimDone, selectTable[cP][cN]);
		}
	}
	for (cP = remaining = 0; cP < contrasts; cP++) {				// count number remaining in table
		for (cN = 0; cN < contrasts; cN++) {
			selectTable[cP][cN] -= minStimDone;
			remaining += (selectTable[cP][cN] == 0) ? 1 : 0;
		}
	}
	[stimList removeAllObjects];
		
// The start of the list must begin with the number of requested padding stimuli.  These are 
// simply taken at random from all stimuli.  We don't scramble this section, because it is random.
// The very first stimulus in the sequence is always a padding stimulus, and we make this highly 
// visible.

	for (stim = 0; stim < frontPadStim; stim++) {
		cPIndex = (stim == 0) ? [self randomHighContrastIndex:contrasts] : [self randomVisibleContrastIndex:contrasts];
		cNIndex = (stim == 0) ? [self randomHighContrastIndex:contrasts] : [self randomVisibleContrastIndex:contrasts];
		[self insertStimSettingsAtIndex:-1 trial:pTrial typePreferred:kFrontPadding 
				typeNull:kFrontPadding typeAttended:kFrontPadding 
				contrastPreferredIndex:cPIndex contrastNullIndex:cNIndex];
	}
	
// If there are fewer than the number of stim we need remaining in the current doneTable,
// pick up all that are there, clearing the table as we go.

	sectionStart = [stimList count];					// start of the current section (for scrambling)
	if (remaining < (targetIndex - sectionStart)) {		// need all remaining in block?
		for (cP = 0; cP < contrasts; cP++) {
			for (cN = 0; cN < contrasts; cN++) {
				if (selectTable[cP][cN] == 0) {
					[self insertStimSettingsAtIndex:-1 trial:pTrial
							typePreferred:kValidStim typeNull:kValidStim typeAttended:kValidStim 
							contrastPreferredIndex:cP contrastNullIndex:cN];
				}
				else {
					selectTable[cP][cN] = 0;
				}
			}
		}
		[self shuffleStimListFrom:sectionStart count:remaining];
	}
		
// For long trials, we might need more than a complete doneTable's worth of stimuli.
// If that is the case, keep grabbing full image set until we need less than a full table

	sectionStart = [stimList count];
	while ((targetIndex - sectionStart) > contrasts * contrasts) {
		for (cP = 0; cP < contrasts; cP++) {
			for (cN = 0; cN < contrasts; cN++) {
				[self insertStimSettingsAtIndex:-1 trial:pTrial
						typePreferred:kValidStim typeNull:kValidStim typeAttended:kValidStim 
						contrastPreferredIndex:cP contrastNullIndex:cN];
			}
		}
		[self shuffleStimListFrom:sectionStart count:contrasts * contrasts];
		sectionStart = [stimList count];
	}

// At this point there are enough available entries in selectTable to fill the rest of the stimList.
	
	while ([stimList count] < targetIndex) {
		cP = inPStart = (rand() % contrasts);
		cN = inNStart = (rand() % contrasts);
		while (selectTable[cP][cN] != 0) {
			cN = (cN + 1) % contrasts;
			if (cN == inNStart) {
				cP = (cP + 1) % contrasts;
				if (cP == inPStart) {
					break;
				}
			}
		}
		if (selectTable[cP][cN] > 0) {
			NSLog(@"makeStimList: scanned table without finding empty entry");
		}
		selectTable[cP][cN]++;
		[self insertStimSettingsAtIndex:-1 trial:pTrial
					typePreferred:kValidStim typeNull:kValidStim typeAttended:kValidStim 
					contrastPreferredIndex:cP contrastNullIndex:cN];
	}
	
// If this is not a catch trial, load the target stimulus, chosen at random from all non-zero contrasts

	if (targetIndex < pTrial->numStim) {	
		[self insertStimSettingsAtIndex:-1 trial:pTrial
					typePreferred:kValidStim typeNull:kValidStim typeAttended:kTargetStim 
					contrastPreferredIndex:(rand() % contrasts) contrastNullIndex:(rand() % contrasts)];
	}
	
// Load the trailing stimuli. These are just pulled at random and not tallied or shuffled.

	while ([stimList count] < pTrial->numStim) {
		[self insertStimSettingsAtIndex:-1 trial:pTrial
					typePreferred:kBackPadding typeNull:kBackPadding typeAttended:kBackPadding 
					contrastPreferredIndex:(rand() % contrasts) contrastNullIndex:(rand() % contrasts)];
	}

// Now the list is complete.  We make a pass through the list loading the stimulus presention
// frames.  At the same time.

	stimJitterPC = [[task defaults] integerForKey:MTFStimJitterPCKey];
	interJitterPC = [[task defaults] integerForKey:MTFInterstimJitterPCKey];
	stimDurFrames = [[task defaults] integerForKey:MTFStimDurationMSKey] / 
					1000.0 * display.frameRateHz;
	interDurFrames = [[task defaults] integerForKey:MTFInterstimMSKey] / 1000.0 * display.frameRateHz;
	stimJitterFrames = stimDurFrames / 100.0 * stimJitterPC;
	interJitterFrames = interDurFrames / 100.0 * interJitterPC;
	stimDurBase = stimDurFrames - stimJitterFrames;
	interDurBase = interDurFrames - interJitterFrames;
	
 	for (stim = nextStimOnFrame = 0; stim < [stimList count]; stim++) {
		[[stimList objectAtIndex:stim] getValue:&stimDesc];
		stimDesc.stimOnFrame = nextStimOnFrame;
		if (stimJitterFrames > 0) {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame + 
					MAX(1, stimDurBase + (rand() % (2 * stimJitterFrames + 1)));
		}
		else {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame +  MAX(1, stimDurFrames);
		}
		if (interJitterFrames > 0) {
			nextStimOnFrame = stimDesc.stimOffFrame + 
				MAX(1, interDurBase + (rand() % (2 * interJitterFrames + 1)));
		}
		else {
			nextStimOnFrame = stimDesc.stimOffFrame + MAX(1, interDurFrames);
		}

// Fix instruction trials

		if (pTrial->instructTrial) {
			stimDesc.typePreferred = kBlankStim;
			stimDesc.typeNull = kBlankStim;
		}
		[stimList replaceObjectAtIndex:stim withObject:
				[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
	}
//	[self dumpStimList];
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

- (void)presentStimList;
{
    long trialFrame, dotsFrame, stimIndex;
	StimDesc stimDesc;
	NSPoint aziEle;
    NSAutoreleasePool *threadPool;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset]; 
		
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the random dots
	
	aziEle = azimuthAndElevationForStimIndex(kPreferredStim);
	[preferredDots directSetAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
	[nullDots directSetAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
	aziEle = azimuthAndElevationForStimIndex(kAttendedStim);
	[attendDots directSetAzimuthDeg:aziEle.x elevationDeg:aziEle.y];

	stimIndex = 0;
	[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
	[self loadDotsWithStimDesc:&stimDesc];

    for (trialFrame = dotsFrame = 0; !abortStimuli; trialFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if (trialFrame >= stimDesc.stimOnFrame && trialFrame < stimDesc.stimOffFrame) {
			[preferredDots directSetFrame:[NSNumber numberWithLong:dotsFrame]];
			[preferredDots draw];
			[nullDots directSetFrame:[NSNumber numberWithLong:dotsFrame]];
			[nullDots draw];
			[attendDots directSetFrame:[NSNumber numberWithLong:dotsFrame]];
			[attendDots draw];
			dotsFrame++;
		}
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		[monitor recordEvent];
		if (trialFrame == stimDesc.stimOnFrame) {
			if (trialFrame == 0){
				[[task dataDoc] putEvent:@"visualStimsOn"];
			}
			[[task dataDoc] putEvent:@"stimulus" withData:&stimDesc];
			[[task dataDoc] putEvent:@"stimulusOn" withData:&trialFrame];
			[digitalOut outputEvent:kPlexonStimulusOn withData:0xFFFF]; 
			if (stimDesc.typeAttended == kTargetStim) {
				[[task dataDoc] putEvent:@"targetOn"];
				[digitalOut outputEvent:kPlexonTargetOn withData:0xFFFF]; 
				targetPresented = YES;
			}
		}
		else if (trialFrame == stimDesc.stimOffFrame) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&trialFrame];
			[digitalOut outputEvent:kPlexonStimulusOff withData:0xFFFF]; 
			if (++stimIndex >= [stimList count]) {
				break;
			}
			[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
			[self loadDotsWithStimDesc:&stimDesc];
			dotsFrame = 0;
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = abortStimuli = NO;
    [threadPool release];
}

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

- (void)setCueSpot:(BOOL)state location:(long)loc;
{
	NSPoint aziEle;
	
	[cueSpot setState:state];
	aziEle = azimuthAndElevationForStimIndex(loc);
	[cueSpot setAzimuthDeg:aziEle.x];					// must use key-value compliant calls
	[cueSpot setElevationDeg:aziEle.y];					// must use key-value compliant calls	
	if (!stimulusOn) {
		[[task stimWindow] lock];
		[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
		[[task stimWindow] scaleDisplay];
		glClear(GL_COLOR_BUFFER_BIT);
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		[[task stimWindow] unlock];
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
	long rep, reps, stim, index, temp, indices[kMaxContrasts];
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
		[stimList replaceObjectAtIndex:(start + index) withObject:[block objectAtIndex:indices[index]]];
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

// Count the stimuli in the StimList as successfully completed

- (void)tallyStimuli;
{
	StimDesc stimDesc;
	long index;
	
	for (index = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		if (stimDesc.typePreferred == kValidStim && stimDesc.typeNull == kValidStim 
							&& stimDesc.typeAttended == kValidStim) {
			stimDone[stimDesc.contrastPreferredIndex][stimDesc.contrastNullIndex]++;
		}
	}
}

- (BOOL)targetPresented;
{
	return targetPresented;
}

@end
