//
//  MSBehaviorController.m
//  Microstim
//
//  Window with summary information about behavioral performance.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2005. All rights reserved.
//


#define NoGlobals

#import "MS.h"
#import "TOJ.h"
#import "UtilityFunctions.h"
#import "MSBehaviorController.h"

#define kContentHeightPix	(kPlotHeightPix +  2 * kMarginPix)
#define kContentWidthPix	(kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define kMarginPix			10
#define kPlotBinsDefault	10
#define kPlotHeightPix		250
#define kPlots				2
#define kPlotWidthPix		250
#define	kXTickSpacing		100


@implementation MSBehaviorController

- (void)checkParams {

	StimParams *pCurrent, *pLast;
	
	pCurrent = &stimParams[stimType];
	pLast = &lastStimParams[stimType];
	
	
	if (pCurrent->levels == 0) {					// not initialized yet
		return;
	}
	if (stimType != lastStimType ||
				pCurrent->levels != pLast->levels ||
				pCurrent->maxValue != pLast->maxValue ||
				pCurrent->factor != pLast->factor) {
		[self makeLabels];
		[intervalCorrectPlot setPoints:pCurrent->levels];
		[perfPlot setPoints:pCurrent->levels];
		pLast->levels = pCurrent->levels;
		pLast->maxValue = pCurrent->maxValue;
		pLast->factor = pCurrent->factor;

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0]]; 
	}
}

- (void)dealloc {

    [labelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id) init {

    if ((self = [super initWithWindowNibName:@"MSBehaviorController" defaults:[task defaults]]) != nil) {
    }
    return self;
}

- (void) makeLabels;
{
    long index, levels;
	double stimValue,factor;
	NSString *string;
	//SOADesc SOADescription;
	myParameters = [TOJ params];
	levels = stimParams[stimType].levels;
	factor = stimParams[stimType].factor;
	//levels= myParameters.SOACount;
	//NSLog(@"stimType is TEST1 %d", stimType); //sma:  stimType is 0 since I'm presenting a visual stimulus (and NOT electrical stimulus)
	//NSLog(@"factor is TEST1 %f", factor);
	[labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
	//NSLog(@"factor in MSBehavController is %f",factor);
	
    for (index = 0; index < levels; index++) {
		stimValue = valueFromIndex(index, &stimParams[stimType]);
		//NSLog(@"stimValue is %f",stimValue);
		
		string = [NSString stringWithFormat:@"%.*f",  
				[LLTextUtil precisionForValue:stimValue significantDigits:2], 
				stimValue];
		[labelArray addObject:string];
		if ((levels >= 12) && ((index % 2) == (levels % 2))) { 
			[xAxisLabelArray addObject:@""];
		}
		else {
			[xAxisLabelArray addObject:string];
		}
    }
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

- (void) windowDidLoad;
{
    long index, p;
    NSRect maxScrollRect;
	
    [super windowDidLoad];
	documentView = [scrollView documentView];
	lastStimType = -1;
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    [self makeLabels];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
	
// Initialize the one/two choice plot

    intervalOneCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalTwoCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalOnePC = [[[NSMutableArray alloc] init] autorelease];
	for (index = 0; index < kMaxHists; index++) {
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
    [intervalCorrectPlot setXAxisLabel:@"SOAs"];
    [intervalCorrectPlot setXAxisTickLabels:xAxisLabelArray];
 	[intervalCorrectPlot setHighlightYRangeFrom:0.49 to:0.51];
    [intervalCorrectPlot setHighlightYRangeColor:highlightColor];
	[intervalCorrectPlot setHighlightXRangeColor:highlightColor];
    [[intervalCorrectPlot scale] setAutoAdjustYMax:NO];
    [[intervalCorrectPlot scale] setHeight:1];
	[intervalCorrectPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix), 
					kMarginPix)];
		
	[documentView addSubview:intervalCorrectPlot];
	

// Initialize the performance plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

	perfPlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
    for (p = 0; p < kEOTs; p++) {
		performance[p] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kMaxSOAs; index++) {
			[performance[p] addObject:[[[LLBinomDist alloc] init] autorelease]];
		}		
		if (p != kEOTWrong) {
			[perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
		}
		else {
			[perfPlot addPlot:performance[p] plotColor:[NSColor clearColor]];
		}
    }
    [perfPlot setXAxisLabel:@"SOAs"];
    [perfPlot setXAxisTickLabels:xAxisLabelArray];
    [[perfPlot scale] setAutoAdjustYMax: NO];
    [[perfPlot scale] setHeight:1];
    [perfPlot setHighlightXRangeColor:highlightColor];
	[perfPlot setHighlightYRangeFrom:0.49 to:0.51];
	[perfPlot setHighlightYRangeColor:highlightColor];
	[perfPlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix)];
	[documentView addSubview:perfPlot];

// Initialize the histogram views
    
    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    maxScrollRect = [NSWindow contentRectForFrameRect:
        NSMakeRect(0, 0, [[self window] maxSize].width, [[self window] maxSize].height)
        styleMask:[[self window] styleMask]];
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size 
            hasHorizontalScroller:YES hasVerticalScroller:YES
            borderType:[scrollView borderType]];
	baseContentViewWidthPix = [[scrollView contentView] bounds].size.width;

	[documentView setFrame:NSMakeRect(0, 0, kContentWidthPix, kContentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, kContentHeightPix)];
	



// Set to the default zoom.  This has to be done after setting baseMaxContentSize, 
// because setScaleFactor uses that

    [self checkParams];
}

