//
//  HAChannelDataController.m
//  HumanAdaptation
//
//  Window with summary information about behavioral performance.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2005. All rights reserved.
//

#import "HA.h"

#define NoGlobals

#import "UtilityFunctions.h"
#import "HAChannelDataController.h"

#define kPlotHeightPix		150
#define kPlotWidthPix		150
#define kMarginPix			10
#define	kXTickSpacing		100
#define kHeightGap			50
#define kMinWindowWidth     350
#define kGuns				3

NSString *HABehaviorAutosaveKey = @"HABehaviorAutosave";
NSString *HABehaviorWindowVisibleKey = @"HABehaviorWindowVisible";
NSString *HABehaviorWindowZoomKey = @"HABehaviorWindowZoom";
NSString *HAChannel1DrawKey = @"HAChannel1Draw";
NSString *HAChannel2DrawKey = @"HAChannel2Draw";
NSString *HAChannel3DrawKey = @"HAChannel3Draw";
NSString *HAChannel4DrawKey = @"HAChannel4Draw";
NSString *HAChannel5DrawKey = @"HAChannel5Draw";
NSString *HAChannel6DrawKey = @"HAChannel6Draw";
NSString *HAChannel7DrawKey = @"HAChannel7Draw";
NSString *HAChannel8DrawKey = @"HAChannel8Draw";
NSString *HAChannel9DrawKey = @"HAChannel9Draw";
NSString *HAChannel10DrawKey = @"HAChannel10Draw";
NSString *HAChannel11DrawKey = @"HAChannel11Draw";
NSString *HAChannel12DrawKey = @"HAChannel12Draw";
NSString *HAChannel13DrawKey = @"HAChannel13Draw";
NSString *HAChannel14DrawKey = @"HAChannel14Draw";
NSString *HAChannel15DrawKey = @"HAChannel15Draw";
NSString *HAChannel16DrawKey = @"HAChannel16Draw";
NSString *HAChannelPlotMSKey = @"HAChannelPlotMS";
NSString *HAChannelPlotScaleKey = @"HAChannelPlotScale";
NSString *HABestNKey = @"HABestN";
NSString *HAWorstNKey = @"HAWorstN";
NSString *HAHIDRMSStartMSKey = @"HARMSStartMS";
NSString *HAHIDRMSEndMSKey = @"HARMSEndMS";

static float colorValues[][kGuns] = {
    {0.0, 0.0, 1.0},		// blue
    {0.0, 0.7, 0.0},		// green
    {0.9, 0.0, 0.0},		// red
    {0.7, 0.0, 0.7},		// purple
    {0.6, 0.4, 0.2},		// brown
    {0.0, 0.0, 0.0},		// black
    {0.5, 0.5, 0.5},		// gray
    {1.0, 0.5, 0.0},		// orange
	{0.0, 0.0, 0.3},		// dark blue
	{0.7, 0.7, 0.0},		// yellow green
	{0.3, 0.3, 0.0},		// dark gray
	{0.5, 0.2, 1.0},		// dark purple
	{0.2, 1.0, 0.4},		// light green
	{1.0, 0.2, 0.7},		// light purple
	{0.5, 1.0, 1.0},		// light blue
	{0.0, 0.7, 1.0},		// dark blue
};

@implementation HAChannelDataController

- (IBAction) changeZoom:(id)sender {

    long zoomValue;
    
    zoomValue = [[sender selectedCell] tag];
    [self setScaleFactor:zoomValue / 100.0];
    [[task defaults] setObject:[NSNumber numberWithInt:zoomValue] 
                forKey:HABehaviorWindowZoomKey];
}

