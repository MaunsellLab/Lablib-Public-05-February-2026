//
//  MTFBehaviorController.m
//  MTFeature
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2009. All rights reserved.
//

#define NoGlobals

#import "MTF.h"
#import "UtilityFunctions.h"
#import "MTFBehaviorController.h"

#define kHistsPerRow		4
#define kHistHeightPix		150
#define kHistWidthPix		((kViewWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix			10
#define kMaxTicks			6
#define kPlotBins			(2 * kMaxTicks - 1)
#define kPlotHeightPix		250
#define kPlots				3
#define kPlotWidthPix		250
#define kViewWidthPix		(kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define	kXTickSpacing		100

#define contentWidthPix		(2 * (kPlotWidthPix + kMarginPix) + kMarginPix)
#define contentHeightPix	(2 * (kPlotHeightPix + kMarginPix) + kMarginPix)

@implementation MTFBehaviorController


- (void)dealloc;
{	
    [labelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id)init;
{	
    if ((self = [super initWithWindowNibName:@"MTFBehaviorController" defaults:[task defaults]]) != nil) {
    }
	maxDirChangeDeg = 45.0;
    return self;
}

- (void) makeLabels;
{
    long index;
	float stimValue, value;
	NSString *string;
	
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
	value = (experimentType == kExpAttend) ? maxDirChangeDeg : maxCoherencePC;
    for (index = 0; index < kPlotBins; index += xAxisTickSpacing) {
		stimValue = value / (kPlotBins - 1) * index;
		string = [NSString stringWithFormat:@"%.*f",  
				  [LLTextUtil precisionForValue:stimValue significantDigits:2], 
				  stimValue];
		[labelArray addObject:string];
		[xAxisLabelArray addObject:string];
    }
	string = (experimentType == kExpAttend) ? @"Direction Change (deg)" : @"Coherence Change (%)";
	[reactPlot setXAxisLabel:string];
	[perfPlot setXAxisLabel:string];
	[thresholdPlot setYAxisLabel:string];
}

- (void)updateLimit;
{
	long p;
	
	[self makeLabels];
	[reactTimes makeObjectsPerformSelector:@selector(clear)];
	for (p = 0; p < kEOTs; p++) {
		[performance[p] makeObjectsPerformSelector:@selector(clear)];
	}
	[[reactPlot scale] setHeight:250];					// Reset scaling on variable plots
	[[[self window] contentView] setNeedsDisplay:YES];
}

- (void)windowDidLoad;
{
    long index, p;
    
    [super windowDidLoad];
	documentView = [scrollView documentView];
    labelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
	
	xAxisTickSpacing = 1;
	while (kPlotBins / xAxisTickSpacing > kMaxTicks) {
		xAxisTickSpacing++;
	}
	
// Initialize the performance plot.  We set the color for kEOTWrong to clear, because we don't
// want to see those values.  They are mirror image to the correct data
	
	perfPlot = [[[LLPlotView alloc] initWithFrame:NSMakeRect(kMarginPix, (kPlotHeightPix + kMarginPix) + kMarginPix,
					kPlotWidthPix, kPlotHeightPix)] autorelease];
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
    [perfPlot setXAxisTickLabels:xAxisLabelArray];
	[perfPlot setXAxisTickSpacing:xAxisTickSpacing];
    [[perfPlot scale] setAutoAdjustYMax:NO];
    [[perfPlot scale] setHeight:1];
	[perfPlot setPoints:kPlotBins];
    [perfPlot setHighlightXRangeColor:highlightColor];
    [perfPlot setHighlightYRangeColor:highlightColor];
	[perfPlot setHighlightYRangeFrom:0.62 to:0.64];

	[perfPlot setTitle:@"Trial Outcomes"];
	[documentView addSubview:perfPlot];

	// Initialize the reaction time plot
	
    reactTimes = [[[NSMutableArray alloc] init] autorelease];
    for (index = 0; index < kPlotBins; index++) {
        [reactTimes addObject:[[[LLNormDist alloc] init] autorelease]];
    }
	reactPlot = [[[LLPlotView alloc] initWithFrame:
				NSMakeRect(kPlotWidthPix + 2 * kMarginPix, (kPlotHeightPix + 2 * kMarginPix), 
				kPlotWidthPix, kPlotHeightPix)] autorelease];
    [reactPlot addPlot:reactTimes plotColor:nil];
	[reactPlot setPoints:kPlotBins];
	[reactPlot setXAxisTickSpacing:xAxisTickSpacing];
    [reactPlot setXAxisTickLabels:xAxisLabelArray];
    [reactPlot setHighlightXRangeColor:highlightColor];
	[reactPlot setTitle:@"Reaction Times"];
	[documentView addSubview:reactPlot];
		
	// Initialize the threshold plot.  
	
	thresholdPlot = [[[LLPlotView alloc] initWithFrame:
					  NSMakeRect(0, 0, 2 * kPlotWidthPix + kMarginPix, kPlotHeightPix)] autorelease];
	[thresholdPlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix)];
	thresholds = [[[NSMutableArray alloc] init] autorelease];
	[thresholdPlot addPlot:thresholds plotColor:nil];
	[thresholdPlot setXAxisLabel:@"Trials"];
	[[thresholdPlot scale] setAutoAdjustYMax:YES];
    [[thresholdPlot scale] setHeight:1];
	[thresholdPlot setPoints:0];
	[documentView addSubview:thresholdPlot];
		
	// Set the window to the correct size for the new number of rows and columns, forcing a 
	// re-draw of all the exposed histograms.
	
    [self makeLabels];
	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

// Methods related to data events follow:

- (void)expType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long newExpType;
	
    [eventData getBytes:&newExpType];
	if (newExpType != experimentType) {
		experimentType = newExpType;
		[self makeLabels];
	}
}

