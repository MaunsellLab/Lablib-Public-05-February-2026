//
// STCBehaviorController.m
// MicrostimStaircase
//
// Window with summary information about behavioral performance.
//
// Copyright 2018-2026 All rights reserved.
//

#define NoGlobals

#import "STCBehaviorController.h"
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLBinomDist.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLPointDist.h>

#define kHistWidthPix		((kViewWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix			10
#define kMaxTicks			6
#define kPlotBinsDefault	10
#define kPlotBins			(2 * kMaxTicks - 1)
#define kPlotHeightPix		250
#define kPlotRows			2
#define kPlotsPerRow		3
#define kPlotWidthPix		250
#define kViewWidthPix		(kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define	kXTickSpacing		100

#define contentWidthPix		(kPlotsPerRow * kPlotWidthPix + (kPlotsPerRow + 1) * kMarginPix)
#define contentHeightPix	(kPlotHeightPix * kPlotRows + (kPlotRows + 1) * kMarginPix)

NSString *typeStrings[kStimTypes] = {@"Contrast (%)", @"Current (uA)"};

@implementation STCBehaviorController

- (void)checkParams;
{
	float maxStim, minStim;
    static long lastStimType = -1;
    static float lastMaxStim = -1;
    static float lastMinStim = -1;
	
	maxStim = (blockStatus.stimType == kGaborType) ? blockStatus.maxContrastPC : blockStatus.maxPowerMW;
	minStim = (blockStatus.stimType == kGaborType) ? blockStatus.minContrastPC : blockStatus.minPowerMW;
	if (minStim < 0) {					// not initialized yet
		return;
	}
	if (blockStatus.stimType != lastStimType || maxStim != lastMaxStim || minStim != lastMinStim) {
		[self makeLabels];
		[reactPlot setXAxisLabel:typeStrings[blockStatus.stimType]];
		[perfPlot setXAxisLabel:typeStrings[blockStatus.stimType]];
		[thresholdPlot setYAxisLabel:typeStrings[blockStatus.stimType]];
		[self positionPlots];
		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0]]; 
		lastStimType = blockStatus.stimType;
		lastMaxStim = maxStim;
		lastMinStim = minStim;
	}
}

- (id) init;
{
    return [super initWithWindowNibName:@"STCBehaviorController"];
}

- (void) makeLabels;
{
    long index;
	float stimValue, maxValue;
	NSString *string;

    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
	maxValue = (blockStatus.stimType == kGaborType) ? blockStatus.maxContrastPC : blockStatus.maxPowerMW;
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
    dispatch_async(dispatch_get_main_queue(), ^{
        [self->perfPlot setFrameOrigin:NSMakePoint(kMarginPix, (kPlotHeightPix + kMarginPix) + kMarginPix)];
        [self->reactPlot setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix) + kMarginPix,
                        (kPlotHeightPix + kMarginPix) + kMarginPix)];
        [self->nPlot setFrameOrigin:NSMakePoint(kMarginPix + 2 * (kPlotWidthPix + kMarginPix) + kMarginPix,
                        (kPlotHeightPix + kMarginPix) + kMarginPix)];
        [self->thresholdPlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix)];

        // Set the window to the correct size for the new number of rows and columns, forcing a
        // re-draw of all the exposed histograms.

        [self->documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
        [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
    });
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
    NSScroller *hScroller, *vScroller;

    [super windowDidLoad];
	documentView = [scrollView documentView];
	blockStatus.maxContrastPC = blockStatus.maxPowerMW = -1.0;
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
	xAxisTickSpacing = 1;
	while (kPlotBins / xAxisTickSpacing > kMaxTicks) {
		xAxisTickSpacing++;
	}
    [self makeLabels];
	
// Initialize the reaction time plot

    reactTimes = [[NSMutableArray alloc] init];
    for (index = 0; index < kPlotBins; index++) {
        [reactTimes addObject:[[LLNormDist alloc] init]];
    }
	reactPlot = [[LLPlotView alloc] initWithFrame:
			NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [reactPlot addPlot:reactTimes plotColor:nil];
	reactPlot.numPoints = kPlotBins;
    [reactPlot setXAxisLabel:typeStrings[blockStatus.stimType]];
	[reactPlot setXAxisTickSpacing:xAxisTickSpacing];
    [reactPlot setXAxisTickLabels:xAxisLabelArray];
	[reactPlot setTitle:@"Reaction Times"];
	[documentView addSubview:reactPlot];
	
// Initialize the performance plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

	perfPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    for (p = 0; p < kEOTs; p++) {
		performance[p] = [[NSMutableArray alloc] init];
		for (index = 0; index < kPlotBins; index++) {
			[performance[p] addObject:[[LLBinomDist alloc] init]];
		}		
		if (p != kEOTWrong) {
			[perfPlot addPlot:performance[p] plotColor:[LLStandardDataEvents eotColor:p]];
		}
		else {
			[perfPlot addPlot:performance[p] plotColor:[NSColor clearColor]];
		}
    }
    [perfPlot setXAxisLabel:typeStrings[blockStatus.stimType]];
    [perfPlot setXAxisTickLabels:xAxisLabelArray];
	[perfPlot setXAxisTickSpacing:xAxisTickSpacing];
    [[perfPlot scale] setAutoAdjustYMax:NO];
    [[perfPlot scale] setHeight:1];
	perfPlot.numPoints = kPlotBins;
	[perfPlot setHighlightYRangeFrom:0.6221 to:0.6421];
	[perfPlot setTitle:@"Trial Outcomes"];
	[documentView addSubview:perfPlot];

// Initialize n plot (number of trials at each stimulus level)

    n = [[NSMutableArray alloc] init];
    for (index = 0; index < kPlotBins; index++) {
        [n addObject:[[LLNormDist alloc] init]];
    }
	nPlot = [[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)];
    [nPlot addPlot:n plotColor:nil];
	nPlot.numPoints = kPlotBins;
    [nPlot setXAxisLabel:typeStrings[blockStatus.stimType]];
	[nPlot setXAxisTickSpacing:xAxisTickSpacing];
    [nPlot setXAxisTickLabels:xAxisLabelArray];
	[nPlot setTitle:@"Number of Trials"];
	[documentView addSubview:nPlot];

    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];