- (void)checkParams {

	StimParams *pCurrent, *pLast;
	long indexImg;
	
	pCurrent = &stimParams;
	pLast = &lastStimParams;
	
	if (plotPointsLength == 0) {					// not initialized yet
		return;
	}
	if (plotPointsLength > kMaxPlotPoints) {
		plotPointsLength = kMaxPlotPoints;
	}
	if (pCurrent->levels != pLast->levels ||
				plotPointsLength != lastPlotPointsLength ||
				imageNameChange != lastImageNameChange) {
		[self makeLabels];
		for (indexImg = 0; indexImg < pCurrent->levels; indexImg++) {	
			[sampleChannelPlot[indexImg] setPoints:plotPointsLength];
		}
		[self positionPlots];
		pLast->levels = pCurrent->levels;
		lastPlotPointsLength = plotPointsLength;
		lastImageNameChange = imageNameChange;
		
// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw
/*
		if (stimType != lastStimType ||
					pCurrent->levels != pLast->levels ||
					plotPointsLength != lastPlotPointsLength ) {
			[self reset:[NSData data] eventTime:[NSNumber numberWithLong:nil]];
		}
*/
	}
}

- (void)dealloc {
	
	short channelIndex;
	long index;
	
    [indexImgOneTrial release];
	[imageStimOnMSOneTrial release];
	[xAxisLabelArray release];
	for (index = 0; index < [colors count]; index++) {
        [[colors objectAtIndex:index] release];
    }
	[colors release];
	for (channelIndex = 0; channelIndex < kChannels; channelIndex++) {
		[channelPointsOneTrial[channelIndex] release];
	}
	[super dealloc];
}

- (id) init {

    if ((self = [super initWithWindowNibName:@"HAChannelDataController"]) != nil) {
		//[self selectAllChannels];
 		[self setShouldCascadeWindows:NO];
        [self setWindowFrameAutosaveName:HABehaviorAutosaveKey];
		scaleFactor = 1.0;
		[self setDrawPlot];
        [self window];							// Force the window to load now
    }
    return self;
}

- (void)initColors {

    long c;
    NSColor *theColor;
	float alphaValue = 1.0;

    colors = [[NSMutableArray alloc] init];
    for (c = 0; c < sizeof(colorValues) / (sizeof(float) * kGuns); c++) {
        theColor = [NSColor colorWithDeviceRed:colorValues[c][0] green:colorValues[c][1] 
                        blue:colorValues[c][2] alpha:alphaValue];
        [theColor retain];
        [colors addObject:theColor];  
    }
}

- (void) selectAllChannels {
	
	[[task defaults] setBool:YES forKey:HAChannel1DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel2DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel3DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel4DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel5DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel6DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel7DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel8DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel9DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel10DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel11DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel12DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel13DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel14DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel15DrawKey];
	[[task defaults] setBool:YES forKey:HAChannel16DrawKey];
}

- (void) makeDurations {
	
	short indexImg;
	NSString *string;
	
	[xAxisLabelArray removeAllObjects];
	string = [NSString stringWithFormat:@"%d", 0];
	[xAxisLabelArray addObject:string];
	string = [NSString stringWithFormat:@"%d", 
				[[task defaults] integerForKey:HAChannelPlotMSKey]];
	[xAxisLabelArray addObject:string];
	for (indexImg = 0; indexImg < kMaxPlots; indexImg++) {	
		if (indexImg < stimParams.levels) {
			[sampleChannelPlot[indexImg] setXAxisTickLabels:xAxisLabelArray];
		}
	}
}

- (void) makeLabels {

    short indexImg, indexImg1, indexImg2;
	NSString *stringName1, *stringName2, *stringName;
	NSArray *listItems = nil;
	
/*
	[xAxisLabelArray removeAllObjects];
	string = [NSString stringWithFormat:@"%d", 0];
	[xAxisLabelArray addObject:string];
	string = [NSString stringWithFormat:@"%d", 
				[[task defaults] integerForKey:HAChannelPlotMSKey]];
	[xAxisLabelArray addObject:string];
*/
	[self makeDurations];
	if (stimNames != nil) {
		listItems = [stimNames componentsSeparatedByString:@", "];
	}
	for (indexImg1 = 0; indexImg1 < stimParams.testImages; indexImg1++) {
		for (indexImg2 = 0; indexImg2 < stimParams.testImages + 1; indexImg2++) {
			indexImg = indexImg2 + indexImg1 * (stimParams.testImages + 1);
			if (indexImg1 < [listItems count]) {
				stringName1 = [listItems objectAtIndex: indexImg1];
			}
			else {
				stringName1 = [NSString stringWithFormat:@"%s", "Other"];
			}
			if (indexImg2 < [listItems count]) {
				stringName2 = [listItems objectAtIndex: indexImg2];
			}
			else {
				stringName2 = [NSString stringWithFormat:@"%s", "Other"];
			}
			stringName = [stringName1 stringByAppendingString:@"&"];
			stringName = [stringName stringByAppendingString:stringName2];
			NSLog(@"index image %d", indexImg);
			[sampleChannelPlot[indexImg] setXAxisLabel:stringName];
		}
	}
	stimNames = nil;
}

