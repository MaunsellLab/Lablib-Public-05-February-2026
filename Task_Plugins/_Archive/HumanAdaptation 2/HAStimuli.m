/*
HAStimuli.m
Stimulus generation for HumanAdaptation
March 29, 2003 JHRM
*/

#import "HA.h"
#import "HAStimuli.h"
#import "UtilityFunctions.h"
#import <QuartzCore/QuartzCore.h>
#import <ApplicationServices/ApplicationServices.h>

#define kPaddingMS				0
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

NSString *stimulusMonitorID = @"HumanAdaptation Stimulus";
static BOOL		leftButtonDown = NO;
static BOOL 	rightButtonDown = NO;
NSArray	*categories;
	
@implementation HAStimuli

- (void)backupImageDoneTable {
	
	short indexImg1, indexImg2;
	
	for (indexImg1 = 0; indexImg1 < kMaxImageStims; indexImg1++) {
		for (indexImg2 = 0; indexImg2 < kMaxImageStims + 1; indexImg2++) {
			lastImageDoneTable[indexImg1][indexImg2] = imageDoneTable[indexImg1][indexImg2];
		}
	}
	lastImageTrialsDone = imageTrialsDone;
}

/*
- (void)backupTargetDoneTable {
	
	short indexImg;
	
	for (indexImg = 0; indexImg < kMaxImageTargets; indexImg++) {
		lastTargetDoneTable[indexImg] = targetDoneTable[indexImg];
	}
	lastTargetTrialsDone = targetTrialsDone;
}
*/

- (void) dealloc;
{
	NSArray *imageKeys;
	NSString *key;
	NSEnumerator *enumerator;
	
	imageKeys = [NSArray arrayWithObjects:HAAzimuthDegKey, HAElevationDegKey , 
						HADirectionDegKey, HASizeDegKey, nil];

	enumerator = [imageKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]];
	}

	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[fixTargets release];
	[fixSpot release];
	[imageStim release];
	[testImageStimObjects release];
	[controlImageStimObjects release];
	[imageTargetObjects release];
	[categoryObjects release];
	[testImageObjects release];
	[controlImageObjects release];
	[targetObjects release];
    [super dealloc];
}

// Turn on the fixation targets.  This is the only OpenGL drawing we do other than running the stimulus
// sequence.  We must make sure that we don't ever clobber the stimulus sequence. 

