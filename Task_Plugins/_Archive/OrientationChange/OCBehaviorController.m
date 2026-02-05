//
//  OCBehaviorController.m
//  OrientationChange
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "OC.h"

#import "UtilityFunctions.h"
#import "OCBehaviorController.h"

#define kHistsPerRow		4
#define kHistHeightPix		150
#define kHistWidthPix		((kViewWidthPix - (kHistsPerRow + 1) * kMarginPix) / kHistsPerRow)
#define kMarginPix			10
#define kMaxTimes			7
#define kPlotBinsDefault	10
#define kPlotHeightPix		250
#define kPlots				3
#define kPlotWidthPix		250
#define kViewWidthPix		(kPlots * (kPlotWidthPix) + (kPlots + 1) * kMarginPix)
#define	kXTickSpacing		100

#define	displayedHists		(MIN(blockStatus.numChanges[taskType], kMaxChanges))
#define kContentWidthPix		(kMarginPix + kHistsPerRow * (kHistWidthPix + kMarginPix))
#define contentHeightPix	(2 * kPlotHeightPix + kHistHeightPix * histRows + (histRows + 3) * kMarginPix)
#define histRows			((long)ceil(displayedHists / (double)kHistsPerRow))

@implementation OCBehaviorController

- (void)changeResponseTimeMS;
{
    long h, index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels

	index = 0;
	base = 1;
    while ((responseTimeMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

// Change the ticks and tick label spacing for each histogram

    for (h = 0; h < kMaxChanges; h++) {
        [hist[h] setDataLength:MIN(responseTimeMS, kMaxRT)];
        [hist[h] setDisplayXMin:0 xMax:MIN(responseTimeMS, kMaxRT)];
        [hist[h] setXAxisTickSpacing:kXTickSpacing];
        [hist[h] setXAxisTickLabelSpacing:labelSpacing];
        [hist[h] setNeedsDisplay:YES];
    }
}

- (void)checkParams;
{
	long index, p;
	BlockStatus *pCurrent, *pLast;
	BOOL dirty = NO;
	
	pCurrent = &blockStatus;
	pLast = &lastBlockStatus;
	
	if (pCurrent->numChanges[taskType] == 0) {								// not initialized yet
		[self positionPlots];
		return;
	}
	if (pCurrent->numChanges[taskType] != pLast->numChanges[taskType]) {
		dirty = YES;
		pLast->numChanges[taskType] = pCurrent->numChanges[taskType];
	}
	for (index = 0; index < pCurrent->numChanges[taskType]; index++) {
		if (pCurrent->changes[taskType][index] != pLast->changes[taskType][index]) {
			dirty = YES;
			pLast->changes[taskType][index] = pCurrent->changes[taskType][index];
		}
		if (pCurrent->validReps[taskType][index] != pLast->validReps[taskType][index]) {
			dirty = YES;
			pLast->validReps[taskType][index] = pCurrent->validReps[taskType][index];
		}
	}
	if (!dirty) {
		return;
	}
	[self makeLabels];
	for (p = 0; p < kLocations; p++) {
		[reactPlot[p] setPoints:pCurrent->numChanges[taskType]];
		[reactPlot[p] setXAxisLabel:((taskType == kOri) ? @"Orientation Change" : @"Spatial Frequency Change")];
		[perfPlot[p] setPoints:pCurrent->numChanges[taskType]];
		[perfPlot[p] setXAxisLabel:((taskType == kOri) ? @"Orientation Change" : @"Spatial Frequency Change")];
	}
	[self positionPlots];

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

	[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]]; 
}

- (void)checkTimeParams;
{
	if (maxTargetTimeMS != lastMaxTargetTimeMS || minTargetTimeMS != lastMinTargetTimeMS) {
		[self makeTimeLabels];
		lastMaxTargetTimeMS = maxTargetTimeMS;
		lastMinTargetTimeMS = minTargetTimeMS;

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]]; 
	}
}

