//
//  MSSBehaviorController.m
//  MicrostimStaircase
//
//  Window with summary information about behavioral performance.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2005. All rights reserved.
//

#define NoGlobals

#import "MSS.h"
#import "UtilityFunctions.h"
#import "MSSBehaviorController.h"

#define kHistWidthPix		((kViewWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix			10
#define kMaxTicks			6
#define kPlotBinsDefault	10
//#define kPlotBins			(2 * kMaxTicks - 1)
#define kPlotBins			(2 * kMaxTicks - 1)
#define kPlotHeightPix		250
#define kPlotRows			3
#define kPlotsPerRow		2
#define kPlotWidthPix		250
#define kViewWidthPix		(kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define	kXTickSpacing		100

#define contentWidthPix		(kPlotsPerRow * kPlotWidthPix + (kPlotsPerRow + 1) * kMarginPix)
#define contentHeightPix	(kPlotHeightPix * kPlotRows + (kPlotRows + 1) * kMarginPix)

NSString *typeStrings[kStimTypes] = {@"Contrast", @"Current"};
NSString *unitsStrings[kStimTypes] = {@"%", @"uA"};

@implementation MSSBehaviorController

- (void)checkParams;
{
	float maxStim, minStim;
	
	maxStim = (stimType == kVisualStimulus) ? maxContrast : maxCurrent;
	minStim = (stimType == kVisualStimulus) ? minContrast : minCurrent;
	if (minStim < 0) {					// not initialized yet
		return;
	}
	if (stimType != lastStimType || maxStim != lastMaxStim || minStim != lastMinStim) {
		[self makeLabels];
		[reactPlot setXAxisLabel:typeStrings[stimType]];
		[intervalCorrectPlot setXAxisLabel:typeStrings[stimType]];
		[perfPlot setXAxisLabel:typeStrings[stimType]];
		[thresholdPlot setYAxisLabel:typeStrings[stimType]];
		[self positionPlots];

		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0]]; 
		
		lastStimType = stimType;
		lastMaxStim = maxStim;
		lastMinStim = minStim;
	}
}

- (void)dealloc {

    [labelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id) init {

    if ((self = [super initWithWindowNibName:@"MSSBehaviorController" defaults:[task defaults]]) != nil) {
    }
    return self;
}

- (void) makeLabels;
{
    long index;
	float stimValue, maxValue;
	NSString *string;

    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
	maxValue = (stimType == kVisualStimulus) ? maxContrast : maxCurrent;
    for (index = 0; index < kPlotBins; index += xAxisTickSpacing) {
		stimValue = maxValue / (kPlotBins - 1) * index;
		string = [NSString stringWithFormat:@"%.*f",  
				[LLTextUtil precisionForValue:stimValue significantDigits:2], 
				stimValue];
		[labelArray addObject:string];
		[xAxisLabelArray addObject:string];
    }
}

- (void)positionPlots;
{
	[perfPlot setFrameOrigin:NSMakePoint(kMarginPix, 2 * (kPlotHeightPix + kMarginPix) + kMarginPix)];
	[reactPlot setFrameOrigin:NSMakePoint(kMarginPix, (kPlotHeightPix + kMarginPix) + kMarginPix)];
	[intervalCorrectPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix), 
					 2.0 * (kPlotHeightPix + kMarginPix) + kMarginPix)];
	[nPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix),
					(kPlotHeightPix + kMarginPix) + kMarginPix)];
	[thresholdPlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix)];
		
// Set the window to the correct size for the new number of rows and columns, forcing a 
// re-draw of all the exposed histograms.

	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