- (void)positionPlots {

	short indexImg;
	short row, column;
	short plotRows, kPlots;
	long displayedPlots, levels;
	
	levels = stimParams.levels;
	displayedPlots = MIN(levels, kMaxPlots);
	kPlots = 10;
	//kViewWidthPix = kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix;

// Position the plots
	if (levels < kPlots) {
		kPlots = levels;
	}
	plotRows = (ceil(displayedPlots / (double)kPlots));
	contentWidthPix = (kPlots * kPlotWidthPix + (kPlots + 1) * kMarginPix);
	contentHeightPix = (kPlotHeightPix * plotRows + (plotRows + 1) * kMarginPix);
	for (indexImg = 0; indexImg < kMaxPlots; indexImg++) {	
		if (indexImg < levels) {
			row = indexImg / kPlots;
			column = indexImg % kPlots;
			[sampleChannelPlot[indexImg] setFrameOrigin:NSMakePoint(kMarginPix + column * (kPlotWidthPix + kMarginPix), 
					kMarginPix + row * (kPlotHeightPix + kMarginPix))];
			[sampleChannelPlot[indexImg] hide: NO];
			//[sampleChannelPlot[indexAzi * mappingParams.elevations + indexEle] setNeedsDisplay:YES];
		}
		else {
			[sampleChannelPlot[indexImg] hide:YES];
		}
	}

	// Set the window to the correct size for the new number of rows and columns, forcing a 
	// re-draw of all the exposed plots.

	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	if (windowResize == YES) {
		[self setWindowMaxSize];
	}
}

- (void)positionZoomButton {

    NSRect scrollerRect, buttonRect;

    scrollerRect = [[scrollView horizontalScroller] frame];
    scrollerRect.size.width = [scrollView frame].size.width - scrollerRect.size.height - 8;
    NSDivideRect(scrollerRect, &buttonRect, &scrollerRect, 60.0, NSMaxXEdge);
    [[scrollView horizontalScroller] setFrame:scrollerRect];
    buttonRect.origin.y = kHeightGap;
    [zoomButton setFrame:buttonRect];
}