- (void)dealloc;
{
    [labelArray release];
    [timeLabelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id)initForTask:(long)type;
{
    if ((self = [super initWithWindowNibName:@"OCBehaviorController" defaults:[task defaults]]) != nil) {
		highlightedPointIndex = highlightedPlotIndex = -1;
        taskType = type;
        [self moreInitialization];
    }
    return self;
}

- (LLHistView *)histogramInit:(LLViewScale *)scale data0:(double *)data0 data1:(double *)data1;
{
	LLHistView *h;
    
	h = [[[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix)
									scaling:scale] autorelease];
	[h setScale:scale];
	[h setData:data0 length:kMaxRT color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6]];
	[h setData:data1 length:kMaxRT color:[NSColor colorWithDeviceRed:1.0 green:0.2 blue:0.0 alpha:0.6]];
	[h setPlotBins:kPlotBinsDefault];
	[h setAutoBinWidth:YES];
	[h setSumWhenBinning:YES];
	[h hide:YES];
	[documentView addSubview:h];
	return h;
}

- (void)makeLabels;		// make X labels for contrast
{
    long index, levels;
	double stimValue;
	NSString *string;

    
	levels = blockStatus.numChanges[taskType];
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < levels; index++) {
		stimValue = blockStatus.changes[taskType][index];
		string = [NSString stringWithFormat:@"%.*f%@",  
					(int)[LLTextUtil precisionForValue:stimValue significantDigits:2],
					stimValue,
                    (taskType == kOri) ? [NSString stringWithUTF8String:"\xC2\xB0"] : @"%"];
		[labelArray addObject:string];
		if ((levels >= 6) && ((index % 2) == (levels % 2))) {
			[xAxisLabelArray addObject:@""];
		}
		else {
			[xAxisLabelArray addObject:string];
		}
    }
}

- (void)makeTimeLabels;
{
    long index;
	NSString *string;
    
    [timeLabelArray removeAllObjects];
    for (index = 0; index < kMaxTimes; index++) {
		string = [NSString stringWithFormat:@"%ld",
					minTargetTimeMS + (maxTargetTimeMS - minTargetTimeMS) * index / (kMaxTimes - 1)];
		if ((index % 2)) {
			[timeLabelArray addObject:@""];
		}
		else {
			[timeLabelArray addObject:string];
		}
    }
    [timeLabelArray addObject:@"C"];
}

- (void)positionPlots;
{
	long level, row, column, p, y;

// Position the plots

	for (p = 0; p < kLocations; p++) {
		y = (kLocations - p - 1) * (kPlotHeightPix + kMarginPix) + histRows * (kHistHeightPix + kMarginPix) + kMarginPix;
		[reactPlot[p] setFrameOrigin:NSMakePoint(kMarginPix, y)];
		[perfPlot[p] setFrameOrigin:NSMakePoint(kMarginPix + (kPlotWidthPix + kMarginPix), y)];
		[perfTimePlot[p] setFrameOrigin:NSMakePoint(kMarginPix + 2 * (kPlotWidthPix + kMarginPix), y)];
	}

// Position and hide/show the individual histograms

	for (level = 0; level < kMaxChanges; level++) {
		if (level < displayedHists) {
			row = level / kHistsPerRow;
			column = (level % kHistsPerRow);
			[hist[level] setFrameOrigin:NSMakePoint(kMarginPix + column * (kHistWidthPix + kMarginPix), 
					kMarginPix + (histRows - row - 1) * (kHistHeightPix + kMarginPix))];
			[hist[level] setTitle:[NSString stringWithFormat: @"%@ %@", 
                    (taskType == kOri) ? @"Ori. Change" :@"SF Change", [labelArray objectAtIndex:level]]];
			if (row == histRows - 1) {
				[hist[level] setXAxisLabel:@"Time (ms)"];
			}
			[hist[level] hide:NO];
			[hist[level] setNeedsDisplay:YES];
		}
		else {
			[hist[level] hide:YES];
		}
	}
		
// Set the window to the correct size for the new number of rows and columns, forcing a 
// re-draw of all the exposed histograms.

	[documentView setFrame:NSMakeRect(0, 0, kContentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
}

- (void) moreInitialization;
{
    long index, plot, p, h;
	LLViewScale		*histScaling, *rtScaling;
	NSColor *reactColors[] = {[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.6],
		[NSColor colorWithDeviceRed:1.0 green:0.2 blue:0.0 alpha:0.6]};
    
    [[self window] setTitle:((taskType == kOri) ? @"Behavior Orientation" : @"Behavior Spatial Frequency")];
    [[self window] setFrameAutosaveName:[NSString stringWithFormat:@"OC%@BehaviorWindow",
                                         (taskType == kOri) ? @"Ori" : @"SF"]];
	documentView = [scrollView documentView];
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    [self makeLabels];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

// Initialize the reaction time plot

    rtScaling = [[[LLViewScale alloc] init] autorelease];
	for (plot = 0; plot < kLocations; plot++) {
		reactTimes[plot] = [[[NSMutableArray alloc] init] autorelease];
		reactTimesInvalid[plot] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kMaxChanges; index++) {
			[reactTimes[plot] addObject:[[[LLNormDist alloc] init] autorelease]];
			[reactTimesInvalid[plot] addObject:[[[LLNormDist alloc] init] autorelease]];
		}
		reactPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)
                            scaling:rtScaling] autorelease];
		[reactPlot[plot] addPlot:reactTimes[plot] plotColor:reactColors[plot]];
		[reactPlot[plot] addPlot:reactTimesInvalid[plot] plotColor:[NSColor blackColor]];
		[reactPlot[plot] setXAxisLabel:((taskType == kOri) ? @"Orientation Change" : @"Spatial Frequency Change")];
		[reactPlot[plot] setXAxisTickLabels:xAxisLabelArray];
		[reactPlot[plot] setHighlightXRangeColor:highlightColor];
		[documentView addSubview:reactPlot[plot]];
	}
	