- (void)positionZoomButton {

    NSRect scrollerRect, buttonRect;

    scrollerRect = [[scrollView horizontalScroller] frame];
    scrollerRect.size.width = [scrollView frame].size.width - scrollerRect.size.height - 8;
    NSDivideRect(scrollerRect, &buttonRect, &scrollerRect, 60.0, NSMaxXEdge);
    [[scrollView horizontalScroller] setFrame:scrollerRect];
    buttonRect.origin.y = 1;
    [zoomButton setFrame:buttonRect];
}
/*
- (void)setScaleFactor:(float)newFactor {

    float delta, scaleFactor;
  
	scaleFactor = (baseContentViewWidthPix / [[scrollView contentView] bounds].size.width) /
			(baseContentViewWidthPix / [[scrollView contentView] frame].size.width);
    if (scaleFactor != newFactor) {
        delta = newFactor / scaleFactor;
       [[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(delta, delta)];
        [self positionZoomButton];
        [scrollView display];

// Limit the maximum size of the window.  
  
		[self setWindowMaxSize];
	}
}
*/
/*
- (void)setWindowMaxSize;
{
	float scaleFactor;
	NSWindow *window;
    NSRect scrollFrameRect, windowFrameRect, newWindowFrameRect;

	scaleFactor = (baseContentViewWidthPix / [[scrollView contentView] bounds].size.width) /
			(baseContentViewWidthPix / [[scrollView contentView] frame].size.width);
	window = [self window];
	scrollFrameRect.origin = NSMakePoint(0, 0);
	scrollFrameRect.size = [NSScrollView frameSizeForContentSize:
		NSMakeSize(contentWidthPix * scaleFactor, contentHeightPix * scaleFactor) 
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
*/
- (void) windowDidLoad;
{
    long index, p;
    NSRect maxScrollRect;
    NSScroller *hScroller, *vScroller;

    [super windowDidLoad];
	documentView = [scrollView documentView];
	lastStimType = -1;
	maxCurrent = maxContrast = -1.0;
	lastMaxStim = lastMinStim = -1.0;
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

	xAxisTickSpacing = 1;
	while (kPlotBins / xAxisTickSpacing > kMaxTicks) {
		xAxisTickSpacing++;
	}
    [self makeLabels];
	
// Initialize the reaction time plot

    reactTimes = [[[NSMutableArray alloc] init] autorelease];
    for (index = 0; index < kPlotBins; index++) {
        [reactTimes addObject:[[[LLNormDist alloc] init] autorelease]];
    }
	reactPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
    [reactPlot addPlot:reactTimes plotColor:nil];
	[reactPlot setPoints:kPlotBins];
    [reactPlot setXAxisLabel:typeStrings[stimType]];
	[reactPlot setXAxisTickSpacing:xAxisTickSpacing];
    [reactPlot setXAxisTickLabels:xAxisLabelArray];
    [reactPlot setHighlightXRangeColor:highlightColor];
	[reactPlot setTitle:@"Reaction Times"];
	[documentView addSubview:reactPlot];
	
// Initialize the one/two choice plot

    intervalOneCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalTwoCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalOnePC = [[[NSMutableArray alloc] init] autorelease];
	for (index = 0; index < kPlotBins; index++) {
        [intervalOneCorrect addObject:[[[LLBinomDist alloc] init] autorelease]];
        [intervalTwoCorrect addObject:[[[LLBinomDist alloc] init] autorelease]];
        [intervalOnePC addObject:[[[LLBinomDist alloc] init] autorelease]];
    }
	intervalCorrectPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
    [intervalCorrectPlot addPlot:intervalOneCorrect plotColor:
		[NSColor colorWithDeviceRed:1.0  green:0.5 blue:0.0 alpha:1.0]];
    [intervalCorrectPlot addPlot:intervalTwoCorrect plotColor:
		[NSColor colorWithDeviceRed:0.7  green:0.0 blue:0.7 alpha:1.0]];
    [intervalCorrectPlot addPlot:intervalOnePC plotColor:
		[NSColor colorWithDeviceRed:0.2  green:0.2 blue:0.2 alpha:1.0]];
	[intervalCorrectPlot setPoints:kPlotBins];
    [intervalCorrectPlot setXAxisLabel:typeStrings[stimType]];
    [intervalCorrectPlot setXAxisTickLabels:xAxisLabelArray];
	[intervalCorrectPlot setXAxisTickSpacing:xAxisTickSpacing];
 	[intervalCorrectPlot setHighlightYRangeFrom:0.49 to:0.51];
    [intervalCorrectPlot setHighlightYRangeColor:highlightColor];
	[intervalCorrectPlot setHighlightXRangeColor:highlightColor];
    [[intervalCorrectPlot scale] setAutoAdjustYMax:NO];
    [[intervalCorrectPlot scale] setHeight:1];
	[intervalCorrectPlot setTitle:@"Correct by Interval"];
	[documentView addSubview:intervalCorrectPlot];

// Initialize the performance plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

	perfPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
    for (p = 0; p < kEOTs; p++) {
		performance[p] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kPlotBins; index++) {
			[performance[p] addObject:[[[LLBinomDist alloc] init] autorelease]];
		}		
		if (p != kEOTWrong) {
			[perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
		}
		else {
			[perfPlot addPlot:performance[p] plotColor:[NSColor clearColor]];
		}
    }
    [perfPlot setXAxisLabel:typeStrings[stimType]];
    [perfPlot setXAxisTickLabels:xAxisLabelArray];
	[perfPlot setXAxisTickSpacing:xAxisTickSpacing];
    [[perfPlot scale] setAutoAdjustYMax:NO];
    [[perfPlot scale] setHeight:1];
	[perfPlot setPoints:kPlotBins];
    [perfPlot setHighlightXRangeColor:highlightColor];
	[perfPlot setHighlightYRangeFrom:0.49 to:0.51];
    [perfPlot setHighlightYRangeColor:highlightColor];
	[perfPlot setTitle:@"Trial Outcomes"];
	[documentView addSubview:perfPlot];

// Initialize n plot (number of trials at each stimulus level)

    n = [[[NSMutableArray alloc] init] autorelease];
    for (index = 0; index < kPlotBins; index++) {
        [n addObject:[[[LLNormDist alloc] init] autorelease]];
    }
	nPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
    [nPlot addPlot:n plotColor:nil];
	[nPlot setPoints:kPlotBins];
    [nPlot setXAxisLabel:typeStrings[stimType]];
	[nPlot setXAxisTickSpacing:xAxisTickSpacing];
    [nPlot setXAxisTickLabels:xAxisLabelArray];
    [nPlot setHighlightXRangeColor:highlightColor];
	[nPlot setTitle:@"Number of Trials"];
	[documentView addSubview:nPlot];

    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];

