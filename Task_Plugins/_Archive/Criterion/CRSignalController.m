//
//  CRSignalController.m
//  Criterion
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2013. All rights reserved.
//

#define NoGlobals

#import "CRSignalController.h"

#define  A1  (-3.969683028665376e+01)
#define  A2   2.209460984245205e+02
#define  A3  (-2.759285104469687e+02)
#define  A4   1.383577518672690e+02
#define  A5  (-3.066479806614716e+01)
#define  A6   2.506628277459239e+00

#define  B1  (-5.447609879822406e+01)
#define  B2   1.615858368580409e+02
#define  B3  (-1.556989798598866e+02)
#define  B4   6.680131188771972e+01
#define  B5  (-1.328068155288572e+01)

#define  C1  (-7.784894002430293e-03)
#define  C2  (-3.223964580411365e-01)
#define  C3  (-2.400758277161838e+00)
#define  C4  (-2.549732539343734e+00)
#define  C5   4.374664141464968e+00
#define  C6   2.938163982698783e+00

#define  D1   7.784695709041462e-03
#define  D2   3.224671290700398e-01
#define  D3   2.445134137142996e+00
#define  D4   3.754408661907416e+00

#define P_LOW   0.02425
#define P_HIGH  0.97575         // P_high = 1 - p_low

#define kMarginPix			10
#define kPlotHeightPix		250
#define kPlotsPerRow		kLocations
#define kPlotWidthPix		250

#define contentWidthPix		(kPlotsPerRow * kPlotWidthPix + (kPlotsPerRow + 1) * kMarginPix)
#define contentHeightPix	(2 * kPlotHeightPix + 3 * kMarginPix)

@implementation CRSignalController

- (void)checkParams;
{
	long index, p, levels;
    double stimValue;
    NSString *string;
    
	BlockStatus *pCurrent, *pLast;
	BOOL dirty = NO;
	
	pCurrent = &blockStatus;
	pLast = &lastBlockStatus;
	
	if (pCurrent->changes == 0) {								// not initialized yet
		return;
	}
	if (pCurrent->changes != pLast->changes) {
		dirty = YES;
		pLast->changes = pCurrent->changes;
	}
	for (index = 0; index < pCurrent->changes; index++) {
		if (pCurrent->orientationChangeDeg[index] != pLast->orientationChangeDeg[index]) {
			dirty = YES;
			pLast->orientationChangeDeg[index] = pCurrent->orientationChangeDeg[index];
		}
		if (pCurrent->validReps[index] != pLast->validReps[index]) {
			dirty = YES;
			pLast->validReps[index] = pCurrent->validReps[index];
		}
	}
	if (!dirty) {
		return;
	}
    levels = blockStatus.changes;
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < levels; index++) {
        stimValue = blockStatus.orientationChangeDeg[index];
        string = [NSString stringWithFormat:@"%.*f%@", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                  stimValue, [NSString stringWithUTF8String:"\xC2\xB0"]];
        [labelArray addObject:string];
        if ((levels >= 6) && ((index % 2) == (levels % 2))) {
            [xAxisLabelArray addObject:@""];
        }
        else {
            [xAxisLabelArray addObject:string];
        }
    }
	for (p = 0; p < kLocations; p++) {
		[perfPlot[p] setPoints:pCurrent->changes];
        [perfPlot[p] setTitle:[self titleForPlot:p]];
        [SDPlot[p] setPoints:pCurrent->changes];
        [SDPlot[p] setTitle:[self titleForPlot:p]];
    }
	[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]];
}