- (void)displayFixTargets {

	/*if (stimulusOn) {
		return;
	}*/
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
    glClear(GL_COLOR_BUFFER_BIT);
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (DisplayParam *)displayParameters {

	return &display;
}

- (void) doStimulusPresentation {

    NSAutoreleasePool *threadPool;
    long frame, stimFrames;
	NSSize displayDeg;
	short targetImageCount, imageCount, testCount;
	long targetOnFrames;
	long imageStimPeriodFrames, imageStimDurFrames, paddingPeriodFrames;
	double frameRate;
	NSSize imageStimSize;
//	short indexImg;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset]; 
	
// Set up the calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
	
	frameRate = ((display.frameRateHz > 0) ? display.frameRateHz : 60.0);
	stimFrames = durationMS / 1000.0 * frameRate;
	displayDeg = [[[task stimWindow] displays] displaySizeDeg:[[task stimWindow] displayIndex]];
	
// Initialize the image stimuli/target

	imageStimPeriodFrames = frameRate / [[task defaults] floatForKey: HAStimulationHzKey];
	imageStimDurFrames = imageStimPeriodFrames * MIN([[task defaults] integerForKey:HAStimulationDutyKey] / 100.0, 1.0);
	paddingPeriodFrames = kPaddingMS / 1000.0 * frameRate;
//	validImageStimCountOneTrial = 0;
	imageStimSize = [[task stimWindow] pixSizeFromDegSize:NSMakeSize(1, 1)];
	imageCount = 0;
	targetImageCount = trial.targetCount;
	targetOnFrames = frameRate * targetImageCount / [[task defaults] floatForKey: HAStimulationHzKey];
	
	[imageStim store];
	glClear(GL_COLOR_BUFFER_BIT);
	[self backupImageDoneTable];
//	[self backupTargetDoneTable];
	targetPresented = NO;

//	oneTest = NO;
	testCount = rand() % (targetImageCount - 1);
	[imageStim setAzimuthDeg:[[task defaults] floatForKey:HAAzimuthDegKey]];
	[imageStim setSizeDeg:[[task defaults] floatForKey:HASizeDegKey]];
	for (frame = 0; frame < stimFrames; frame++) {
	
// The interval stops running if press button before target apprears
		//NSLog(@"oneTest %d", oneTest);
		intervalStop = NO;
		if (!intervalStop) { 
			[fixSpot draw];

// Set the image stim/target on or off
			if ((frame % imageStimPeriodFrames) == 0) {
				//NSLog(@"image count %d, test count %d", imageCount, testCount);
				if (imageCount == targetImageCount) {
					[self selectImageTarget];
					[[task dataDoc] putEvent:@"targetTime"];
					targetPresented = YES;
				}
				else if(imageCount == testCount) {
					[self selectTestImages];
					[[task dataDoc] putEvent:@"testStartTime"];
					[digitalOut outputEvent:kDigitOutTestStartEvent withData:kDigitOutTestStartData];
				} 
				else if(imageCount == testCount + 1) {
					[imageStim setImageStim:nextFile];
					currentStimParams.imageIndex = afterTestIndex;
					imageDoneTable[stimIndex1][stimIndex2] = YES;
					if (testOne) {
						currentStimParams.type = 1;   // The type is 1 if the stim is test.
					} else {
						currentStimParams.type = -1;   // The type is -1 if the stim is control.
					}
				}
				else {
					[self selectControlImages];
				}
				[[task dataDoc] putEvent:@"stimulusOn" withData:&frame];
				[[task dataDoc] putEvent:@"stimulusOnTime"];
				[digitalOut outputEvent:kDigitOutStimOnEvent withData:kDigitOutStimOnData];
					//imageOneTrialDone++;
					//imageDoneTableOneTrial[stimIndex] = YES;
				[[task dataDoc] putEvent:@"stim" withData:&currentStimParams];
				[digitalOut outputEvent:kDigitOutImageIndexEvent withData:currentStimParams.imageIndex];
				imageCount++;
			}
			
// Get the stim off time

			if (((frame + 1) % imageStimPeriodFrames) == 0) {
				[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];
				[[task dataDoc] putEvent:@"stimulusOffTime"];
				[digitalOut outputEvent:kDigitOutStimOffEvent withData:kDigitOutStimOffData];
			}
								
// Draw/rease the image
		
			if ((frame % imageStimPeriodFrames) >= 0 && (frame % imageStimPeriodFrames) < imageStimDurFrames) {
				[fixSpot draw];
				[imageStim drawImage];
			}
			else if ((frame % imageStimPeriodFrames) >= imageStimDurFrames && 
						(frame % imageStimPeriodFrames) <= (imageStimPeriodFrames - 1)) {
				[fixSpot draw];
				[imageStim erease];
			}
			[[NSOpenGLContext currentContext] flushBuffer];
			glFinish();
			[monitor recordEvent];
		}
		else {
			stimFrames = frame;
		}
    }
	if ((frame % imageStimPeriodFrames) != 0) {
		[[task dataDoc] putEvent:@"stimulusOff" withData:&frame];
		[[task dataDoc] putEvent:@"stimulusOffTime"];
		[digitalOut outputEvent:kDigitOutStimOffEvent withData:kDigitOutStimOffData];
	}
//	imageDoneTable[stimIndex1][stimIndex2] = YES;
	imageTrialsDone++;
//	validImageStimCountOneTrial++;
	[imageStim restore];
	targetPresented = NO;
	imageCount++;
	
// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
	[fixTargets makeObjectsPerformSelector:@selector(draw)];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
	
	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

    [threadPool release];
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (void)getStimDuration:(long)stimDurationMS type:(long)stimType{

	durationMS = stimDurationMS;
	imageStimType = stimType;
	
/*
	if (!imageStimSaved) {
		[self saveImageStimName];
		imageStimSaved = YES;
	}
	if (!imageTargetSaved) {
		[self saveImageTargetName];
		imageTargetSaved = YES;
	}
*/
	/*if (stimulusOn) {
		return;
	}
	stimulusOn = YES;*/
   [NSThread detachNewThreadSelector:@selector(doStimulusPresentation) toTarget:self
				withObject:nil];
}

- (void)getTestImages {

	int result;
	short i, count; //, type;
	NSString *aFile; //, *aName, *allNames = @"";
	//char *idString;
	NSArray *listItems; 
	NSArray *fileTypes = [NSArray arrayWithObject:@"jpg"];
    NSOpenPanel *oPanel = [NSOpenPanel openPanel];
	
	[oPanel setAllowsMultipleSelection:YES];
	[oPanel setCanChooseDirectories: NO];
    result = [oPanel runModalForDirectory:NSHomeDirectory()
                    file:nil types:fileTypes];
	if (result == NSOKButton) {
		NSArray	*filesToOpen = [oPanel filenames];
		count = [filesToOpen count];
		for (i = 0; i < count; i++) {
			aFile = [filesToOpen objectAtIndex:i];
			[testImageStimObjects addObject: aFile];

// Get the file names and category
			
			listItems = [aFile componentsSeparatedByString:@"/"];
			aFile = [listItems objectAtIndex: [listItems count] - 1];
			aFile = [aFile stringByDeletingPathExtension];
			[testImageObjects addObject: aFile];
			//aFile = [listItems objectAtIndex: [listItems count] - 2];
			//[categoryAllObjects addObject: aFile];
			
/*
			if (i < (count - 1)) {
				aFile = [aFile stringByAppendingString:@", "];
			}
			allNames = [allNames stringByAppendingString:aFile];
*/
		}
		//NSRunAlertPanel(@"HAStimuli:", @"%d images have been selected in all.",@"OK",nil,nil,[controlImageObjects count]);
		[[task defaults] setInteger:[testImageObjects count] forKey:HATestImagesLoadedKey];
		
/*		
		if (allNames != nil) {
			char *idString = (char *)[allNames cString];
			[[task dataDoc] putEvent:@"imageNames" withData:idString lengthBytes:strlen(idString)];
		}
*/
		aFile = [filesToOpen objectAtIndex:0];
		listItems = [aFile componentsSeparatedByString:@"/"];
		aFile = [listItems objectAtIndex: [listItems count] - 2];
		[categoryObjects addObject: aFile];
		//char *idString = (char *)[aFile cString];
		//[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
	}
}

- (void)getControlImages {

	int result;
	short i, count; //, type;
	NSString *aFile; //, *aName, *allNames = @"";
	//char *idString;
	NSArray *listItems; 
	NSArray *fileTypes = [NSArray arrayWithObject:@"jpg"];
    NSOpenPanel *oPanel = [NSOpenPanel openPanel];
	
	[oPanel setAllowsMultipleSelection:YES];
	[oPanel setCanChooseDirectories: NO];
    result = [oPanel runModalForDirectory:NSHomeDirectory()
                    file:nil types:fileTypes];
	if (result == NSOKButton) {
		NSArray	*filesToOpen = [oPanel filenames];
		count = [filesToOpen count];
		for (i = 0; i < count; i++) {
			aFile = [filesToOpen objectAtIndex:i];
			[controlImageStimObjects addObject: aFile];

// Get the file names and category
			
			listItems = [aFile componentsSeparatedByString:@"/"];
			aFile = [listItems objectAtIndex: [listItems count] - 1];
			aFile = [aFile stringByDeletingPathExtension];
			[controlImageObjects addObject: aFile];
			//aFile = [listItems objectAtIndex: [listItems count] - 2];
			//[categoryAllObjects addObject: aFile];
			
/*
			if (i < (count - 1)) {
				aFile = [aFile stringByAppendingString:@", "];
			}
			allNames = [allNames stringByAppendingString:aFile];
*/
		}
		//NSRunAlertPanel(@"HAStimuli:", @"%d images have been selected in all.",@"OK",nil,nil,[controlImageObjects count]);
		[[task defaults] setInteger:[controlImageObjects count] forKey:HAControlImagesLoadedKey];
		
/*		
		if (allNames != nil) {
			char *idString = (char *)[allNames cString];
			[[task dataDoc] putEvent:@"imageNames" withData:idString lengthBytes:strlen(idString)];
		}
*/
		aFile = [filesToOpen objectAtIndex:0];
		listItems = [aFile componentsSeparatedByString:@"/"];
		aFile = [listItems objectAtIndex: [listItems count] - 2];
		[categoryObjects addObject: aFile];
		//char *idString = (char *)[aFile cString];
		//[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
	}

/*
	type = [[task defaults] integerForKey:HAStimTypeKey];
	count = [imageObjects count];
	if ((type == kSelectStimulus && count == [[task defaults] integerForKey:HAImageStimsKey]) || 
			(type == kInvarStimulus && count == [[task defaults] integerForKey:HAInvarStimsKey])) {
	
// Store the image names
	
		for (i = 0; i < count; i++) {
			aName = [imageObjects objectAtIndex:i];
			if (i < (count - 1)) {
				aName = [aName stringByAppendingString:@", "];
			}
			allNames = [allNames stringByAppendingString:aName];
		}
		if (allNames != nil) {
			idString = (char *)[allNames cString];
			[[task dataDoc] putEvent:@"imageNames" withData:idString lengthBytes:strlen(idString)];
		}

// Store the category names
		if ((type == kSelectStimulus && [targetObjects count] == [[task defaults] integerForKey:HAImageTargetsKey]) ||
				(type == kInvarStimulus && [targetObjects count] == [[task defaults] integerForKey:HAInvarTargetsKey])){
			allNames = @"";
			count = [categoryObjects count];
			for (i = 0; i < count; i++) {
				aName = [categoryObjects objectAtIndex:i];
				if (i < (count - 1)) {
					aName = [aName stringByAppendingString:@", "];
				}
				allNames = [allNames stringByAppendingString:aName];
			}
			if (allNames != nil) {
				idString = (char *)[allNames cString];
				[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
			}
		}
	}	
*/
}

- (void)getImageTarget {
	
	//char *idString;
	short count, i; //, type;
	int result;
	NSString *aFile; //, *aName, *allNames = @"";
	NSArray *listItems; 
	NSArray *fileTypes = [NSArray arrayWithObject:@"jpg"];
    NSOpenPanel *oPanel = [NSOpenPanel openPanel];
	
	[oPanel setAllowsMultipleSelection:YES];
    result = [oPanel runModalForDirectory:NSHomeDirectory()
                    file:nil types:fileTypes];
    if (result == NSOKButton) {
		NSArray	*filesToOpen = [oPanel filenames];
		count = [filesToOpen count];
		for (i = 0; i < count; i++) {
			aFile = [filesToOpen objectAtIndex:i];
			[imageTargetObjects addObject: aFile];
			
			listItems = [aFile componentsSeparatedByString:@"/"];
			aFile = [listItems objectAtIndex: [listItems count] - 1];
			aFile = [aFile stringByDeletingPathExtension];
			[targetObjects addObject: aFile];
			//aFile = [listItems objectAtIndex: [listItems count] - 2];
			//[categoryAllObjects addObject: aFile];
/*			
			if (i < (count - 1)) {
				aFile = [aFile stringByAppendingString:@", "];
			}
			allNames = [allNames stringByAppendingString:aFile];
*/
		}
		aFile = [filesToOpen objectAtIndex:0];
		listItems = [aFile componentsSeparatedByString:@"/"];
		aFile = [listItems objectAtIndex: [listItems count] - 2];
		[categoryObjects addObject: aFile];
		//NSRunAlertPanel(@"HAStimuli:", @"%d targets have been selected in all.",@"OK",nil,nil,[targetObjects count]);
		if ([[task defaults] integerForKey:HAStimTypeKey] == kSelectStimulus) {
			[[task defaults] setInteger:[targetObjects count] forKey:HAImageTargetsLoadedKey];
		} else {
			[[task defaults] setInteger:[targetObjects count] forKey:HAInvarTargetsLoadedKey];
		}
		
/*		
		if (allNames != nil) {
			char *idString = (char *)[allNames cString];
			[[task dataDoc] putEvent:@"targetNames" withData:idString lengthBytes:strlen(idString)];
		}
*/
	}

/*
	type = [[task defaults] integerForKey:HAStimTypeKey];
	count = [targetObjects count];
	if ( (type == kSelectStimulus && count == [[task defaults] integerForKey:HAImageTargetsKey]) ||
			(type == kInvarStimulus && count == [[task defaults] integerForKey:HAInvarTargetsKey])) {

// Store the target names

		count = [targetObjects count];
		for (i = 0; i < count; i++) {
			aName = [targetObjects objectAtIndex:i];
			if (i < (count - 1)) {
				aName = [aName stringByAppendingString:@", "];
			}
			allNames = [allNames stringByAppendingString:aName];
		}
		if (allNames != nil) {
			idString = (char *)[allNames cString];
			[[task dataDoc] putEvent:@"targetNames" withData:idString lengthBytes:strlen(idString)];
		}
		
// Store the category names
		if ((type == kSelectStimulus && [imageObjects count] == [[task defaults] integerForKey:HAImageStimsKey]) || 
					(type == kInvarStimulus && [imageObjects count] == [[task defaults] integerForKey:HAInvarStimsKey])) {
			allNames = @"";
			count = [categoryObjects count];
			for (i = 0; i < count; i++) {
				aName = [categoryObjects objectAtIndex:i];
				if (i < (count - 1)) {
					aName = [aName stringByAppendingString:@", "];
				}
				allNames = [allNames stringByAppendingString:aName];
			}
			if (allNames != nil) {
				idString = (char *)[allNames cString];
				[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
			}
		}
	}
*/
}

- (void)getGrayscaledImages {
	
	int i, countStims, countTargets;
	
	countStims = [controlImageStimObjects count];
	countTargets = [imageTargetObjects count];
	
	LLProgressIndicator *progress = [[LLProgressIndicator alloc] init];
	[progress setMaxValue:countStims + countTargets];
	[progress setText:@"Converting to Grayscale Images and Saving Them"];
	[progress showWindow:self];
	//autoreleasePool = [[NSAutoreleasePool alloc] init];
	//session = [NSApp beginModalSessionForWindow:[progress window]];
	//aborted = NO;
	
	for (i = 0; i < countStims; i++) {
/*
		[progress setDoubleValue:i];				// set progress bar
		if (([NSApp runModalSession:session] != NSRunContinuesResponse) ||
							[progress cancelled]) {
			aborted = YES;
			break;
		}
*/
		NSString *aFile = [controlImageStimObjects objectAtIndex:i];
		[self getBitMap:aFile];
	}
	
	for (i = 0; i < countTargets; i++) {
/*
		[progress setDoubleValue:i+countStims];				// set progress bar
		if (([NSApp runModalSession:session] != NSRunContinuesResponse) ||
							[progress cancelled]) {
			aborted = YES;
			break;
		}*/
		NSString *aFile = [imageTargetObjects objectAtIndex:i];
		[self getBitMap:aFile];
	}
	[progress close];
	[progress release];
}

- (void)getScrambledImages {
	
	int i, countStims, countTargets;
	
	countStims = [controlImageStimObjects count];
	countTargets = [imageTargetObjects count];
	
	LLProgressIndicator *progress = [[LLProgressIndicator alloc] init];
	[progress setMaxValue:countStims + countTargets];
	[progress setText:@"Scrambling Images and Saving Them"];
	[progress showWindow:self];
	//autoreleasePool = [[NSAutoreleasePool alloc] init];
	//session = [NSApp beginModalSessionForWindow:[progress window]];
	//aborted = NO;
	
	for (i = 0; i < countStims; i++) {
		NSString *aFile = [controlImageStimObjects objectAtIndex:i];
		[self scrambleImage:aFile];
	}
	
	for (i = 0; i < countTargets; i++) {
		NSString *aFile = [imageTargetObjects objectAtIndex:i];
		[self scrambleImage:aFile];
	}
	[progress close];
	[progress release];
}


- (void)getBitMap:(NSString*)filePath {
	
	int x, y, w, h;
		
	if(!filePath)
		return;

// Get raw bitmap data from the NSImage
	
	NSImage	*currentImage = [[NSImage alloc] initWithContentsOfFile:filePath];
	NSSize imageSize = [currentImage size];
	[currentImage lockFocus];
			NSBitmapImageRep *bmpRep = [[[NSBitmapImageRep alloc] initWithFocusedViewRect:
                        NSMakeRect(0,0,imageSize.width,imageSize.height)] autorelease];
 	[currentImage unlockFocus];

// Get the grayscale bitmap
	
	w = [bmpRep pixelsWide];
	h = [bmpRep pixelsHigh];
	NSImage	*grayImage = [[NSImage alloc] initWithSize:NSMakeSize(w,h)];
	NSBitmapImageRep *grayBmpRep = [[[NSBitmapImageRep alloc] 
                    initWithBitmapDataPlanes:NULL
                    pixelsWide:w 
                    pixelsHigh:h 
                    bitsPerSample:8 
                    samplesPerPixel:1
                    hasAlpha:NO
                    isPlanar:NO
                    colorSpaceName:NSCalibratedWhiteColorSpace
                    bytesPerRow:0 
                    bitsPerPixel:0] autorelease];
					
	//unsigned char *srcData = [bmpRep bitmapData];
    //unsigned char *destData = [grayBmpRep bitmapData];
    //unsigned char *p1, *p2;
    //int n = [bmpRep bitsPerPixel] / 8;
	unsigned int pixel[4];
	unsigned int pixelGrayscale[1];

    for ( y = 0; y < h; y++ ) {
        for ( x = 0; x < w; x++ ) {
            //p1 = srcData + 3 * (y * w + x);       
            //   p2 = destData + y * w + x;
            
            //p2[0] = (unsigned char)rint((p1[0] + p1[1] + p1[2]) / 3);
			
			[bmpRep getPixel:pixel atX:x y:y];
			pixelGrayscale[0] = (int)((0.3*(double)pixel[0] + 0.59*(double)pixel[1] + 0.11*(double)pixel[2]));
            [grayBmpRep setPixel:pixelGrayscale atX:x y:y];
        }
    }
    
    [grayImage addRepresentation:grayBmpRep];
	
// Save the grayscle image
	NSString *grayscalePartial = @"Grayscale.jpg";
	NSString *filePathNoExt = [filePath stringByDeletingPathExtension];
	NSString *grayscalePath = [filePathNoExt stringByAppendingString:grayscalePartial];
	NSArray *representations = [grayImage representations];;
	NSData *bitmapData = [NSBitmapImageRep representationOfImageRepsInArray:representations 
				usingType:NSJPEGFileType properties:nil];
	[bitmapData writeToFile:grayscalePath atomically:YES];
}

- (void)scrambleImage:(NSString*)filePath {
	
	int i, j, x, y, w, h, randValue[1000], randIndex[1000], countBigger;
	int bx, by, vx, vy, vxr, vyr, oldPixX, oldPixY, newPixX, newPixY;
	int gridN = 8;
		
	if(!filePath)
		return;

// Get raw bitmap data from the NSImage
	
	NSImage	*currentImage = [[NSImage alloc] initWithContentsOfFile:filePath];
	NSSize imageSize = [currentImage size];
	[currentImage lockFocus];
			NSBitmapImageRep *bmpRep = [[[NSBitmapImageRep alloc] initWithFocusedViewRect:
                        NSMakeRect(0,0,imageSize.width,imageSize.height)] autorelease];
			NSBitmapImageRep *scrambleBmpRep = [[[NSBitmapImageRep alloc] initWithFocusedViewRect:
                        NSMakeRect(0,0,imageSize.width,imageSize.height)] autorelease];
	[currentImage unlockFocus];
	
// Get the scrambled bitmap
	
	w = [bmpRep pixelsWide];
	h = [bmpRep pixelsHigh];
	NSImage	*scrambleImage = [[NSImage alloc] initWithSize:NSMakeSize(w,h)];
	//NSBitmapImageRep *scrambleBmpRep = [[[NSBitmapImageRep alloc] initWithFocusedViewRect:
    //                    NSMakeRect(0,0,imageSize.width,imageSize.height)] autorelease];
					
	unsigned int pixel[4];
	bx = floor(w/gridN);
	by = floor(h/gridN);
	for (i = 0; i < gridN*gridN; i++) {
		randValue[i] = rand();
	}
	
	for (i = 0; i < gridN*gridN; i++) {
		countBigger = 0;
		for (j = 0; j < gridN*gridN; j++) {
			if (randValue[i] > randValue[j]) {
				countBigger++;
			}
		}
		randIndex[i] = countBigger;
	}
	
	for (i = 0; i < gridN*gridN; i++) {
		vy = floor(i/gridN);
		vx = i - vy*gridN;
		vyr = floor(randIndex[i]/gridN);
		vxr = randIndex[i] - vyr*gridN;
		for ( y = 0; y < by; y++ ) {
			for ( x = 0; x < bx; x++ ) {
				oldPixX = vxr * bx + x;
				oldPixY = vyr * by + y;
				newPixX = vx * bx + x;
				newPixY = vy * by + y;
				[bmpRep getPixel:pixel atX:oldPixX y:oldPixY];
				[scrambleBmpRep setPixel:pixel atX:newPixX y:newPixY];
			}
		}
	}
  
    [scrambleImage addRepresentation:scrambleBmpRep];
	
// Save the scrambled image
	NSString *scrambledPartial = @"Scrambled.jpg";
	NSString *filePathNoExt = [filePath stringByDeletingPathExtension];
	NSString *scramblePath = [filePathNoExt stringByAppendingString:scrambledPartial];
	NSArray *representations = [scrambleImage representations];;
	NSData *bitmapData = [NSBitmapImageRep representationOfImageRepsInArray:representations 
				usingType:NSJPEGFileType properties:nil];
	[bitmapData writeToFile:scramblePath atomically:YES];
}

- (Stimulation )getStimParams {

	return currentStimParams;
}


- (id)init;
{
	NSArray *imageKeys;
	NSEnumerator *enumerator;
	NSString *key;
	
	if (!(self = [super init])) {
		return nil;
	}
	display = [[[task stimWindow] displays] displayParameters:[[task stimWindow] displayIndex]];	
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID 
					description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / display.frameRateHz];
	
// Create and initialize a image
	imageKeys = [NSArray arrayWithObjects:HAAzimuthDegKey, HAElevationDegKey , 
						HADirectionDegKey, HASizeDegKey, nil];
	imageStim = [[HAImageStim alloc] init];
	[imageStim setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	
	enumerator = [imageKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[imageStim setValue:[[task defaults] valueForKey:key] 
			forKey:[LLTextUtil stripPrefixAndDecapitalize:key prefix:@"HA"]];
	}
	[self resetImageDoneTable];
//	[self resetTargetDoneTable];
	
// Create and initialize a fixation point
	fixSpot = [[LLFixTarget alloc] init];
	fixTargets = [[NSArray alloc] initWithObjects:fixSpot, nil];

// initialize the image arrarys
	testImageStimObjects = [[NSMutableArray alloc] init];
	controlImageStimObjects = [[NSMutableArray alloc] init];
	imageTargetObjects = [[NSMutableArray alloc] init];
	categoryObjects = [[NSMutableArray alloc] init];
	testImageObjects = [[NSMutableArray alloc] init];
	controlImageObjects = [[NSMutableArray alloc] init];
	targetObjects = [[NSMutableArray alloc] init];

// Register for notifications about changes to the gabor settings

	enumerator = [imageKeys objectEnumerator];
	while ((key = [enumerator nextObject]) != nil) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self 
			forKeyPath:[NSString stringWithFormat:@"values.%@", key]
			options:NSKeyValueObservingOptionNew context:nil];
	}	
	
	return self;
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

// Respond to changes in the gabor parameters

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {

	NSString *key, *imageKey;
	id value;

	key = [keyPath pathExtension];
	imageKey = [LLTextUtil stripPrefixAndDecapitalize:key prefix:@"HA"];
	value = [[task defaults] valueForKey:key];				// all gabor values are floats
	if ([value floatValue] != [[imageStim valueForKey:imageKey] floatValue]) {
		[imageStim setValue:value forKey:imageKey]; 
		//[[task dataDoc] putEvent:@"image" withData:(char *)[imageStim imageStimData]];
		requestReset();
	}
}

- (void)recoverImageDoneTable {

	short indexImg1, indexImg2;
	
	for (indexImg1 = 0; indexImg1 < kMaxImageStims; indexImg1++) {
		for (indexImg2 = 0; indexImg2 < kMaxImageStims + 1; indexImg2++) {
			imageDoneTable[indexImg1][indexImg2] = lastImageDoneTable[indexImg1][indexImg2];
		}
	}
	imageTrialsDone = lastImageTrialsDone;
}

/*
- (void)recoverTargetDoneTable {

	short indexImg;
	
	for (indexImg = 0; indexImg < kMaxImageTargets; indexImg++) {
		targetDoneTable[indexImg] = lastTargetDoneTable[indexImg];
	}
	targetTrialsDone = lastTargetTrialsDone;
}
*/

- (void)removeImages {
	
	[testImageStimObjects removeAllObjects];
	[controlImageStimObjects removeAllObjects];
	[imageTargetObjects removeAllObjects];
	[controlImageObjects removeAllObjects];
	[testImageObjects removeAllObjects];
	[targetObjects removeAllObjects];
	[categoryObjects removeAllObjects];
	//[categoryAllObjects removeAllObjects];
}

- (void)removeControlImages {
	
	[controlImageStimObjects removeAllObjects];
	[controlImageObjects removeAllObjects];
	//[categoryObjects removeAllObjects];
}

- (void)removeTargetImages {
	
	[imageTargetObjects removeAllObjects];
	[targetObjects removeAllObjects];
//	[categoryObjects removeAllObjects];
}

- (void)removeTestImages {
	
	[testImageStimObjects removeAllObjects];
	[testImageObjects removeAllObjects];
//	[categoryObjects removeAllObjects];
}

- (void) requestControlImagesReset {
	
	[self removeControlImages];
	[[task defaults] setInteger:0 forKey:HAControlImagesLoadedKey];
}

- (void) requestTargetImagesReset {
	
	[self removeTargetImages];
	[[task defaults] setInteger:0 forKey:HAImageTargetsLoadedKey];
}

- (void) requestTestImagesReset {
	
	[self removeTestImages];
	[[task defaults] setInteger:0 forKey:HATestImagesLoadedKey];
}

- (void)resetImageDoneTable {
	
	short indexImg1, indexImg2;
	
	for (indexImg1 = 0; indexImg1 < kMaxImageStims; indexImg1++) {
		for (indexImg2 = 0; indexImg2 < kMaxImageStims + 1; indexImg2++) {
			imageDoneTable[indexImg1][indexImg2] = NO;
		}
	}
	imageTrialsDone = 0;
}

/*
- (void)resetTargetDoneTable {
	
	short indexImg;
	
	for (indexImg = 0; indexImg < kMaxImageTargets; indexImg++) {
		targetDoneTable[indexImg] = NO;
	}
	targetTrialsDone = 0;
}
*/

- (BOOL)responseButtonDown;
{
	BOOL buttonDown = NO;
	
	if (leftButtonDown) {
		buttonDown = YES;
		leftButtonDown = NO;
	}
	if (rightButtonDown) {
		buttonDown = YES;
		rightButtonDown = NO;
	}
	return buttonDown;
}

- (void)saveImageStimName;
{
	short i, count;
	NSString *aName, *allNames = @"";
	char *idString;
	

// Store the test image names
	
	count = [testImageObjects count];
	for (i = 0; i < count; i++) {
		aName = [testImageObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"testImageNames" withData:idString lengthBytes:strlen(idString)];
	}
	
// Store the control image names
	
	count = [controlImageObjects count];
	allNames = @"";
	for (i = 0; i < count; i++) {
		aName = [controlImageObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"controlImageNames" withData:idString lengthBytes:strlen(idString)];
	}
	

// Store the category names
/*
		if ((type == kSelectStimulus && [targetObjects count] == [[task defaults] integerForKey:HAImageTargetsKey]) ||
				(type == kInvarStimulus && [targetObjects count] == [[task defaults] integerForKey:HAInvarTargetsKey])){
			allNames = @"";
			count = [categoryObjects count];
			for (i = 0; i < count; i++) {
				aName = [categoryObjects objectAtIndex:i];
				if (i < (count - 1)) {
					aName = [aName stringByAppendingString:@", "];
				}
				allNames = [allNames stringByAppendingString:aName];
			}
			if (allNames != nil) {
				idString = (char *)[allNames cString];
				[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
			}
		}
	}
*/
}

- (void)saveImageTargetName;
{
	char *idString;
	short count, i;
	NSString *aName, *allNames = @"";
	
// Store the target names

	count = [targetObjects count];
	for (i = 0; i < count; i++) {
		aName = [targetObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"targetNames" withData:idString lengthBytes:strlen(idString)];
	}
		
// Store the category names
/*		if ((type == kSelectStimulus && [imageObjects count] == [[task defaults] integerForKey:HAImageStimsKey]) || 
					(type == kInvarStimulus && [imageObjects count] == [[task defaults] integerForKey:HAInvarStimsKey])) {
			allNames = @"";
			count = [categoryObjects count];
			for (i = 0; i < count; i++) {
				aName = [categoryObjects objectAtIndex:i];
				if (i < (count - 1)) {
					aName = [aName stringByAppendingString:@", "];
				}
				allNames = [allNames stringByAppendingString:aName];
			}
			if (allNames != nil) {
				idString = (char *)[allNames cString];
				[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
			}
		}
	}
*/
}

- (void)setFixSpot:(BOOL)state {

	[fixSpot setState:state];
	if (state) {
		[fixSpot setOuterRadiusDeg:[[task defaults] floatForKey:HAFixSpotSizeDegKey]];
		[self displayFixTargets];
	}
}

- (void)selectTestImages {

	long tries, imageIndex1, imageIndex2;
	short levels, testImgs, controlImgs;
	StimParams *stimParams;
	NSString *aFile;
	
	stimParams = getStimParams();
	testImgs = stimParams->testImages;
	controlImgs = stimParams->controlImages;
	levels = stimParams->levels;

// check the number of selected images and the dialog number

	if (imageTrialsDone == levels) {
		[self resetImageDoneTable];
	}
	tries = 0;
			
// Randomly select a new image stimulus

	do {
		imageIndex1 = rand() % testImgs;
		imageIndex2 = rand() % (testImgs + 1);
	} while (imageDoneTable[imageIndex1][imageIndex2] == YES && tries++ < [[task defaults] integerForKey:HATriesKey] * kMaxImageStims);

// Get the image
	if ([testImageStimObjects count] >= testImgs) {
		aFile = [testImageStimObjects objectAtIndex:imageIndex1];
		[imageStim setImageStim:aFile];
	}
	if (imageIndex2 >= testImgs) {
		if ([controlImageStimObjects count] >= controlImgs) {
			afterTestIndex = rand()%controlImgs;
			nextFile = [controlImageStimObjects objectAtIndex:afterTestIndex];
			testOne = NO;
//			NSLog(@"IT IS NOT TEST");
//			[nextImageStim setImageStim:aFile];
		}
	}
	else if ([testImageStimObjects count] >= testImgs) {
		afterTestIndex = imageIndex2;
		nextFile = [testImageStimObjects objectAtIndex:afterTestIndex];
		testOne = YES;
//		NSLog(@"it is the test");
//		[nextImageStim setImageStim:aFile];
	}
	stimIndex1 = imageIndex1;
	stimIndex2 = imageIndex2;
	NSLog(@"stimindex1 %d, stimindex2 %d", 	stimIndex1, imageIndex2);
		
// Store the stim params
	currentStimParams.imageIndex = imageIndex1;
	currentStimParams.type = 1;   // The type is 1 if the stim is test.
}

- (void)selectControlImages {

	short tries, imageIndex;
	short imgs;
	StimParams *stimParams;
	NSString *aFile;
	
	stimParams = getStimParams();
	imgs = stimParams->controlImages;

	tries = 0;	
		
// Randomly select a new image stimulus
	imageIndex = rand() % imgs;
// Get the image
	if ([controlImageStimObjects count] >= imgs) {
		aFile = [controlImageStimObjects objectAtIndex:imageIndex];
		[imageStim setImageStim:aFile];
	}

// Store the stim params
	currentStimParams.imageIndex = imageIndex;
	currentStimParams.type = -1;   // The type is -1 if the stim is tcontrol.
}

- (void)selectImageTarget {
	
	StimParams *stimParams;
	NSString *aFile;
	short imageIndex, imgs;
	
	stimParams = getStimParams();
	imgs = stimParams->targets;
	
// Randomly select a new image target
	imageIndex = rand() % imgs;
	if ([imageTargetObjects count] >= imgs) {
		aFile = [imageTargetObjects objectAtIndex:imageIndex];
		[imageStim setImageStim:aFile];
	}
	currentStimParams.imageIndex = imageIndex;
	currentStimParams.type = 0;   // The type is 0 if the stim is target.
}

- (void)setLeftButtonDown {
	
	leftButtonDown = YES;
}

- (void)setRightButtonDown {
	
	rightButtonDown = YES;
}

/*
- (void)storeNames {

	int count, i;
	NSString *aName, *allNames = @"";
	char *idString;
	
// Store the image names
	
	count = [controlImageObjects count];
	for (i = 0; i < count; i++) {
		aName = [controlImageObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"imageNames" withData:idString lengthBytes:strlen(idString)];
	}
	
// Store the target names

	allNames = @"";
	count = [targetObjects count];
	for (i = 0; i < count; i++) {
		aName = [targetObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"targetNames" withData:idString lengthBytes:strlen(idString)];
	}

// Store the category names

	allNames = @"";
	count = [categoryObjects count];
	for (i = 0; i < count; i++) {
		aName = [categoryObjects objectAtIndex:i];
		if (i < (count - 1)) {
			aName = [aName stringByAppendingString:@", "];
		}
		allNames = [allNames stringByAppendingString:aName];
	}
	if (allNames != nil) {
		char *idString = (char *)[allNames cString];
		[[task dataDoc] putEvent:@"categoryNames" withData:idString lengthBytes:strlen(idString)];
	}
}
*/
- (BOOL)targetPresented;
{
	return targetPresented;
}

//- (short)validImageStimCount {
	
//	return validImageStimCountOneTrial;
//}

/*- (BOOL)stimulusOn;
{
	return stimulusOn;
}*/

@end