- (void)setScaleFactor:(double)factor {

    double delta;
  
    if (scaleFactor != factor) {
        delta = factor / scaleFactor;
        [[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(delta, delta)];
        scaleFactor = factor;
        [self positionZoomButton];
        [scrollView display];

// Limit the maximum size of the window.  
  
		[self setWindowMaxSize];
	}
}

- (void)setWindowMaxSize {

	NSWindow *window;
    NSRect scrollFrameRect, windowFrameRect, newWindowFrameRect;
	
	//NSLog(@"%@ doing setWindowMaxSize", self);
	window = [self window];
	scrollFrameRect.origin = NSMakePoint(0, 0);
	scrollFrameRect.size = [NSScrollView frameSizeForContentSize:
		NSMakeSize(((contentWidthPix >= kMinWindowWidth)? contentWidthPix : kMinWindowWidth) * scaleFactor, 
		(contentHeightPix + kHeightGap) * scaleFactor) 
		hasHorizontalScroller:YES hasVerticalScroller:YES 
		borderType:[scrollView borderType]];
	newWindowFrameRect = [NSWindow frameRectForContentRect:scrollFrameRect
			styleMask:[window styleMask]];
	windowFrameRect = [window frame];
	newWindowFrameRect = NSOffsetRect(newWindowFrameRect, windowFrameRect.origin.x, 
		NSMaxY(windowFrameRect) - newWindowFrameRect.size.height);
	[window setMaxSize:newWindowFrameRect.size];
	[window setFrame:newWindowFrameRect display:YES];
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification {

	[[task defaults] setObject:[NSNumber numberWithBool:YES] 
                forKey:HABehaviorWindowVisibleKey];
}

- (void) windowDidLoad {

    long index, level, count, defaultZoom, c;
	NSColor *theColor;
    NSRect maxScrollRect;
    
	documentView = [scrollView documentView];
	lastStimType = -1;
	lastScale = 0;
	lastImageNameChange = imageNameChange = -1;
	indexImgOneTrial = [[NSMutableArray alloc] init];
	imageStimOnMSOneTrial = [[NSMutableArray alloc] init];
	xAxisLabelArray = [[NSMutableArray alloc] init];
	//[self makeLabels];
	[self setChannelPlotValues];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
	[self initColors];

// Initialize the plot
	
	for (level = 0; level < kChannels; level++) {
		channelPointsOneTrial[level] = [[NSMutableArray alloc] init];
		for (index = 0; index < kMaxPlots; index++) {
			sampleChannelData[level][index] = [[[NSMutableArray alloc] init] autorelease];
		}
	}
	plotScaling = [[LLViewScale alloc] init];
    for (level = 0; level < kChannels; level++) {
		for (index = 0; index < kMaxPlots; index++) {
			for (count = 0; count < kMaxPlotPoints; count++) {
				[sampleChannelData[level][index] addObject:[[[LLNormDist alloc] init] autorelease]];
			}
		}
	}
	for (index = 0; index < kMaxPlots; index++) {
	
		sampleChannelPlot[index] = [[[HAPlotView alloc] initWithFrame:
		NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
		
		[sampleChannelPlot[index] hide:YES];
		for (c = 0; c < kChannels; c++) {
			theColor = [colors objectAtIndex:c];
			[sampleChannelPlot[index] addPlot:sampleChannelData[c][index] plotColor:theColor];
		}
/*		
		[sampleChannelPlot[index] addPlot:sampleChannelData[0][index] plotColor:[NSColor blackColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[1][index] plotColor:[NSColor blueColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[2][index] plotColor:[NSColor brownColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[3][index] plotColor:[NSColor cyanColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[4][index] plotColor:[NSColor greenColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[5][index] plotColor:[NSColor magentaColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[6][index] plotColor:[NSColor orangeColor]];
		[sampleChannelPlot[index] addPlot:sampleChannelData[7][index] plotColor:[NSColor redColor]];
*/		
		//[sampleChannelPlot[indexEle][indexAzi] setXAxisTickLabels:xAxisLabelArray];
		//[sampleChannelPlot[indexEle][indexAzi] setXAxisTickLabels:yAxisLabelArray];
		[sampleChannelPlot[index] setScale:plotScaling];
		[[sampleChannelPlot[index] scale] setAutoAdjustYMax:YES];
		[[sampleChannelPlot[index] scale] setAutoAdjustYMin:YES];
		[sampleChannelPlot[index] setHighlightXRangeColor:highlightColor];
		[documentView addSubview:sampleChannelPlot[index]];
	}
	[plotScaling release];		// retained by each LLPlotView
	plotHighlightIndex = -1;
	
// Set the zoomBotton properties
	[[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.
	
    maxScrollRect = [NSWindow contentRectForFrameRect:
        NSMakeRect(0, 0, [[self window] maxSize].width, [[self window] maxSize].height - kHeightGap)
        styleMask:[[self window] styleMask]];
	baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size 
            hasHorizontalScroller:YES hasVerticalScroller:YES
            borderType:[scrollView borderType]];
    
// Set to the default zoom.  This has to be done after setting baseMaxContentSize, 
// because setScaleFactor uses that

    defaultZoom = [[task defaults] integerForKey:HABehaviorWindowZoomKey];
    for (index = 0; index < [[zoomButton itemArray] count]; index++) {
        if ([[zoomButton itemAtIndex:index] tag] == defaultZoom) {
            [zoomButton selectItemAtIndex:index];
            [self setScaleFactor:defaultZoom / 100.0];
            break;
        }
    }
    //[self checkParams];
	
	//NSLog(@"%@ doing windowDidLoad", self);
	  
	[[self window] setFrameUsingName:HABehaviorAutosaveKey];			// Needed when opened a second time
    if ([[task defaults] boolForKey:HABehaviorWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }
    
    [self positionZoomButton];							// position zoom must be after visible
    [super windowDidLoad];
}

// We use a delegate method to detect when the window has resized, and 
// adjust the postion of the zoom button when it does.

- (void) windowDidResize:(NSNotification *)aNotification {

	[self positionZoomButton];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification {

    [[self window] orderOut:self];
    [[task defaults] setObject:[NSNumber numberWithBool:NO] 
                forKey:HABehaviorWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

- (IBAction) doOptions:(id)sender {

    [NSApp beginSheet:optionsSheet modalForWindow:[self window] modalDelegate:self
        didEndSelector:nil contextInfo:nil];
}

- (IBAction)doRMSSelectivity:(id)sender {
	
	int i, channelOnN = 0;
	int pointIndex, indexImg, channelIndex, channelOnIndex, dataLength, selectedBestN, selectedWorstN;
	int RMSStartPoints, RMSEndPoints;
	float RMSValue[kMaxPlots], sortedBestRMS[kMaxPlots], sortedWorstRMS[kMaxPlots], pointValue, totalValue;
	float RMSMax, RMSMin;
	long levels;
	int selectedBestImg[kMaxPlots], selectedWorstImg[kMaxPlots];
	NSString *stringName;
	
	selectedBestN = [[task defaults] integerForKey:HABestNKey];
	selectedWorstN = [[task defaults] integerForKey:HAWorstNKey];;
	
	LLProgressIndicator *progress = [[LLProgressIndicator alloc] init];
	[progress setMaxValue:selectedBestN + selectedWorstN];
	[progress setText:@"Find the best and worst images"];
	[progress showWindow:self];
	
	levels = stimParams.levels;
	RMSStartPoints = [[task defaults] integerForKey:HAHIDRMSStartMSKey] / sampleTiming;
	RMSEndPoints = [[task defaults] integerForKey:HAHIDRMSEndMSKey] / sampleTiming;
	for (channelIndex = 0; channelIndex < kChannels; channelIndex ++) {
		if (drawOn[channelIndex]) {
			channelOnN++;
			channelOnIndex = channelIndex;
		}
	}
	
	for (i = 0; i < kMaxPlots; i++) {
		RMSValue[i] = 0.0;
		sortedBestRMS[i] = 0.0;
		sortedWorstRMS[i] = 0.0;
		selectedBestImg[i] = 0;
		selectedWorstImg[i] = 0;
	}
	
// calculate the RMS

	totalValue = 0;
	if (channelOnN == 1) {
		for (indexImg = 0; indexImg < levels; indexImg++) {
			dataLength = [sampleChannelData[channelOnIndex][indexImg] count];
			[sampleChannelPlot[indexImg] setHighlightPlot:NO];
			[sampleChannelPlot[indexImg] setTitle:@""];
			if (RMSEndPoints <= dataLength) {
				for (pointIndex = RMSStartPoints; pointIndex < RMSEndPoints; pointIndex++) {
					pointValue = [[sampleChannelData[channelOnIndex][indexImg] objectAtIndex:pointIndex] mean];
					totalValue = + pointValue * pointValue;
				}
			}
			RMSValue[indexImg] = totalValue;
		}
	}

// sort the RMS value
	RMSMax = RAND_MAX;
	RMSMin = -RAND_MAX;
	if ((selectedBestN + selectedWorstN) <= levels) {
		for (i = 0; i < selectedBestN; i++) {
			sortedBestRMS[i] = RMSMin;
			selectedBestImg[i] = -1;
		}
		for (i = 0; i < selectedWorstN; i++) {
			sortedWorstRMS[i] = RMSMax;
			selectedWorstImg[i] = -1;
		}
		for (i = 0; i < selectedBestN; i++) {
			for (indexImg = 0; indexImg < levels; indexImg++) {
				if (RMSValue[indexImg] > sortedBestRMS[i] && RMSValue[indexImg] < RMSMax) {
					sortedBestRMS[i] = RMSValue[indexImg];
					selectedBestImg[i] = indexImg;
				}
			}
			RMSMax = sortedBestRMS[i];
			stringName = [NSString stringWithFormat:@"%d (%.2f)", i+1, RMSMax];
			[sampleChannelPlot[selectedBestImg[i]] setTitle:stringName];
			[sampleChannelPlot[selectedBestImg[i]] setHighlightPlot:YES];
		}
		
		for (i = 0; i < selectedWorstN; i++) {
			for (indexImg = 0; indexImg < levels; indexImg++) {
				if (RMSValue[indexImg] < sortedWorstRMS[i] && RMSValue[indexImg] > RMSMin) {
					sortedWorstRMS[i] = RMSValue[indexImg];
					selectedWorstImg[i] = indexImg;
				}
			}
			RMSMin = sortedWorstRMS[i];
			stringName = [NSString stringWithFormat:@"%d (%.2f)", -(i+1), RMSMin];
			[sampleChannelPlot[selectedWorstImg[i]] setTitle:stringName];
			[sampleChannelPlot[selectedWorstImg[i]] setHighlightPlot:YES];
		}
	}

	[progress close];
	[progress release];
}

- (IBAction)refreshSelectivity:(id)sender {
	
	int indexImg, levels;
	
	levels = stimParams.levels;
	for (indexImg = 0; indexImg < levels; indexImg++) {	
		[sampleChannelPlot[indexImg] setHighlightPlot:NO];
		[sampleChannelPlot[indexImg] setTitle:@""];			
	}
}

- (IBAction) endOptionSheet:(id)sender {
	
	int channelIndex, indexImg;
	int levels;
	float newScale;
	
	levels = stimParams.levels;
	newScale = [[task defaults] floatForKey:HAChannelPlotScaleKey];
	[self setChannelPlotValues];
    [optionsSheet orderOut:sender]; 
	
    [NSApp endSheet:optionsSheet returnCode:1];
	windowResize = NO;
	[self checkParams];
	[self setDrawPlot];
	for (channelIndex = 0; channelIndex < kChannels; channelIndex ++) {
		for (indexImg = 0; indexImg < levels; indexImg++) {	
/*			
			if (channelIndex == 0) {
				[sampleChannelPlot[indexImg] setHighlightPlot:NO];
				[sampleChannelPlot[indexImg] setTitle:@""];
			}
*/
			if (drawOn[channelIndex]) {
				[sampleChannelPlot[indexImg] linePlot:channelIndex state:YES];
			}
			else {
				[sampleChannelPlot[indexImg] linePlot:channelIndex state:NO];
			}
			if (lastScale != newScale) {
				if (newScale > 0) {
					[[sampleChannelPlot[indexImg] scale] setAutoAdjustYMax:NO];
					[[sampleChannelPlot[indexImg] scale] setAutoAdjustYMin:NO];
					[[sampleChannelPlot[indexImg] scale] setYOrigin:-newScale height:2*newScale];
				}
				else {
					[[sampleChannelPlot[indexImg] scale] setAutoAdjustYMax:YES];
					[[sampleChannelPlot[indexImg] scale] setAutoAdjustYMin:YES];
				}
				lastScale = newScale;
			}
			[sampleChannelPlot[indexImg] setNeedsDisplay:YES];
		}
	}
}

- (void)setChannelPlotValues {
	
	plotPointsLength = [[task defaults] integerForKey:HAChannelPlotMSKey] / sampleTiming;
	//NSLog(@"plotPointsLength %d", plotPointsLength);
}


// Methods related to data events follow:

- (void)sampleChannel1:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[0] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel2:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[1] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel3:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[2] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel4:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[3] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel5:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[4] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}

- (void)sampleChannel6:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[5] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel7:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[6] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel8:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[7] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel9:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[8] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel10:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[9] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel11:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[10] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel12:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[11] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel13:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[12] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel14:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[13] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel15:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[14] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}
- (void)sampleChannel16:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sample, samples;
	short *pSamples;
    
	pSamples = (short *)[eventData bytes];
	samples = [eventData length] / sizeof(short);
	for (sample = 0; sample < samples; sample++) {
		[channelPointsOneTrial[15] addObject:[NSNumber numberWithLong:*pSamples++]];
	}
}

- (void) dataParam:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	
	[eventData getBytes:&dataParam];
	if (strcmp((char *)&dataParam.dataName, "sampleChannel1") == 0) {
		sampleTiming = dataParam.timing;
	}
	[self setChannelPlotValues];
	[self setHightlightRange];
}

- (void) imageStimDuty:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&imageStimOnDuty];
	[self setHightlightRange];
}

- (void) stim:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	Stimulation	currentStimParams;
//	short stimIndex;

	[eventData getBytes:&currentStimParams];
//	stimIndex =  currentStimParams.aziIndex + currentStimParams.sizeIndex * stimParams.azimuths + 
//						currentStimParams.imageIndex * (stimParams.sizes * stimParams.azimuths);
	//NSLog(@"stim index %d, stim type %d", stimIndex, currentStimParams.type);
	if (currentStimParams.type == 1) {
		[indexImgOneTrial addObject:[NSNumber numberWithShort:currentStimParams.imageIndex]];
		[imageStimOnMSOneTrial addObject:[NSNumber numberWithLong:[eventTime longValue]]];
	}
}

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime {
    
	[eventData getBytes:&stimType];
	[self checkParams];
}

- (void)imageStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams];
	windowResize = YES;
	[self checkParams];
}

