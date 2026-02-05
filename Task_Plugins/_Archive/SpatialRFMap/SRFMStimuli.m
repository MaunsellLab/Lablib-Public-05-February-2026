/*
SRFMStimuli.m
Stimulus generation
December 26, 2004 John Maunsell
*/

#import "SRFMStimuli.h"
#import "SRFM.h"
#import <OpenGL/gl.h>

@implementation SRFMStimuli

- (void) dealloc;
{
	NSString *key;
	NSArray *keys = [NSArray arrayWithObjects:SRFMTaskTypeKey, nil];
	NSEnumerator *enumerator = [keys objectEnumerator];
	
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
                                forKeyPath:[NSString stringWithFormat:@"values.%@", key]];
	}
    [gabor release];
	[dots release];
	[fixSpot release];
    [super dealloc];
}

- (LLRandomDots *)dots;
{
	return dots;
}

- (void)drawFixSpot;
{
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
    glClear(GL_COLOR_BUFFER_BIT);
	[fixSpot draw];
	[[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	[[task dataDoc] putEvent:@"fixOn"];
	[[task stimWindow] unlock];
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(0.5, 0.5, 0.5, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	glFinish(); //Maybe wrong code
	[[task stimWindow] unlock];
}

- (LLFixTarget *)fixSpot;
{
	return fixSpot;
}

- (LLGabor *)gabor;
{
	return gabor;
}

- (id)init;
{
	NSEnumerator *enumerator;
	NSString *key;
//	id object;
	NSArray *keys = [NSArray arrayWithObjects:SRFMTaskTypeKey, nil];
	
	if ((self = [super init]) != nil) {
		monitor = [[[LLIntervalMonitor alloc] initWithID:@"SpatialRFMap Stimulus" 
											 description:@"Stimulus frame intervals"] autorelease];
		[[task monitorController] addMonitor:monitor];
		
		// For each of the fix spot entries in our settings dialog, set the fix spot
		// to the current value and set up to receive report when the value changes.
		
		enumerator = [keys objectEnumerator];
		while ((key = [enumerator nextObject]) != nil) {
			[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
                                  forKeyPath:[NSString stringWithFormat:@"values.%@", key]
                                     options:NSKeyValueObservingOptionNew context:nil];
//			object = [[task defaults] objectForKey:key];
//			theKey = [LLTextUtil stripPrefixAndDecapitalize:key prefix:@"SRFM"];
			[self setValue:[[task defaults] objectForKey:key]
					forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"SRFM"]];
		}
        displays = [[task stimWindow] displays];
        displayIndex = [[task stimWindow] displayIndex];
        [self initializeStimuli];
	}
	return self;
}

- (void)initializeStimuli;
{
// Create and initialize a gabor and random dot stimuli.  We remove the azimuth and elevation bindings, because
// we run those off dialog entries in the main window (for both stimuli).
	
	gabor = [[LLGabor alloc] init];					// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];

	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborAzimuthDegKey, LLGaborElevationDegKey, nil]];
	[gabor bindValuesToKeysWithPrefix:@"SRFM"];	
	
	dots = [[LLRandomDots alloc] init];				// Create a random dot stimulus
	[dots setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[dots removeKeysFromBinding:[NSArray arrayWithObjects:LLRandomDotsAzimuthDegKey, LLRandomDotsElevationDegKey, nil]];
	[dots bindValuesToKeysWithPrefix:@"SRFM"];
	
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot setState:YES];
	[fixSpot bindValuesToKeysWithPrefix:@"SRFM"];
}