// Initialize the performance (by change value) plot.  We set the color for kEOTFail to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

	for (plot = 0; plot < kLocations; plot++) {
		perfPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] 
                          autorelease];
		for (p = 0; p < kEOTs; p++) {                           // One extra plot for catch trials
			performance[plot][p] = [[[NSMutableArray alloc] init] autorelease]; // 
			for (index = 0; index < kMaxChanges; index++) {
				[performance[plot][p] addObject:[[[LLBinomDist alloc] init] autorelease]];
			}
			[perfPlot[plot] addPlot:performance[plot][p] plotColor:[LLStandardDataEvents eotColor:p]];
		}
		[perfPlot[plot] setXAxisLabel:((taskType == kOri) ? @"Orientation Change" : @"Spatial Frequency Change")];
		[perfPlot[plot] setXAxisTickLabels:xAxisLabelArray];
		[[perfPlot[plot] scale] setAutoAdjustYMax:NO];
		[[perfPlot[plot] scale] setHeight:1];
		[perfPlot[plot] setHighlightXRangeColor:highlightColor];
		[documentView addSubview:perfPlot[plot]];
	}

// Initialize the performance-by-time plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data

	for (plot = 0; plot < kLocations; plot++) {
		perfTimePlot[plot] = [[[LLPlotView alloc] initWithFrame:
				NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
		for (p = 0; p < kEOTs + 1; p++) {
			performanceByTime[plot][p] = [[[NSMutableArray alloc] init] autorelease]; // addPlot will retain
			for (index = 0; index < kMaxTimes + 1; index++) {
				[performanceByTime[plot][p] addObject:[[[LLBinomDist alloc] init] autorelease]];
			}		
			[perfTimePlot[plot] addPlot:performanceByTime[plot][p] plotColor:[LLStandardDataEvents eotColor:(p % kEOTs)]];
		}
		[perfTimePlot[plot] setXAxisLabel:@"Time (ms)"];
		[[perfTimePlot[plot] scale] setAutoAdjustYMax:NO];
		[[perfTimePlot[plot] scale] setHeight:1];
		[perfTimePlot[plot] setHighlightXRangeColor:highlightColor];
		[perfTimePlot[plot] setXAxisTickLabels:timeLabelArray];
        [perfTimePlot[plot] setPoints:kMaxTimes + 1];
		[documentView addSubview:perfTimePlot[plot]];
	}
	
// Initialize the histogram views
    
    histScaling = [[[LLViewScale alloc] init] autorelease];
    for (h = kMaxChanges - 1; h >= 0; h--) {
		hist[h] = [self histogramInit:histScaling data0:rtDist[0][h] data1:rtDist[1][h]];
    }
    highlightedPointIndex = -1;

    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];

    [self checkParams];
	[self changeResponseTimeMS];
    [super windowDidLoad];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&blockStatus length:sizeof(blockStatus)];
	[self checkParams];
}