// Initialize the threshold plot.  

	thresholdPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, 2 * kPlotWidthPix + kMarginPix, kPlotHeightPix)] autorelease];
	thresholds = [[[NSMutableArray alloc] init] autorelease];
	[thresholdPlot addPlot:thresholds plotColor:nil];
	[thresholdPlot setXAxisLabel:@"Trials"];
    [[thresholdPlot scale] setAutoAdjustYMax:YES];
    [[thresholdPlot scale] setHeight:1];
	[thresholdPlot setPoints:0];
	[documentView addSubview:thresholdPlot];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    maxScrollRect = [NSWindow contentRectForFrameRect:
        NSMakeRect(0, 0, [[self window] maxSize].width, [[self window] maxSize].height)
        styleMask:[[self window] styleMask]];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    hScroller = scrollView.horizontalScroller;
    vScroller = scrollView.verticalScroller;
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
                                       horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                                                    borderType:scrollView.borderType
                                                   controlSize:hScroller.controlSize scrollerStyle:hScroller.scrollerStyle];
#else
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
                                         hasHorizontalScroller:YES hasVerticalScroller:YES
                                                    borderType:[scrollView borderType]];
#endif
//    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size 
//            hasHorizontalScroller:YES hasVerticalScroller:YES
//            borderType:[scrollView borderType]];
	baseContentViewWidthPix = [[scrollView contentView] bounds].size.width;

    [self checkParams];
}

// Methods related to data events follow:

- (void)maxContrast:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&maxContrast length:sizeof(maxContrast)];
	[self checkParams];
}

- (void)minContrast:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&minContrast length:sizeof(minContrast)];
	[self checkParams];
}


- (void)maxCurrent:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&maxCurrent length:sizeof(maxCurrent)];
	[self checkParams];
}

- (void)minCurrent:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&minCurrent length:sizeof(minCurrent)];
	[self checkParams];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long points;
	QuestResults qResults;
	LLPointDist *dist;
	
    [eventData getBytes:&qResults length:sizeof(QuestResults)];
	
	dist = [[[LLPointDist alloc] init] autorelease];
	[dist addValue:MAX(qResults.threshold, 0)];
	if (qResults.confidenceInterval < 10) {
		[dist setUpperError:MAX(qResults.threshold + qResults.confidenceInterval, 0)];
		[dist setLowerError:MAX(qResults.threshold - qResults.confidenceInterval, 0)];
		[thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%@ (+/-%.1f)",
					qResults.threshold, unitsStrings[stimType], qResults.confidenceInterval]];
	}
	else {
		[thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%@", 
					qResults.threshold, unitsStrings[stimType]]];
	}
	[thresholds addObject:dist];
	
	points = [thresholds count];
	[thresholdPlot setPoints:points];