- (void) testImageNames:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	char *idString = (char *)[eventData bytes];
	stimNames = [NSString stringWithCString:idString];
	imageNameChange ++;
	[self checkParams];
	NSLog(@"file names %@, imageNameChange %d", stimNames, imageNameChange);
}

- (void) imageStimRateHz:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	[eventData getBytes:&imageStimRate];
	[self setHightlightRange];
}

-(void)setDrawPlot {
	
	drawOn[0] = [[task defaults] boolForKey:HAChannel1DrawKey];
	drawOn[1] = [[task defaults] boolForKey:HAChannel2DrawKey];
	drawOn[2] = [[task defaults] boolForKey:HAChannel3DrawKey];
	drawOn[3] = [[task defaults] boolForKey:HAChannel4DrawKey];
	drawOn[4] = [[task defaults] boolForKey:HAChannel5DrawKey];
	drawOn[5] = [[task defaults] boolForKey:HAChannel6DrawKey];
	drawOn[6] = [[task defaults] boolForKey:HAChannel7DrawKey];
	drawOn[7] = [[task defaults] boolForKey:HAChannel8DrawKey];
	drawOn[8] = [[task defaults] boolForKey:HAChannel9DrawKey];
	drawOn[9] = [[task defaults] boolForKey:HAChannel10DrawKey];
	drawOn[10] = [[task defaults] boolForKey:HAChannel11DrawKey];
	drawOn[11] = [[task defaults] boolForKey:HAChannel12DrawKey];
	drawOn[12] = [[task defaults] boolForKey:HAChannel13DrawKey];
	drawOn[13] = [[task defaults] boolForKey:HAChannel14DrawKey];
	drawOn[14] = [[task defaults] boolForKey:HAChannel15DrawKey];
	drawOn[15] = [[task defaults] boolForKey:HAChannel16DrawKey];
}