- (void)maxTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&maxTargetTimeMS length:sizeof(maxTargetTimeMS)];
	[self checkTimeParams];
}

- (void)minTargetTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&minTargetTimeMS length:sizeof(minTargetTimeMS)];
	[self checkTimeParams];
}

- (void)saccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{    
    if (trial.taskType != taskType) {
        return;
    }
    saccadeStartTimeMS = [eventTime unsignedLongValue] - stimStartTimeMS;
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long index, p, plot, bin;
    	
	for (plot = 0; plot < kLocations; plot++) {
		[reactTimes[plot] makeObjectsPerformSelector:@selector(clear)];
		[reactTimesInvalid[plot] makeObjectsPerformSelector:@selector(clear)];
		for (p = 0; p < kEOTs; p++) {
			[performance[plot][p] makeObjectsPerformSelector:@selector(clear)];
			[performanceByTime[plot][p] makeObjectsPerformSelector:@selector(clear)];
		}
        [performanceByTime[plot][kEOTs] makeObjectsPerformSelector:@selector(clear)];
		[[reactPlot[plot] scale] setHeight:100];					// Reset scaling as well
	}
    for (index = 0; index < kMaxChanges; index++) {
        for (bin = 0; bin < kMaxRT; bin++) {
            rtDist[0][index][bin] = rtDist[1][index][bin] = 0;
        }
    }
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)responseTimeMS:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long newResponseTimeMS;
    
    [eventData getBytes:&newResponseTimeMS length:sizeof(newResponseTimeMS)];
    if (responseTimeMS != newResponseTimeMS) {
        responseTimeMS = newResponseTimeMS;
        [self changeResponseTimeMS];
    }
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc stimDesc;
	
    if (trial.taskType != taskType) {
        return;
    }
	if (stimStartTimeMS == 0) {
		stimStartTimeMS = [eventTime unsignedLongValue];
	}
    [eventData getBytes:&stimDesc length:sizeof(stimDesc)];
    if (targetOnTimeMS == 0) {
        if (stimDesc.stim0Type == kTargetStim || stimDesc.stim1Type == kTargetStim) {
            targetOnTimeMS = [eventTime unsignedLongValue];
        }
    }
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, taskMode;
    
    [eventData getBytes:&taskMode length:sizeof(taskMode)];
    if (taskMode == kTaskIdle) {
        if (highlightedPointIndex >= 0) {
            [hist[highlightedPointIndex] setHighlightHist:NO];
            highlightedPointIndex = -1;
        }
		for (p = 0; p < kLocations; p++) {
			[reactPlot[p] setHighlightXRangeFrom:0 to:0];
			[perfPlot[p] setHighlightXRangeFrom:0 to:0];
			[perfTimePlot[p] setHighlightXRangeFrom:0 to:0];
		}
    }
}