// Methods related to data events follow:


- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams[kVisualStimulus]];
	[self checkParams];
}

- (void)currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {//sma: not used in my programme

	[eventData getBytes:&stimParams[kElectricalStimulus]];
	[self checkParams];
}


- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p;
        
	[intervalOneCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalTwoCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalOnePC makeObjectsPerformSelector:@selector(clear)];
	for (p = 0; p < kEOTs; p++) {//sma : kEOTs has changed
		[performance[p] makeObjectsPerformSelector:@selector(clear)];
	}
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void) targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	targetsOnTimeMS = [eventTime unsignedLongValue];
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long taskMode;
    
	[eventData getBytes:&taskMode];
    if (taskMode == kTaskIdle) {
        [intervalCorrectPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	[eventData getBytes:&trial];
	//_myParameters = [TOJ params];//  //sma commented as thinks its to confusing added by John Hendry 08/04/08
	myParameters = [TOJ params]; //sma retained added by John Hendry 08/04/08
	//NSLog(@"myParameters.SOACount in MSBehaviorController is is is %d", _myParameters.SOACount); //sma added according to what John Hendry said
	
// Highlight the appropriate histogram

//	if (histHighlightIndex != trial.stimulusIndex) {
//        [intervalCorrectPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
//        [perfPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
//    }
	[intervalCorrectPlot setHighlightXRangeFrom:trial.stimulusIndex - 0.25 to:trial.stimulusIndex + 0.25];// comnmented feb11 09
	[perfPlot setHighlightXRangeFrom:trial.stimulusIndex - 0.25 to:trial.stimulusIndex + 0.25];  // comnmented feb11 09
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long level, eot, minN, eotCode, ignoredValue;
    long levels = stimParams[stimType].levels;
	NSString *GTE = [NSString stringWithUTF8String:"\xe2\x89\xa5"];
	
	[eventData getBytes:&eotCode];
	
// We increment the counts of different eots in a customized way.  We want corrects, wrongs and
// fails to add to 100%, because these are outcomes of completed trials.  Ignores are
// computed to be percentages of all trials, and are set to be averaged across all contrast values,
// because they occur before a contrast value is defined.  We leave breaks as computed on the
// contrast of the trial, but computed as a percentage of all trials. 

	ignoredValue = 0;
	switch (eotCode) {
	case kEOTWrong:
	case kEOTCorrect:
	//sma commneted to stop knot crash  091809
	//	if (trial.stimulusInterval == 0) {
	//		[[intervalOneCorrect objectAtIndex:trial.stimulusIndex] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
	//		[[intervalOnePC objectAtIndex:trial.stimulusIndex] addValue:1];
	//	}
	//	else {
	//		[[intervalTwoCorrect objectAtIndex:trial.stimulusIndex] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
	//		[[intervalOnePC objectAtIndex:trial.stimulusIndex] addValue:0];
	//	}
		
		// FALL THROUGH
	case kEOTFailed:
		for (eot = 0; eot < kEOTs; eot++) {
			if (eot != kEOTIgnored) {
			//	[[performance[eot] objectAtIndex:trial.stimulusIndex] addValue:((eot == eotCode) ? 1 : 0)];
			}
		}
		break;
	case kEOTBroke:
		//[[performance[kEOTBroke] objectAtIndex:trial.stimulusIndex] addValue:1];
		break;
	case kEOTIgnored:
	//	[[performance[kEOTBroke] objectAtIndex:trial.stimulusIndex] addValue:0];
		ignoredValue = 1;
		break;
	default:
		break;
	}
	if (eotCode < kEOTs) {
		for (level = 0; level < levels; level++) {
		//	[[performance[kEOTIgnored] objectAtIndex:level] addValue:ignoredValue];
		}
	}
    for (level = 0, minN = LONG_MAX; level < levels; level++) {
        for (eot = 0; eot < kEOTs; eot++) {
            if (eot != kEOTBroke && eot != kEOTIgnored) {
             //   minN = MIN(minN, [[performance[eot] objectAtIndex:level] n]);
            }
        }
    }
	[perfPlot setTitle:[NSString stringWithFormat:@"Trial Outcomes (n %@ %d)", GTE, minN]];
	[perfPlot setNeedsDisplay:YES];
	[intervalCorrectPlot setTitle:[NSString stringWithFormat:@"Correct by Interval (n %@ %d)", GTE, minN]];
	[intervalCorrectPlot setNeedsDisplay:YES];
}

@end