- (LLIntervalMonitor *)monitor;
{
	return monitor;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
																	context:(void *)context {
	NSString *defaultsKey;
	
	defaultsKey = [keyPath pathExtension];
	[self setValue:[[task defaults] objectForKey:defaultsKey] 
			forKey:[LLTextUtil stripPrefixAndDecapitalize:defaultsKey prefix:@"SRFM"]];
}

- (void)startStimulus:(NSData *)stimDesc;
{
	if (!stimulusOn) {
		stopStimulus = NO;
		stimulusOn = YES;
	   [NSThread detachNewThreadSelector:@selector(stimulate:) toTarget:self
					withObject:stimDesc];
	}
}

// Do one stimulus presentation

- (void)stimulate:(NSData *)stimDesc;
{
    NSAutoreleasePool *threadPool;
	long frame, stimFrames, stimType;
	float stimDurationMS;
	SRFMstimDesc *pStimDesc;
	SRFMStimParams gbParams;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];

	stimulusOn = YES;
	stimType = [[task defaults] integerForKey:SRFMStimTypeKey];
	stimDurationMS = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMStimDurMSKey];
	stimFrames = stimDurationMS / 1000.0 * ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);
	pStimDesc = (SRFMstimDesc *)[stimDesc bytes];
	gbParams.stimAzi = pStimDesc->stimAziDeg[pStimDesc->stimIndex];
	gbParams.stimEle = pStimDesc->stimEleDeg[pStimDesc->stimIndex];
	gbParams.stimDirection = pStimDesc->stimDir[pStimDesc->stimIndex];
	gbParams.stimSpeed = pStimDesc->stimSpeed[pStimDesc->stimIndex];
	gbParams.stimSF = pStimDesc->stimSFreq[pStimDesc->stimIndex];
	gbParams.stimTF = pStimDesc->stimTFreq[pStimDesc->stimIndex];
	gbParams.stimIndex = pStimDesc->stimIndex;
	gbParams.stimStateRows = (pStimDesc->stimState[pStimDesc->stimIndex] & 0x00f0)/16 ;
	gbParams.stimStateEach = pStimDesc->stimState[pStimDesc->stimIndex] & 0x000f;
	switch (stimType) {
		case kGaborStim:
		default:
			gbParams.stimSF = pStimDesc->stimSFreq[pStimDesc->stimIndex];
			gbParams.stimTF = pStimDesc->stimTFreq[pStimDesc->stimIndex];
			[gabor directSetAzimuthDeg:gbParams.stimAzi elevationDeg:gbParams.stimEle];
			[gabor directSetDirectionDeg:gbParams.stimDirection];
			[gabor directSetSpatialFreqCPD:gbParams.stimSF];
			[gabor directSetTemporalFreqHz:gbParams.stimTF];
			break;
		case kDotsStim:
			gbParams.stimSF = 0;
			gbParams.stimTF = 0;
			[dots directSetAzimuthDeg:gbParams.stimAzi elevationDeg:gbParams.stimEle];
			[dots directSetDirectionDeg:gbParams.stimDirection];
			[dots directSetSpeedDPS:gbParams.stimSpeed];
			[[task stimWindow] lock];
			[dots makeMovie:stimDurationMS];
			[[task stimWindow] unlock];
			break;
	}
	[monitor reset]; 
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	for (frame = 0; frame < stimFrames; frame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		
// Only display if we are in the correct behavioral state and mouse button enabling is correct.
		switch (stimType) {
			case kGaborStim:
			default:
				[gabor setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation.
				[gabor draw];
				break;
			case kDotsStim:
				[dots setFrame:[NSNumber numberWithLong:frame]];	// advance for temporal modulation.
				[dots draw];
				break;
		}
		[fixSpot draw];
 
		[[NSOpenGLContext currentContext] flushBuffer];
        glFinish();

        [monitor recordEvent];
		if (frame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
			[[task dataDoc] putEvent:@"visualStimOn" withData:&gbParams];
			[digitalOut outputEvent:kPlexonVisualStimOn withData:0xFFFF]; 
			switch (stimType) {
				case kGaborStim:
				default:
					[[task dataDoc] putEvent:@"gaborOn" withData:[gabor gaborData]];
					break;
				case kDotsStim:
					[[task dataDoc] putEvent:@"dotsOn" withData:[dots dotsData]];
					break;
			}
		}
	}
	
	glClear(GL_COLOR_BUFFER_BIT);
	
	[fixSpot draw];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];

	switch (stimType) {
		case kGaborStim:
		default:
			[[task dataDoc] putEvent:@"gaborOff" withData:[gabor gaborData]];
			break;
		case kDotsStim:
			[[task dataDoc] putEvent:@"dotsOff" withData:[dots dotsData]];
			break;
	}
	[digitalOut outputEvent:kPlexonVisualStimOff withData:0xFFF]; 
	stimulusOn = NO;
    [threadPool release];
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

- (void)stopStimulus {
	
	if (stimulusOn) {
		stopStimulus = YES;
	}
}

@end