// Called by the trial event, which occurs at the start of each trial

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long timeIndex, targetOnEstimateMS;
	
    // Clear any existing highlighting
	
	if (highlightedPointIndex >= 0) {
		[hist[highlightedPointIndex] setHighlightHist:NO];
		highlightedPointIndex = -1;
	}
	if (highlightedPlotIndex >= 0) {
		[perfPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		[reactPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		[perfTimePlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		highlightedPlotIndex = -1;
	}
 
    // Decide whether we need to do anything
    
    [eventData getBytes:&trial length:sizeof(trial)];
    if (trial.taskType != taskType) {
        return;
    }

    // Clear counter, but don't anything more on instruction trials
	
	saccadeStartTimeMS = stimStartTimeMS = targetOnTimeMS = 0;
	if (trial.instructTrial) {
		return;
	}

    // Highlight the appropriate performance time plot
	
    highlightedPlotIndex = (trial.validTrial) ? trial.attendLoc : 1 - trial.attendLoc;
    if (trial.catchTrial) {
		[perfTimePlot[highlightedPlotIndex] setHighlightXRangeFrom:kMaxTimes - 0.25 to:kMaxTimes + 0.25];
        return;
    }
	
    targetOnEstimateMS =  trial.targetOnTimeMS;					// estimated target on time
	if (targetOnEstimateMS == 0) {								// catch trials?
		targetOnEstimateMS = [eventTime unsignedLongValue];
	}
	timeIndex = ((float)targetOnEstimateMS - minTargetTimeMS) / 
							(maxTargetTimeMS - minTargetTimeMS) * kMaxTimes;
	timeIndex = MAX(0, MIN(timeIndex, kMaxTimes - 1));
	if (timeIndex >= 0) {
		[perfTimePlot[highlightedPlotIndex] setHighlightXRangeFrom:timeIndex - 0.25 to:timeIndex + 0.25];
	}

    // Highlight the appropriate histogram and RT and performance plots
    
	if (trial.changeIndex >= 0) {
		highlightedPointIndex = trial.changeIndex;
		[hist[highlightedPointIndex] setHighlightHist:YES];
		[perfPlot[highlightedPlotIndex] setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
		[reactPlot[highlightedPlotIndex] setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
	}
    
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
    {
    long level, eot, loc, minN, reactTimeMS, eotCode, ignoredValue, wrongValue, brokeValue, timeIndex;
    long levels = blockStatus.numChanges[taskType];
	NSMutableArray *times;
	
        // No update on instruction trials

	if (trial.taskType != taskType || trial.instructTrial) {
		return;
	}

    // Catch trials get special handling
    
        [eventData getBytes:&eotCode length:sizeof(eotCode)];
    loc = trial.correctLoc;
    if (trial.catchTrial) {
        [[performanceByTime[loc][kEOTs] objectAtIndex:kMaxTimes] addValue:(eotCode == kEOTCorrect)];
        [perfTimePlot[loc] setNeedsDisplay:YES];
        return;
    }
        
    // Process reaction time on correct trials only

	if (targetOnTimeMS == 0) {
		targetOnTimeMS = trial.targetOnTimeMS;				// trial.targetOnTimeMS is trial time
	}
	else {
		targetOnTimeMS -= stimStartTimeMS;					// we got a target and targetOnTimeMS is time of day
	}
	times = (trial.validTrial) ? reactTimes[trial.correctLoc] : reactTimesInvalid[trial.correctLoc];
	if ((eotCode == kEOTCorrect) & (saccadeStartTimeMS > 0)) {
		reactTimeMS = saccadeStartTimeMS - targetOnTimeMS;
		[[times objectAtIndex:trial.changeIndex] addValue:reactTimeMS];
		if (reactTimeMS >= 0 && reactTimeMS < kMaxRT) {
			rtDist[trial.correctLoc][trial.changeIndex][reactTimeMS]++;
            [hist[trial.changeIndex] hide:NO];
			[hist[trial.changeIndex] setNeedsDisplay:YES];
		}
		for (level = (levels > 1) ? 1 : 0, minN = LONG_MAX; level < levels; level++) {
			minN = MIN(minN, [[times objectAtIndex:level] n]);
		}
		[reactPlot[trial.correctLoc] setTitle:[NSString stringWithFormat:@"Reaction Times (n >= %ld)", minN]];
		[reactPlot[trial.correctLoc] setNeedsDisplay:YES];
	}

    // For behavior as a function of orientation change, we increment the counts of different eots in a customized way.  
    // We want corrects and fails to add to 100%, because these are outcomes of completed trials.  Because they are
    // perfectly complementary, we only display the corrects.  Ignores, breaks and wrongs (early) are
    // computed to be percentages of all trials for orientation changes (but not for times because they occur before the
    // change value is known to the subject.   
	
	ignoredValue = wrongValue = brokeValue = 0;
    
    switch (eotCode) {
	case kEOTCorrect:
			[[performance[loc][(trial.validTrial) ? kEOTCorrect : kEOTProbeCorrect] objectAtIndex:trial.changeIndex]
                        addValue:1];
		break;
	case kEOTFailed:
			[[performance[loc][(trial.validTrial) ? kEOTCorrect : kEOTProbeCorrect] objectAtIndex:trial.changeIndex]
                        addValue:0];
		break;
	case kEOTBroke:
		brokeValue = 1;
		break;
	case kEOTWrong:
		wrongValue = 1;
		break;
	case kEOTIgnored:
		ignoredValue = 1;
		break;
	default:
		break;
	}
	if (eotCode < kEOTs) {
		for (level = 0; level < levels; level++) {
			[[performance[loc][kEOTIgnored] objectAtIndex:level] addValue:ignoredValue];
			[[performance[loc][kEOTBroke] objectAtIndex:level] addValue:brokeValue];
			[[performance[loc][kEOTWrong] objectAtIndex:level] addValue:wrongValue];
		}
	}
    for (level = 0, minN = LONG_MAX; level < levels; level++) {
		minN = MIN(minN, [[performance[loc][kEOTCorrect] objectAtIndex:level] n]);
    }
	[perfPlot[loc] setTitle:[NSString stringWithFormat:@"Outcomes Location %ld (n >= %ld)", loc, minN]];
	[perfPlot[loc] setNeedsDisplay:YES];
	
    // For performance as a function of time, we simple record events as they occurred, assigning them
    // each to the time that the change would have occurred.  On invalid trials, we update the probe count on the target
    // side, but we increase the wrongs, ignores and brokes on the cued side.  We do not increment the failed count on 
    // invalid trials.

	if (stimStartTimeMS == 0) {
		timeIndex = -1;
	}
	else {                  
		timeIndex = ((float)targetOnTimeMS - minTargetTimeMS) / 
										(maxTargetTimeMS - minTargetTimeMS) * kMaxTimes;
		timeIndex = MAX(0, MIN(timeIndex, kMaxTimes - 1));
	}
    NSLog(@"timeIndex %ld", timeIndex);
	if (timeIndex >= 0) {
        if (trial.validTrial) {
            [[performanceByTime[loc][kEOTCorrect] objectAtIndex:timeIndex] addValue:(eotCode == kEOTCorrect)];
            for (eot = kEOTWrong; eot <= kEOTBroke; eot++) {
                [[performanceByTime[loc][eot] objectAtIndex:timeIndex] addValue:((eot == eotCode) ? 1 : 0)];
            }
        }
        else {
            [[performanceByTime[loc][kEOTProbeCorrect] objectAtIndex:timeIndex] addValue:(eotCode == kEOTCorrect)];          
            [[performanceByTime[1 - loc][kEOTWrong] objectAtIndex:timeIndex] addValue:((eotCode == kEOTWrong) ? 1 : 0)];
            [[performanceByTime[1 - loc][kEOTBroke] objectAtIndex:timeIndex] addValue:((eotCode == kEOTBroke) ? 1 : 0)];
        }
	}
    
    // If this is one of the eots we tally, update the ignored count for all time points
    
	if (eotCode < kEOTs) {
        loc = (trial.validTrial) ? loc : 1 - loc;
		for (level = 0; level < kMaxTimes; level++) {
			[[performanceByTime[loc][kEOTIgnored] objectAtIndex:level] addValue:ignoredValue];
		}
	}
    
    // Find the least tested time bin, and update the title to show it.
    
    for (level = 0, minN = LONG_MAX; level < kMaxTimes; level++) {
		minN = MIN(minN, [[performanceByTime[loc][kEOTCorrect] objectAtIndex:level] n] +
                   [[performanceByTime[loc][kEOTWrong] objectAtIndex:level] n]);
    }
	[perfTimePlot[loc] setTitle:[NSString stringWithFormat:@"Trial Outcomes (n >= %ld)", minN]];
	[perfTimePlot[loc] setNeedsDisplay:YES];
}

@end