- (void) setHightlightRange {

	short indexImg;
	
	highlightPoints = 1000.0 / imageStimRate / sampleTiming * imageStimOnDuty / 100.0;
	if (lastHighlightPoints != highlightPoints) {
		for (indexImg = 0; indexImg < kMaxPlots; indexImg++) {
			[sampleChannelPlot[indexImg] setHighlightXRangeFrom:0 to:highlightPoints];
		}
		lastHighlightPoints = highlightPoints;
	}
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	short indexImg;
	
	[eventData getBytes:&trial];

	// Highlight the appropriate plot

	if (plotHighlightIndex >= 0) {
		for (indexImg = 0; indexImg < kMaxPlots; indexImg++) {	
			[sampleChannelPlot[indexImg] setHighlightPlot:NO];
		}
	}
	plotHighlightIndex = 1;
}


- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long pointIndex;
	short plotsInTrial, indexImg1, indexImg2, indexImg;
	float sampleData;
	long plotCount;
	long channelIndex;
	long imageStimOnPoints;
	long channelPointsLength;
	
	[eventData getBytes:&eotCode];
	
	if (eotCode == kEOTCorrect && [indexImgOneTrial count] > 0) {
		plotsInTrial = [indexImgOneTrial count];
		channelPointsLength = 0;
		for (channelIndex = 0; channelIndex < kChannels; channelIndex++) {
			if (drawOn[channelIndex]) {
				channelPointsLength = [channelPointsOneTrial[channelIndex] count] > channelPointsLength ? [channelPointsOneTrial[channelIndex] count] : channelPointsLength;
			}
		}
		indexImg1 = -1;
		indexImg2 = -1;
		//NSLog(@"channelPointsLength %d", channelPointsLength);
		if (plotsInTrial >= 2) {
			indexImg1 = [[indexImgOneTrial objectAtIndex:0] shortValue];
			indexImg2 = [[indexImgOneTrial objectAtIndex:1] shortValue];
		}
		if (plotsInTrial == 1) {
			indexImg1 = [[indexImgOneTrial objectAtIndex:0] shortValue];
			indexImg2 = stimParams.testImages;
		}
		
		indexImg = indexImg2 + indexImg1 * (stimParams.testImages + 1);

		NSLog(@"index1 %d, index2 %d, indexImg in the multarry %d", indexImg1, indexImg2, indexImg);	
		plotCount = -1;
		
		imageStimOnPoints = ([[imageStimOnMSOneTrial objectAtIndex:0] longValue] - trialStartMS) / sampleTiming;
		if (imageStimOnPoints + plotPointsLength <= channelPointsLength) {
			for(pointIndex = imageStimOnPoints; pointIndex < imageStimOnPoints + plotPointsLength; pointIndex++) {
				plotCount++;
				for (channelIndex = 0; channelIndex < kChannels; channelIndex++) {
					if (pointIndex < [channelPointsOneTrial[channelIndex] count]) {
						sampleData = [[channelPointsOneTrial[channelIndex] objectAtIndex:pointIndex] shortValue]
										* 0.3125 * 1000 / [[task defaults] floatForKey:HASensitivityKey];  // mv //20.48 volts for 2^16
					
						[[sampleChannelData[channelIndex][indexImg] objectAtIndex:plotCount] 
							addValue:sampleData];				
					}
				}
				for (channelIndex = 0; channelIndex < kChannels; channelIndex++) {
					if (drawOn[channelIndex]) {
						[sampleChannelPlot[indexImg] linePlot:channelIndex state:YES];
					}
					else
					{
						[sampleChannelPlot[indexImg] linePlot:channelIndex state:NO];
					}
					[sampleChannelPlot[indexImg] setHighlightPlot:YES];
					[sampleChannelPlot[indexImg] setNeedsDisplay:YES];
				}
			}
		}
	}
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	short channelIndex;
	
	trialStartMS = [eventTime longValue];
	[indexImgOneTrial removeAllObjects];
	[imageStimOnMSOneTrial removeAllObjects];
    for (channelIndex = 0; channelIndex < kChannels; channelIndex++) {
		[channelPointsOneTrial[channelIndex] removeAllObjects];
	}
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long taskMode;
    
	[eventData getBytes:&taskMode];
    if (taskMode == kTaskIdle) {
		if (plotHighlightIndex >= 0) {
            plotHighlightIndex = -1;
        }
    }
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long indexImg, level;
    
	for (indexImg = 0; indexImg < kMaxPlots; indexImg++) {
		for (level = 0; level < kChannels; level++) {
			[sampleChannelData[level][indexImg] makeObjectsPerformSelector:@selector(clear)];
		}
		[[sampleChannelPlot[indexImg] scale] setHeight:100.0];			// Reset scaling as well
		[sampleChannelPlot[indexImg] setHighlightPlot:NO];
		[sampleChannelPlot[indexImg] setTitle:@""];
	}
	[[[self window] contentView] setNeedsDisplay:YES];
}

@end
