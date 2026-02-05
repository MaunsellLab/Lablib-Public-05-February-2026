/*
MRStimuli.m
Stimulus generation for MicrostimRecord
March 29, 2003 JHRM
*/

#import "MR.h"
#import "MRStimuli.h"
#import "UtilityFunctions.h"
#import "MRDigitalOut.h"
#import <unistd.h>

#define kDefaultDisplayIndex	1	 	// Index of stim display when more than one display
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

NSString *stimulusMonitorID = @"MicrostimRecord Stimulus";

@implementation MRStimuli

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[fixSpot release];
    [gabor1 release];
    [gabor0 release];
    [super dealloc];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGabor0Settings;
{
	[gabor0 runSettingsDialog];
}

- (void)doGabor1Settings;
{
	[gabor1 runSettingsDialog];
}

- (void)dumpStimList;
{
	StimDesc stimDesc;
	long index;
	
	NSLog(@"\ncIndex stim0Type stim1Type stimOnFrame stimOffFrame");
	for (index = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		NSLog(@"%4d:\t%4d \t%4d\t %d %d", index, stimDesc.stim0Type, stimDesc.stim1Type,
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

- (LLGabor *)gabor0;
{
	return gabor0;
}

- (LLGabor *)gabor1;
{
	return gabor1;
}

- (LLGabor *)gaborWithIndex:(long)index;
{
	switch (index) {
	case 0:
		return gabor0;
		break;
	case 1:
		return gabor1;
		break;
	default:
		return nil;
		break;
	}
	return nil;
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
	
// Create and initialize the visual stimuli

	gabor0 = [self initGabor];
	gabor1 = [self initGabor];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"MRFix"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)initGabor;
{
	static long counter = 0;
	LLGabor *gabor;
	
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborDirectionDegKey, 
					LLGaborTemporalPhaseDegKey, LLGaborContrastKey,
					LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
	[gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"MR%d", counter++]];
	return gabor;
}
	
- (LLIntervalMonitor *)monitor;
{
	return monitor;
}

- (void)presentStimSequence;
{
    long trialFrame, elecStartFrame, elecEndFrame, gaborStartFrame, gaborEndFrame, endFrame;
	long gaborDurationMS, elecDurationMS, elecOffsetMS;
	long frameRateHz;
	float originalDirDeg0, originalDirDeg1;
	NSMutableArray *times = [[NSMutableArray alloc] init];
	double lastFinish = -1;
	StimTrainData *stimTrainData = stimTrainParameters(); 
	
    NSAutoreleasePool *threadPool;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the gabors

	gaborDurationMS =  [[task defaults] integerForKey:MRStimDurationMSKey];
	elecDurationMS =  [[task defaults] integerForKey:MRElecDurationMSKey];	
	elecOffsetMS =  [[task defaults] integerForKey:MRElecOffsetMSKey];
	frameRateHz = [[task stimWindow] frameRateHz];
	if (elecOffsetMS >= 0) {
		gaborStartFrame = 0;
		gaborEndFrame = gaborDurationMS / 1000.0 * frameRateHz;
		elecStartFrame = elecOffsetMS / 1000.0 * frameRateHz;
	}
	else {
		gaborStartFrame = -elecOffsetMS / 1000.0 * frameRateHz;
		elecStartFrame = 0;
	}
	gaborEndFrame = gaborStartFrame + gaborDurationMS / 1000.0 * frameRateHz;
	elecEndFrame = elecStartFrame + elecDurationMS / 1000.0 * frameRateHz;
	endFrame = MAX(gaborEndFrame, elecEndFrame) + 1;
    for (trialFrame = 0; trialFrame < endFrame && !abortStimuli; trialFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if (trialFrame >= gaborStartFrame && trialFrame < gaborEndFrame) {
			[gabor0 directSetFrame:[NSNumber numberWithLong:trialFrame - gaborStartFrame]];	// advance for temporal modulation
			[gabor0 draw];
			[gabor1 directSetFrame:[NSNumber numberWithLong:trialFrame - gaborStartFrame]];	// advance for temporal modulation
			[gabor1 draw];
		}
		[fixSpot draw];
		if (lastFinish > 0) {
			if ([LLSystemUtil getTimeS] - lastFinish < 0.002) {
				usleep(2000);
			}
		}
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		lastFinish = [LLSystemUtil getTimeS];
		if (trialFrame == 0) {
			[monitor reset];
		}
		else {
			[monitor recordEvent];
		}
		if (trialFrame == gaborStartFrame) {
			NSLog(@"Gabor ON");
			[[task dataDoc] putEvent:@"gaborOnTime"]; 
			[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[gabor0 gaborData]];
			[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[gabor1 gaborData]];
			[stimTrainDevice outputEvent:0x0030 withData:0x0031];
		}
		else if (trialFrame == gaborEndFrame) {
			NSLog(@"Gabor OFF");
			[[task dataDoc] putEvent:@"gaborOffTime"]; 
			[stimTrainDevice outputEvent:0x0040 withData:0x0041];
		}
		if (trialFrame == elecStartFrame) {
			[[task dataDoc] putEvent:@"elecOnTime"]; 
			[[task dataDoc] putEvent:@"electStim" withData:stimTrainData];
			[stimTrainDevice stimulate];
			[stimTrainDevice outputEvent:0x0032 withData:0x0032];
			NSLog(@"Electrical ON");
		}
		else if (trialFrame == elecEndFrame) {
			NSLog(@"Electrical OFF");
			[[task dataDoc] putEvent:@"elecOffTime"]; 
			[stimTrainDevice outputEvent:0x0042 withData:0x0042];
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	[gabor0 setDirectionDeg:originalDirDeg0];					// Restore gabor directions
	[gabor1 setDirectionDeg:originalDirDeg1];
	stimulusOn = abortStimuli = NO;

	[times release];
    [threadPool release];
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
	long rep, reps, stim, index, temp, indices[kMaxOriChanges];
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

- (void)startStimSequence;
{
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	[NSThread detachNewThreadSelector:@selector(presentStimSequence) toTarget:self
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

@end
