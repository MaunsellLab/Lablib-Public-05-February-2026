//
//  MTANBBehaviorController.m
//  MTAttendNormB
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "MTANB.h"
#import "UtilityFunctions.h"
#import "MTANBBehaviorController.h"

#define kMarginPix			10
#define kPlotHeightPix		250
#define kPlotWidthPix		500
#define	kXTickSpacing		100

#define contentWidthPix		(kPlotWidthPix + 2 * kMarginPix)
#define contentHeightPix	(kPlotHeightPix + 2 *  kMarginPix)

@implementation MTANBBehaviorController

- (id) init;
{
	return [super initWithWindowNibName:@"MTANBBehaviorController" defaults:[task defaults]];
}

- (void) windowDidLoad;
{
	long state;
	NSView *documentView = [scrollView documentView];
	
    [super windowDidLoad];

	// Initialize the threshold plot.  
	
	stateColors[0] = [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.0 alpha:1.0];		// Attend Preferred, red
	stateColors[1] = [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.0 alpha:1.0];		// Attend Null, green
	stateColors[2] = [NSColor colorWithDeviceRed:0.6 green:0.0 blue:0.0 alpha:1.0];		// Attend Out Preferred
	stateColors[3] = [NSColor colorWithDeviceRed:0.0 green:0.4 blue:0.0 alpha:1.0];		// Attend Out Null
	stateColors[4] = [NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.8 alpha:1.0];		// Attend Out Intermediate}

	thresholdPlot = [[[LLPlotView alloc] initWithFrame:
					  NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
	[thresholdPlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix)];
	for (state = 0; state < kNumStates; state++) {
		thresholds[state] = [[[NSMutableArray alloc] init] autorelease];
		[thresholdPlot addPlot:thresholds[state] plotColor:stateColors[state]];
	}
	[thresholdPlot setXAxisLabel:@"Trials"];
	[[thresholdPlot scale] setAutoAdjustYMax:YES];
    [[thresholdPlot scale] setHeight:1];
	[thresholdPlot setPoints:0];
	[thresholdPlot setYAxisLabel:@"Direction Change (deg)"];
	[documentView addSubview:thresholdPlot];

	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

- (void)questResults:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	QuestResults qResults;
	LLPointDist *dist;
	NSString *stateLabels[] = {@"Attend In 0", @"Attend In 1", @"Attend Out Preferred", 
													@"Attend Out Null ", @"Attend Out Intermediate"};
	
	[eventData getBytes:&qResults];
	
	dist = [[[LLPointDist alloc] init] autorelease];
	[dist addValue:MAX(qResults.threshold, 0)];
//	if (qResults.confidenceInterval < confidenceCriterion) {
//		[dist setUpperError:MAX(qResults.threshold + qResults.confidenceInterval, 0)];
//		[dist setLowerError:MAX(qResults.threshold - qResults.confidenceInterval, 0)];
		[thresholdPlot setTitle:[NSString stringWithFormat:@"%@ Threshold  %.1f deg (+/-%.1f)", 
				stateLabels[trial.attendState], qResults.threshold, qResults.confidenceInterval]];
//	}
//	else {
//		[thresholdPlot setTitle:[NSString stringWithFormat:@"%@ Threshold  %.1f deg", 
//				stateLabels[trial.attendState], qResults.threshold]];
//	}
	[thresholds[trial.attendState] addObject:dist];
	points = MAX(points, [thresholds[trial.attendState] count]);
	[thresholdPlot setPoints:points];
	[thresholdPlot setXAxisTickSpacing:MAX(1, points - 1)];
	[thresholdPlot setNeedsDisplay:YES];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long state;

	for (state = 0; state < kNumStates; state++) {
		[thresholds[state] removeAllObjects];
	}
	points = 0;
	[thresholdPlot setPoints:points];
	[thresholdPlot setTitle:@"Threshold"];
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc *pSD;
	
	pSD = (StimDesc *)[eventData bytes];
	if (pSD->types[pSD->attendLoc] == kTargetStim && firstInTrial) {			// target stimulus?
		targetTime = [eventTime longValue];
		firstInTrial = NO;
	}
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial];
	firstInTrial = YES;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
	
	[eventData getBytes:&eotCode];
	if (eotCode != kEOTCorrect) {
		return;
	}
	NSLog(@"Reaction time %ld",  [eventTime longValue] - targetTime);
}

@end