- (void)maxCoherencePC:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&maxCoherencePC];
	if (experimentType == kExpNormalize) {
		[self updateLimit];
	}
}

- (void)maxDirChangeDeg:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&maxDirChangeDeg];
	if (experimentType == kExpAttend) {
		[self updateLimit];
	}
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long points;
	float confidenceCriterion;
	QuestResults qResults;
	LLPointDist *dist;
	NSString *expStrings[] = {@" deg", @"%"};
	
	[eventData getBytes:&qResults];
	
	confidenceCriterion = (trial.experimentType == kExpAttend) ? 10.0 : 10.0;
	dist = [[[LLPointDist alloc] init] autorelease];
	[dist addValue:MAX(qResults.threshold, 0)];
	if (qResults.confidenceInterval < confidenceCriterion) {
		[dist setUpperError:MAX(qResults.threshold + qResults.confidenceInterval, 0)];
		[dist setLowerError:MAX(qResults.threshold - qResults.confidenceInterval, 0)];
		[thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%@ (+/-%.1f)", qResults.threshold, 
			expStrings[trial.experimentType], qResults.confidenceInterval]];
	}
	else {
		[thresholdPlot setTitle:[NSString stringWithFormat:@"Threshold  %.1f%@", qResults.threshold,
			expStrings[trial.experimentType]]];
	}
	[thresholds addObject:dist];
	
	points = [thresholds count];
	[thresholdPlot setPoints:points];
	[thresholdPlot setXAxisTickSpacing:MAX(1, points - 1)];
	[thresholdPlot setNeedsDisplay:YES];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p;
	
	[thresholds removeAllObjects];
	[thresholdPlot setPoints:0];
	[thresholdPlot setTitle:@"Threshold"];
	for (p = 0; p < kEOTs; p++) {
		[performance[p] makeObjectsPerformSelector:@selector(clear)];
	}
	[reactTimes makeObjectsPerformSelector:@selector(clear)];
	[[reactPlot scale] setHeight:250];					// Reset scaling on variable plots
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void) responseTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&responseTimeMS];
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	targetOnTimeMS = [eventTime unsignedLongValue];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
    long taskMode;
    
	[eventData getBytes:&taskMode];
    if (taskMode == kTaskIdle) {
        [reactPlot setHighlightXRangeFrom:0 to:0];
        [perfPlot setHighlightXRangeFrom:0 to:0];
    }
}

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long index;
	
	[eventData getBytes:&trial];
	
	// Highlight the appropriate histogram
	
	index = MIN(fabs(trial.directionChangeDeg) / maxDirChangeDeg * kPlotBins, kPlotBins - 1);
	if (histHighlightIndex != index) {
        histHighlightIndex = index;
        [reactPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
        [perfPlot setHighlightXRangeFrom:histHighlightIndex - 0.25 to:histHighlightIndex + 0.25];
    }
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eot, bin, b, reactTimeMS, eotCode, ignoredValue, brokeValue;
	
	[eventData getBytes:&eotCode];
	if (trial.experimentType == kExpAttend) {
		bin = MIN(fabs(trial.directionChangeDeg) / maxDirChangeDeg * kPlotBins, kPlotBins - 1);
	}
	else {
		bin = MIN(fabs(trial.targetCoherencePC) / maxCoherencePC * kPlotBins, kPlotBins - 1);
	}
	
	// Process reaction time on correct or wrong decisions, and register the number of trials
	
	if (eotCode == kEOTCorrect && !trial.catchTrial) {
        reactTimeMS = [eventTime unsignedLongValue] - targetOnTimeMS;
        [[reactTimes objectAtIndex:bin] addValue:reactTimeMS];
        [reactPlot setNeedsDisplay:YES];
    }
	
	// We increment the counts of different eots in a customized way.  We want corrects, wrongs and
	// fails to add to 100%, because these are outcomes of completed trials.  Ignores are
	// computed to be percentages of all trials, and are set to be averaged across all contrast values,
	// because they occur before a contrast value is defined.  We leave breaks as computed on the
	// contrast of the trial, but computed as a percentage of all trials.  
	
	ignoredValue = brokeValue = 0;
	switch (eotCode) {
		case kEOTWrong:
		case kEOTCorrect:
		case kEOTFailed:
			for (eot = 0; eot < kEOTs; eot++) {
				if (eot != kEOTIgnored && eot != kEOTBroke) {
					[[performance[eot] objectAtIndex:bin] addValue:((eot == eotCode) ? 1 : 0)];
				}
			}
			break;
		case kEOTBroke:
//			[[performance[kEOTBroke] objectAtIndex:bin] addValue:1];
			brokeValue = 1;
			break;
		case kEOTIgnored:
//			[[performance[kEOTBroke] objectAtIndex:bin] addValue:0];
			ignoredValue = 1;
			break;
		default:
			break;
	}
	if (eotCode < kEOTs) {
		for (b = 0; b < kPlotBins; b++) {
			[[performance[kEOTBroke] objectAtIndex:b] addValue:brokeValue];
			[[performance[kEOTIgnored] objectAtIndex:b] addValue:ignoredValue];
		}
	}
	[perfPlot setNeedsDisplay:YES];
}

@end