//	[thresholdPlot setXMin:1.0 xMax:points];
	[thresholdPlot setXAxisTickSpacing:MAX(1, points - 1)];
	[thresholdPlot setNeedsDisplay:YES];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p;
        
	[reactTimes makeObjectsPerformSelector:@selector(clear)];
	[intervalOneCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalTwoCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalOnePC makeObjectsPerformSelector:@selector(clear)];
	[n makeObjectsPerformSelector:@selector(clear)];
	[thresholds removeAllObjects];
	[thresholdPlot setPoints:0];
//	[thresholdPlot setXMin:0.0 xMax:0.0];
	[thresholdPlot setTitle:@"Threshold"];
	for (p = 0; p < kEOTs; p++) {
		[performance[p] makeObjectsPerformSelector:@selector(clear)];
	}
	[[reactPlot scale] setHeight:100];					// Reset scaling on variable plots
	[[nPlot scale] setHeight:1];
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void) responseTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&responseTimeMS length:sizeof(responseTimeMS)];
}

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{    
	[eventData getBytes:&stimType length:sizeof(stimType)];
	[self checkParams];
}

- (void) targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	targetsOnTimeMS = [eventTime unsignedLongValue];
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long taskMode;
    
	[eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [intervalCorrectPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    [eventData getBytes:&trial length:sizeof(trial)];

		NSLog(@"Behavior: got trial.stimulusValue %f", trial.stimulusValue);
// Highlight the appropriate histogram

	if (histHighlightIndex != trial.stimulusIndex) {
        histHighlightIndex = trial.stimulusIndex;
        [reactPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        [intervalCorrectPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        [perfPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
    }
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eot, bin, b, reactTimeMS, eotCode, ignoredValue, count;
	float maxValue, mean;
	
	[eventData getBytes:&eotCode length:sizeof(eotCode)];
	maxValue = (stimType == kVisualStimulus) ? maxContrast : maxCurrent;
	bin = MIN(trial.stimulusValue / maxValue * kPlotBins, kPlotBins - 1);
	
// Process reaction time on correct or wrong decisions, and register the number of trials

	if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
        reactTimeMS = [eventTime unsignedLongValue] - targetsOnTimeMS;
        [[reactTimes objectAtIndex:bin] addValue:reactTimeMS];
        [reactPlot setNeedsDisplay:YES];

		mean = [[n objectAtIndex:bin] mean];
		count = (isnan(mean)) ? 0 : mean;
        [[n objectAtIndex:bin] clear];
        [[n objectAtIndex:bin] addValue:++count];
        [nPlot setNeedsDisplay:YES];
    }
	
// We increment the counts of different eots in a customized way.  We want corrects, wrongs and
// fails to add to 100%, because these are outcomes of completed trials.  Ignores are
// computed to be percentages of all trials, and are set to be averaged across all contrast values,
// because they occur before a contrast value is defined.  We leave breaks as computed on the
// contrast of the trial, but computed as a percentage of all trials.  

	ignoredValue = 0;
	switch (eotCode) {
	case kEOTWrong:
	case kEOTCorrect:
		if (trial.stimulusInterval == 0) {
			[[intervalOneCorrect objectAtIndex:bin] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
			[[intervalOnePC objectAtIndex:bin] addValue:1];
		}
		else {
			[[intervalTwoCorrect objectAtIndex:bin] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
			[[intervalOnePC objectAtIndex:bin] addValue:0];
		}
		// FALL THROUGH
	case kEOTFailed:
		for (eot = 0; eot < kEOTs; eot++) {
			if (eot != kEOTIgnored) {
				[[performance[eot] objectAtIndex:bin] addValue:((eot == eotCode) ? 1 : 0)];
			}
		}
		break;
	case kEOTBroke:
		[[performance[kEOTBroke] objectAtIndex:bin] addValue:1];
		break;
	case kEOTIgnored:
		[[performance[kEOTBroke] objectAtIndex:bin] addValue:0];
		ignoredValue = 1;
		break;
	default:
		break;
	}
	if (eotCode < kEOTs) {
		for (b = 0; b < kPlotBins; b++) {
			[[performance[kEOTIgnored] objectAtIndex:b] addValue:ignoredValue];
		}
	}
	[perfPlot setNeedsDisplay:YES];
	[intervalCorrectPlot setNeedsDisplay:YES];
}

@end