- (void)dealloc;
{
    [labelArray release];
    [stimDescs release];
    [stimTimes release];
    [timeLabelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id)init;
{
    long index, plot, p, v, x, y;
    LLViewScale *viewScaling;
    
//    NSString *plotTitles[kLocations] = {@"Left Relevant, High Probability", @"Left Relevant, Low Probability",
//        @"Right Relevant, High Probability", @"Right Relevant, Low Probability"};
    
    NSColor *outcomeColors[kValids][2] = {
        {[NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:1.0],  // hit (green)
            [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:1.0]},   // false alarm (red)
        {[NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:0.5],  // hit invalid (light green)
            [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:0.5]}   // false alarm invalid (light red)
    };
    NSColor *SDColors[] = {
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:1.0], // d-prime (blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:1.0], // criterion (magenta)
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:0.5], // d-prime invalid (light blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:0.5]  // criterion invalid (light magenta)
    };
    
    viewScaling = [[[LLViewScale alloc] init] autorelease];
    if ((self = [super initWithWindowNibName:@"CRSignalController" defaults:[task defaults]]) == nil) {
        return self;
    }
    highlightedPointIndex = highlightedPlotIndex = -1;
    [[self window] setTitle:@"Signal Detection Analysis"];
    [[self window] setFrameAutosaveName:@"CRSignalWindow"];
    documentView = [scrollView documentView];
    labelArray = [[NSMutableArray alloc] init];
    stimDescs = [[NSMutableArray alloc] init];
    stimTimes = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    
    // Initialize the performance (by change value) plot.  We set the color for kEOTFail to clear, because we don't
    // want to see those values.  They are mirror image to the correct data
    
    for (plot = 0; plot < kLocations; plot++) {
        x = (plot * (kPlotHeightPix + kMarginPix) + kMarginPix);
        y = (kPlotHeightPix + kMarginPix) + kMarginPix;
        perfPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                          autorelease];
        for (v = 0; v < kValids; v++) {
            for (p = 0; p < kOutcomes; p++) {
                performance[plot][v][p] = [[NSMutableArray alloc] init];
                for (index = 0; index < kMaxOriChanges; index++) {
                    [performance[plot][v][p] addObject:[[[LLBinomDist alloc] init] autorelease]];
                }
                if (p <= kFA) {                 // only plot hits and FAs, others are redundant
                    [perfPlot[plot] addPlot:performance[plot][v][p] plotColor:outcomeColors[v][p]];
                    [performance[plot][v][p] release];
                }
            }
        }
        [perfPlot[plot] setXAxisLabel:@"Orientation Change"];
        [perfPlot[plot] setYAxisLabel:@"Hit and False Alarm Rates"];
        [perfPlot[plot] setXAxisTickLabels:xAxisLabelArray];
        [[perfPlot[plot] scale] setAutoAdjustYMax:NO];
        [[perfPlot[plot] scale] setHeight:1];
        [perfPlot[plot] setHighlightXRangeColor:highlightColor];
        [documentView addSubview:perfPlot[plot]];
    
    // Do the signal detection plots
    
        y = kMarginPix;
        SDPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                          autorelease];
        [SDPlot[plot] setScale:viewScaling];
        for (p = 0; p < kNumSDs; p++) {
            signals[plot][p] = [[[NSMutableArray alloc] init] autorelease];
            for (index = 0; index < kMaxOriChanges; index++) {
                [signals[plot][p] addObject:[[[LLPointDist alloc] init] autorelease]];
            }
            [SDPlot[plot] addPlot:signals[plot][p] plotColor:SDColors[p]];
        }
        [SDPlot[plot] setXAxisLabel:@"Orientation Change"];
        [SDPlot[plot] setYAxisLabel:@"d' and Criterion"];
        [SDPlot[plot] setXAxisTickLabels:xAxisLabelArray];
        [[SDPlot[plot] scale] setAutoAdjustYMax:YES];
        [[SDPlot[plot] scale] setAutoAdjustYMin:YES];
        [[SDPlot[plot] scale] setHeight:1];
        [SDPlot[plot] setHighlightXRangeColor:highlightColor];
        [SDPlot[plot] setHighlightYRangeFrom:-0.01 to:0.01];
        [documentView addSubview:SDPlot[plot]];
    }
    
    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];
    [documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
    [super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
    
    [self checkParams];
    [super windowDidLoad];
    
    return self;
}

- (long double)normsinv:(long double)p;
{
    long double x, q, r, u, e;
    
    if ((0 < p) && (p < P_LOW)) {
        q = sqrt(-2.0 * log(p));
        x = (((((C1 * q + C2) * q + C3) * q + C4) * q + C5) * q + C6) / ((((D1 * q + D2) * q + D3) * q + D4) * q + 1);
    }
    else {
        if ((P_LOW <= p) && (p <= P_HIGH)) {
            q = p - 0.5;
            r = q * q;
            x = (((((A1 * r + A2) * r + A3) * r + A4) * r + A5) * r + A6) * q /
                                (((((B1 * r + B2) * r + B3) * r + B4) * r + B5) * r + 1);
        }
        else {
            if ((P_HIGH < p) && (p < 1)) {
                q = sqrt(-2.0 * log(1.0 - p));
                x = -(((((C1 * q + C2) * q + C3) * q + C4) * q + C5) * q + C6) /
                                ((((D1 * q + D2) * q + D3) * q + D4) * q + 1);
            }
        }
    }
    
    // If you are compiling this under UNIX OR LINUX, you may uncomment this block for better accuracy.
    
    if ((0 < p) && (p < 1)) {
        e = 0.5 * erfc(-x / sqrt(2.0)) - p;
        u = e * sqrt(2.0 * M_PI) * exp(x * x / 2.0);
        x = x - u / (1.0 + x * u / 2.0);
    }
    return x;
}

- (void)reportPerformance;
{
    long index, validIndex, outcomeIndex, correctLoc;
    float stimValue;
    NSString *countStrings[kOutcomes];
    LLBinomDist *pDist;
    
    NSLog(@" ");
    NSLog(@" ");
    NSLog(@"Trial counts");
    for (correctLoc = 0; correctLoc < kLocations; correctLoc++) {
        for (validIndex = 0; validIndex < kValids; validIndex++) {
            NSLog(@" ");
            NSLog(@"%@ %@:  Hits   Misses   FAs     CRs", (validIndex == kValid) ? @"Valid" : @"Inval",
                  [self titleForLocation:correctLoc]);
            for (index = 0; index < blockStatus.changes; index++) {
                for (outcomeIndex = 0; outcomeIndex < kOutcomes; outcomeIndex++) {
                    switch (outcomeIndex) {
                        case kFA:
                            pDist = [performance[correctLoc][validIndex][kMiss] objectAtIndex:index];
                            break;
                        case kMiss:
                            pDist = [performance[correctLoc][validIndex][kFA] objectAtIndex:index];
                            break;
                        default:
                            pDist = [performance[correctLoc][validIndex][outcomeIndex] objectAtIndex:index];
                            break;
                    }
                    if ([pDist n] == 0) {
                        countStrings[outcomeIndex] = @"       -";
                    }
                    else {
                        countStrings[outcomeIndex] = [NSString stringWithFormat:@"%8ld",
                            lroundl([pDist mean] * [pDist n])];
                    }
                }
                stimValue = blockStatus.orientationChangeDeg[index];
                NSLog(@" %@: %@%@%@%@", [NSString stringWithFormat:@"%4.1f%@",
                     stimValue, [NSString stringWithUTF8String:"\xC2\xB0"]],
                      countStrings[kHit], countStrings[kFA], countStrings[kMiss], countStrings[kCR]);
           }
        }
    }
}

- (NSString *)titleForLocation:(long)loc;
{
    return (loc == kAttend0) ? @"Left" : @"Right";
}

- (NSString *)titleForPlot:(long)plotIndex;
{
    long level, oIndex, vIndex, minN;
    
    for (level = 0, minN = LONG_MAX; level < blockStatus.changes; level++) {
        for (vIndex = 0; vIndex < kValids; vIndex++) {
            for (oIndex = 0; oIndex <= kFA; oIndex++) {
                minN = MIN(minN, [[performance[plotIndex][vIndex][oIndex] objectAtIndex:level] n]);
            }
        }
    }
    return [NSString stringWithFormat:@"%@%@", [self titleForLocation:plotIndex],
            (minN > 0) ? [NSString stringWithFormat:@" (n >= %ld)", minN] : @""];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
	[self checkParams];
}

// Catch trials count CR and FA

- (void)myTrialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    BOOL countCRs;
    long myEOTCode, correctLoc, index, lIndex, invalidOffset;
    enum Valids validIndex;
    float falseAlarmRate, hitRate, falseAlarmZ, hitZ;
    StimDesc stimDesc;
	LLBinomDist *pFADist, *pHitDist;
    NSValue *value;
    NSNumber *number;
    NSEnumerator *stimEnumerator, *timeEnumerator;
    long trialEndTime = [eventTime longValue];
    
	if (trial.instructTrial || trial.primingTrial) {                                  // No update on instruction
		return;
	}
    if ([stimDescs count] == 0) {                               // Don't update early aborts
        return;
    }
    [eventData getBytes:&myEOTCode length:sizeof(long)];
    if (myEOTCode == kMyEOTBroke) {                             // Don't count trials with breaks
        return;
    }
    validIndex = 1 - trial.validTrial;
    correctLoc =  trial.correctLoc;
    
    // For behavior as a function of orientation change, we need to convert the EOT code into an outcome
    
    countCRs = YES;                                             // count CR from hits, misses, FA and catch trials
    switch (myEOTCode) {
        case kMyEOTCorrect:                                     // hit
        case kMyEOTMissed:                                      // miss
            if (trial.catchTrial) {                             // catch trials don't count for hits or misses
                break;
            }
            [[performance[correctLoc][validIndex][kHit] objectAtIndex:trial.orientationChangeIndex]
                                        addValue:(myEOTCode == kMyEOTCorrect) ? 1 : 0];
            [[performance[correctLoc][validIndex][kMiss] objectAtIndex:trial.orientationChangeIndex]
                                        addValue:(myEOTCode == kMyEOTCorrect) ? 0 : 1];
            break;
        case kMyEOTEarlyToValid:                                // FA to valid count against all orientation changes
            for (index = 0; index < blockStatus.changes; index++) {
                [[performance[trial.attendLoc][kValid][kFA] objectAtIndex:index] addValue:1];
                [[performance[trial.attendLoc][kValid][kCR] objectAtIndex:index] addValue:0];
            }
            break;
       case kMyEOTEarlyToInvalid:                               // FA to invalid count against all orientation changes
            for (index = 0; index < blockStatus.changes; index++) {
                [[performance[1 - trial.attendLoc][kInvalid][kFA] objectAtIndex:index] addValue:1];
                [[performance[1 - trial.attendLoc][kInvalid][kCR] objectAtIndex:index] addValue:0];
            }
            break;
        default:                                                // do nothing for breaks and ignores
            countCRs = NO;
            break;
    }
    
    // Count CRs on hits, misses, FAs and catch trials.

    if (countCRs) {                                             // count CRs for stimuli before response
        stimEnumerator = [stimDescs objectEnumerator];
        timeEnumerator = [stimTimes objectEnumerator];
        value = [stimEnumerator nextObject];                    // always disregard the first stimulus in each trial
        number = [timeEnumerator nextObject];
        while (value = [stimEnumerator nextObject]) {           // For each stimulus
            [value getValue:&stimDesc];
            number = [timeEnumerator nextObject];
            if ([number longValue] + stimSetting.stimDurationMS + stimSetting.interStimMS >= trialEndTime) {
                break;                                          // if this stim is after the response, we're done
            }
            if (stimDesc.stim0Type == kTargetStim || stimDesc.stim1Type == kTargetStim) {   // quit at target stimulus
                break;                                          // if this is a target stimulus, we're done
            }
            lIndex = (trial.attendLoc == kAttend0);             // get the location index
            for (index = 0; index < blockStatus.changes; index++) { // count CRs across all orientation changes
                [[performance[kAttend0][1 - lIndex][kCR] objectAtIndex:index] addValue:1];
                [[performance[kAttend0][1 - lIndex][kFA] objectAtIndex:index] addValue:0];
                [[performance[kAttend1][lIndex][kCR] objectAtIndex:index] addValue:1];  // CRs count for both sides
                [[performance[kAttend1][lIndex][kFA] objectAtIndex:index] addValue:0];
            }
        }
    }
    for (index = 0; index < kLocations; index++) {
        [perfPlot[index] setTitle:[self titleForPlot:index]];
        [perfPlot[index] setNeedsDisplay:YES];
    }
    
	// Update the signal detection plot
    
    pFADist = [performance[correctLoc][validIndex][kFA] objectAtIndex:trial.orientationChangeIndex];
    invalidOffset = (trial.validTrial) ? 0 : kNumSDs / 2;
    if ([pFADist n] > 5) {
        falseAlarmRate = [pFADist mean];
        if (falseAlarmRate < 0.01 || falseAlarmRate > 0.99) {
            [signals[correctLoc][kCriterion + invalidOffset] makeObjectsPerformSelector:@selector(clear)];
        }
        else {
            falseAlarmZ = [self normsinv:(1.0 - falseAlarmRate)];
            for (index = 0; index < blockStatus.changes; index++) {  // FA count against all orientation changes
                    [[signals[correctLoc][kCriterion + invalidOffset] objectAtIndex:index]
                        addValue:[self normsinv:(1.0 - falseAlarmRate)]];
            }
        }
    }
    pHitDist = [performance[correctLoc][validIndex][kHit] objectAtIndex:trial.orientationChangeIndex];
    if ([pHitDist n] > 5) {
        hitRate = [pHitDist mean];
        if ((hitRate < 0.01 || hitRate > 0.99) || (falseAlarmRate < 0.01 || falseAlarmRate > 0.99)) {
            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:trial.orientationChangeIndex] clear];
        }
        else {
            hitZ = -[self normsinv:(1.0 - hitRate)];
            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:trial.orientationChangeIndex]
                addValue:hitZ + falseAlarmZ];
        }
    }
    [SDPlot[correctLoc] setTitle:[self titleForPlot:correctLoc]];
    for (index = 0; index < kLocations; index++) {            // redisplay all in case scale has changed
        [SDPlot[index] setNeedsDisplay:YES];
    }
    [self reportPerformance];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, v, plot;
    
	for (plot = 0; plot < kLocations; plot++) {
		for (p = 0; p < kOutcomes; p++) {
            for (v = 0; v < kValids; v++) {
                [performance[plot][v][p] makeObjectsPerformSelector:@selector(clear)];
            }
		}
		for (p = 0; p < kNumSDs; p++) {
			[signals[plot][p] makeObjectsPerformSelector:@selector(clear)];
		}
	}
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)stimSetting:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimSetting length:sizeof(StimSetting)];
    minTargetIndex = stimSetting.minTargetOnTimeMS / (stimSetting.stimDurationMS + stimSetting.interStimMS);
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc stimDesc;
	
	[eventData getBytes:&stimDesc length:sizeof(StimDesc)];
    if (stimDesc.index >= minTargetIndex) {
        [stimDescs addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
        [stimTimes addObject:eventTime];
    }
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, taskMode;
    
	[eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
		for (p = 0; p < kLocations; p++) {
			[perfPlot[p] setHighlightXRangeFrom:0 to:0];
			[SDPlot[p] setHighlightXRangeFrom:0 to:0];
		}
    }
}

// Called by the trial event, which occurs at the start of each trial

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [stimDescs removeAllObjects];           // clear all the records of stimulus presentations
    [stimTimes removeAllObjects];

    // Clear any existing highlighting
	
	if (highlightedPlotIndex >= 0) {
		[perfPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		[SDPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		highlightedPlotIndex = -1;
	}
    
    // Decide whether we need to do anything
    
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
    
    // Clear counters, but don't anything more on instruction trials
	
	if (trial.instructTrial || trial.primingTrial) {
		return;
	}
    
    // Highlight the appropriate performance time plot
	
    highlightedPlotIndex = trial.attendLoc;
    if (trial.orientationChangeIndex >= 0) {
        highlightedPointIndex = trial.orientationChangeIndex;
        [perfPlot[highlightedPlotIndex]
         setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
        [SDPlot[highlightedPlotIndex]
         setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
    }
}

@end