// Initialize the threshold plot.  

	thresholdPlot = [[LLPlotView alloc] initWithFrame:
                     NSMakeRect(0, 0, 3 * kPlotWidthPix + 2 * kMarginPix, kPlotHeightPix)];
	thresholds = [[NSMutableArray alloc] init];
	[thresholdPlot addPlot:thresholds plotColor:nil];
	[thresholdPlot setXAxisLabel:@"Trials"];
    [[thresholdPlot scale] setAutoAdjustYMax:YES];
    [[thresholdPlot scale] setHeight:1];
	thresholdPlot.numPoints = 0;
	[documentView addSubview:thresholdPlot];

// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    maxScrollRect = [NSWindow contentRectForFrameRect:
//                     NSMakeRect(0, 0, [[self window] maxSize].width, [[self window] maxSize].height)
        NSMakeRect(0, 0, 3 * kPlotWidthPix + 4 * kMarginPix, 2 * kPlotHeightPix + 2 * kMarginPix)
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
	baseContentViewWidthPix = [[scrollView contentView] bounds].size.width;
    [self checkParams];
}

// MARK: Lablib event handlers

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
    [self checkParams];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long points;
	QuestResults qResults;
	LLPointDist *dist;
	
    [eventData getBytes:&qResults length:sizeof(QuestResults)];
    if (isnan(qResults.threshold)) {
        return;
    }
	dist = [[LLPointDist alloc] init];
	[dist addValue:MAX(qResults.threshold, 0)];
    if (qResults.confidenceInterval < qResults.threshold) {
        dist.upperError = MAX(qResults.threshold + qResults.confidenceInterval, 0);
		dist.lowerError = MAX(qResults.threshold - qResults.confidenceInterval, 0);
        if (blockStatus.stimType == kGaborType) {
            [thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%% (+/-%.1f)",
					qResults.threshold, qResults.confidenceInterval]];
        }
        else {
            [thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.2f µA (+/-%.1f)",
                                     qResults.threshold, qResults.confidenceInterval]];
        }
	}
	else {
        if (blockStatus.stimType == kGaborType) {
            [thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%%", qResults.threshold]];
        }
        else {
            [thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f µA", qResults.threshold]];
        }
	}
	[thresholds addObject:dist];
	points = [thresholds count];
	thresholdPlot.numPoints = points;
	[thresholdPlot setXAxisTickSpacing:MAX(1, points - 1)];
    [self->thresholdPlot setNeedsDisplay:YES];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p;
        
	[reactTimes makeObjectsPerformSelector:@selector(clear)];
	[n makeObjectsPerformSelector:@selector(clear)];
	[thresholds removeAllObjects];
	thresholdPlot.numPoints = 0;
	[thresholdPlot setTitle:@"Threshold"];
	for (p = 0; p < kEOTs; p++) {
		[performance[p] makeObjectsPerformSelector:@selector(clear)];
	}
	[[reactPlot scale] setHeight:100];					// Reset scaling on variable plots
	[[nPlot scale] setHeight:1];
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void) reactTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&reactTimeMS length:sizeof(reactTimeMS)];
}

- (void) taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long taskMode;
    
	[eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float maxValue;

    [eventData getBytes:&trial length:sizeof(trial)];
    maxValue = (blockStatus.stimType == kGaborType) ? blockStatus.maxContrastPC : blockStatus.maxPowerMW;
    stimulusBin = round(trial.stimulusValue / maxValue * (kPlotBins - 1));

// Highlight the appropriate histogram

    if (histHighlightIndex != stimulusBin) {
        histHighlightIndex = stimulusBin;
        [reactPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        [perfPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        [nPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode, count;
	float mean;
	
	[eventData getBytes:&eotCode length:sizeof(eotCode)];

// Process reaction time on correct responses, and register the number of trials

	if (eotCode == kEOTCorrect || eotCode == kEOTFailed) {
        if (eotCode == kEOTCorrect) {
            [[reactTimes objectAtIndex:stimulusBin] addValue:reactTimeMS];
        }
		mean = [[n objectAtIndex:stimulusBin] mean];
		count = (isnan(mean)) ? 0 : mean;
        [[n objectAtIndex:stimulusBin] clear];
        [[n objectAtIndex:stimulusBin] addValue:++count];
        [self->reactPlot setNeedsDisplay:YES];
        [self->nPlot setNeedsDisplay:YES];
    }
	
// We increment the counts of different eots in a customized way.  We want corrects, wrongs and
// fails to add to 100%, because these are outcomes of completed trials.  Ignores are
// computed to be percentages of all trials, and are set to be averaged across all contrast values,
// because they occur before a contrast value is defined.  We leave breaks as computed on the
// contrast of the trial, but computed as a percentage of all trials.

	switch (eotCode) {
	case kEOTCorrect:
    case kEOTFailed:
        [[performance[kEOTCorrect] objectAtIndex:stimulusBin] addValue:((eotCode == kEOTCorrect) ? 1 : 0)];
		break;
	case kEOTBroke:
	case kEOTIgnored:
    case kEOTWrong:
	default:
		break;
	}
    [self->perfPlot setNeedsDisplay:YES];
}

@end
