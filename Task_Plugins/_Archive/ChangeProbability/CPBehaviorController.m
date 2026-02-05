//
//  CPBehaviorController.m
//  OrientationChange
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

#import "CPBehaviorController.h"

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
#define kPlotsPerRow		4
#define kPlotWidthPix		250

#define contentWidthPix		(kPlotsPerRow * kPlotWidthPix + (kPlotsPerRow + 1) * kMarginPix)
#define contentHeightPix	(2 * kPlotHeightPix + 3 * kMarginPix)
#define histRows			((long)ceil(displayedHists / (double)kHistsPerRow))
#define	displayedHists		(MIN(blockStatus.numChanges, kMaxChanges))

@implementation CPBehaviorController

- (void)checkParams;
{
	long index, p, levels;
    double stimValue;
    NSString *string;
    
	BlockStatus *pCurrent, *pLast;
	BOOL dirty = NO;
	
	pCurrent = &blockStatus;
	pLast = &lastBlockStatus;
	
	if (pCurrent->numChanges == 0) {								// not initialized yet
		return;
	}
	if (pCurrent->numChanges != pLast->numChanges) {
		dirty = YES;
		pLast->numChanges = pCurrent->numChanges;
	}
	for (index = 0; index < pCurrent->numChanges; index++) {
		if (pCurrent->changes[index] != pLast->changes[index]) {
			dirty = YES;
			pLast->changes[index] = pCurrent->changes[index];
		}
		if (pCurrent->validReps[index] != pLast->validReps[index]) {
			dirty = YES;
			pLast->validReps[index] = pCurrent->validReps[index];
		}
	}
	if (!dirty) {
		return;
	}
    levels = blockStatus.numChanges;
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < levels; index++) {
        stimValue = blockStatus.changes[index];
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
	for (p = 0; p < kNumStates; p++) {
		[perfPlot[p] setPoints:pCurrent->numChanges];
        [perfPlot[p] setTitle:[self titleForPlot:p]];
        [SDPlot[p] setPoints:pCurrent->numChanges];
        [SDPlot[p] setTitle:[self titleForPlot:p]];
    }
	[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]];
}

- (void)dealloc;
{
    [labelArray release];
    [timeLabelArray release];
	[xAxisLabelArray release];
	[super dealloc];
}

- (id)init;
{
    long index, plot, p, x, y;
    LLViewScale *viewScaling;
    
//    NSString *plotTitles[kNumStates] = {@"Left Relevant, High Probability", @"Left Relevant, Low Probability",
//        @"Right Relevant, High Probability", @"Right Relevant, Low Probability"};
    
    NSColor *outcomeColors[] = {
        [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:1.0],  // hit (green)
        [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:1.0],   // false alarm (red)
        [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:0.5],  // hit invalid (light green)
        [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:0.5]   // false alarm invalid (light red)
    };
    NSColor *SDColors[] = {
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:1.0], // d-prime (blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:1.0], // criterion (magenta)
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:0.5], // d-prime invalid (light blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:0.5]  // criterion invalid (light magenta)
    };
    
    viewScaling = [[[LLViewScale alloc] init] autorelease];
    if ((self = [super initWithWindowNibName:@"CPBehaviorController" defaults:[task defaults]]) != nil) {
		highlightedPointIndex = highlightedPlotIndex = -1;
        [[self window] setTitle:@"Behavior"];
        [[self window] setFrameAutosaveName:@"CPOriBehaviorWindow"];
        documentView = [scrollView documentView];
        labelArray = [[NSMutableArray alloc] init];
        timeLabelArray = [[NSMutableArray alloc] init];
        xAxisLabelArray = [[NSMutableArray alloc] init];
        highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
        
        // Initialize the performance (by change value) plot.  We set the color for kEOTFail to clear, because we don't
        // want to see those values.  They are mirror image to the correct data
        
        for (plot = 0; plot < kNumStates; plot++) {
            x = (plot / (kNumStates / 2) * (kPlotHeightPix + kMarginPix) + kMarginPix);
            y = (kNumStates / 2 - 1 - (plot % (kNumStates / 2))) * (kPlotHeightPix + kMarginPix) + kMarginPix;
            perfPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                              autorelease];
            for (p = 0; p < kOutcomes; p++) {
                performance[plot][p] = [[[NSMutableArray alloc] init] autorelease];
                for (index = 0; index < kMaxChanges; index++) {
                    [performance[plot][p] addObject:[[[LLBinomDist alloc] init] autorelease]];
                }
                [perfPlot[plot] addPlot:performance[plot][p] plotColor:outcomeColors[p]];
            }
            [perfPlot[plot] setXAxisLabel:@"Orientation Change"];
            [perfPlot[plot] setYAxisLabel:@"Hit and False Alarm Rates"];
            [perfPlot[plot] setXAxisTickLabels:xAxisLabelArray];
            [[perfPlot[plot] scale] setAutoAdjustYMax:NO];
            [[perfPlot[plot] scale] setHeight:1];
            [perfPlot[plot] setHighlightXRangeColor:highlightColor];
            [documentView addSubview:perfPlot[plot]];
        
        // Do the signal detection plots
        
            x = ((plot / (kNumStates / 2) + 2) * (kPlotHeightPix + kMarginPix) + kMarginPix);
            y = (kNumStates / 2 - 1 - (plot % (kNumStates / 2))) * (kPlotHeightPix + kMarginPix) + kMarginPix;
            SDPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                              autorelease];
            [SDPlot[plot] setScale:viewScaling];
            for (p = 0; p < kNumSDs; p++) {
                signals[plot][p] = [[[NSMutableArray alloc] init] autorelease];
                for (index = 0; index < kMaxChanges; index++) {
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
    }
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

- (NSString *)titleForPlot:(long)plotIndex;
{
    long level, oIndex, minN;
    
    for (level = 0, minN = LONG_MAX; level < blockStatus.numChanges; level++) {
        for (oIndex = 0; oIndex < kOutcomes / (kNumStates / 2); oIndex++) {
            minN = MIN(minN, [[performance[trial.currentState][oIndex] objectAtIndex:level] n]);
        }
    }
    return [NSString stringWithFormat:@"%@%@", [self titleForState:plotIndex],
            (minN > 0) ? [NSString stringWithFormat:@" (n >= %ld)", minN] : @""];
}

- (NSString *)titleForState:(long)stateIndex;
{
    return [NSString stringWithFormat:@"%@ Relevant, %.2f Changes",
            (stateIndex / 2) == 0 ? @"Left" : @"Right",
            (stateIndex % 2) == 0 ? blockStatus.changeProb : 1.0 - blockStatus.changeProb];
}

- (void)blockStatus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
	[self checkParams];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, plot;
    
	for (plot = 0; plot < kNumStates; plot++) {
		for (p = 0; p < kOutcomes; p++) {
			[performance[plot][p] makeObjectsPerformSelector:@selector(clear)];
		}
		for (p = 0; p < kNumSDs; p++) {
			[signals[plot][p] makeObjectsPerformSelector:@selector(clear)];
		}
	}
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)taskMode:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, taskMode;
    
	[eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
		for (p = 0; p < kNumStates; p++) {
			[perfPlot[p] setHighlightXRangeFrom:0 to:0];
			[SDPlot[p] setHighlightXRangeFrom:0 to:0];
		}
    }
}

// Called by the trial event, which occurs at the start of each trial

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	
    // Clear any existing highlighting
	
	if (highlightedPlotIndex >= 0) {
		[perfPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		[SDPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		highlightedPlotIndex = -1;
	}
    
    // Decide whether we need to do anything
    
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
    
    // Clear counter, but don't anything more on instruction trials
	
	if (trial.instructTrial) {
		return;
	}
    
    // Highlight the appropriate performance time plot
	
    highlightedPlotIndex = trial.currentState;
    if (trial.changeIndex >= 0) {
        highlightedPointIndex = trial.changeIndex;
        [perfPlot[highlightedPlotIndex]
         setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
        [SDPlot[highlightedPlotIndex]
         setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
    }
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode, stateIndex, index, invalidOffset;
    enum Outcomes outcomeIndex;
    float falseAlarmRate, hitRate, falseAlarmZ, hitZ, stimValue;
	LLBinomDist *pFADist, *pHitDist, *pDist;
    NSString *outcomeLabels[kOutcomes] = {@"Hits Valid", @"FAs Valid", @"Hits Invalid", @"FAs Invalid"};

    
    // No update on instruction trials
    
	if (trial.instructTrial) {
		return;
	}
    
    [eventData getBytes:&eotCode length:sizeof(long)];
    invalidOffset = (trial.probeSide == trial.relevantSide) ? 0 : kNumStates / 2;
    stateIndex = (trial.currentState + (kNumStates / 2)) % kNumStates;
        
    // For behavior as a function of orientation change, we need to convert the EOT code into an Outcome	
    
    if (trial.sideChangeDeg[trial.probeSide] != 0.0 && (eotCode == kEOTCorrect || eotCode == kEOTFailed)) {
        [[performance[stateIndex][kHit + invalidOffset] objectAtIndex:trial.changeIndex]
                        addValue:(eotCode == kEOTCorrect) ? 1 : 0];
    }
    if (trial.sideChangeDeg[trial.probeSide] == 0.0 && (eotCode == kEOTCorrect || eotCode == kEOTWrong)) {
        for (index = 0; index < blockStatus.numChanges; index++) {  // FA count against all orientation changes
            [[performance[stateIndex][kFA + invalidOffset] objectAtIndex:index]
                        addValue:(eotCode == kEOTCorrect) ? 0 : 1];
        }
    }
	[perfPlot[stateIndex] setTitle:[self titleForPlot:stateIndex]];
	[perfPlot[stateIndex] setNeedsDisplay:YES];
    
	// Update the signal detection plot
    
    pFADist = [performance[stateIndex][kFA + invalidOffset] objectAtIndex:trial.changeIndex];
    if ([pFADist n] > 5) {
        falseAlarmRate = [pFADist mean];
        if (falseAlarmRate < 0.01 || falseAlarmRate > 0.99) {
            [signals[stateIndex][kCriterion + invalidOffset] makeObjectsPerformSelector:@selector(clear)];
        }
        else {
            falseAlarmZ = [self normsinv:(1.0 - falseAlarmRate)];
//            NSLog(@"rate: %.2f  normsinverse: %.2f", 1.0 - falseAlarmRate, falseAlarmZ);
            for (index = 0; index < blockStatus.numChanges; index++) {  // FA count against all orientation changes
                    [[signals[stateIndex][kCriterion + invalidOffset] objectAtIndex:index]
                        addValue:[self normsinv:(1.0 - falseAlarmRate)]];
            }
        }
        [SDPlot[stateIndex] setNeedsDisplay:YES];
        pHitDist = [performance[stateIndex][kHit + invalidOffset] objectAtIndex:trial.changeIndex];
        if ([pHitDist n] > 5) {
            hitRate = [pHitDist mean];
            if (hitRate < 0.01 || hitRate > 0.99) {
                [[signals[stateIndex][kDPrime + invalidOffset] objectAtIndex:trial.changeIndex] clear];
            }
            else {
                hitZ = -[self normsinv:(1.0 - hitRate)];
                [[signals[stateIndex][kDPrime + invalidOffset] objectAtIndex:trial.changeIndex]
                    addValue:hitZ + falseAlarmZ];
            }
        }
        [SDPlot[stateIndex] setTitle:[self titleForPlot:stateIndex]];
        for (index = 0; index < kNumStates; index++) {            // redisplay all in case scale has changed
            [SDPlot[index] setNeedsDisplay:YES];
        }
    }
    
    // Report performance
    
    for (stateIndex = 0; stateIndex < kNumStates; stateIndex++) {
        NSLog(@"%@:", [self titleForState:stateIndex]);
        for (outcomeIndex = 0; outcomeIndex < kOutcomes; outcomeIndex++) {
            NSLog(@"  %@:", outcomeLabels[outcomeIndex]);
            for (index = 0; index < blockStatus.numChanges; index++) {
                stimValue = blockStatus.changes[index];
                pDist = [performance[stateIndex][outcomeIndex] objectAtIndex:index];
                if ([pDist n] == 0) {
                    NSLog(@"    %@:",
                          [NSString stringWithFormat:@"%.*f%@", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                           stimValue, [NSString stringWithUTF8String:"\xC2\xB0"]]);
                }
                else {
                    NSLog(@"    %@: %ld of %.0f",
                      [NSString stringWithFormat:@"%.*f%@", [LLTextUtil precisionForValue:stimValue significantDigits:2],
                      stimValue, [NSString stringWithUTF8String:"\xC2\xB0"]],
                      lroundl([pDist mean] * [pDist n]), [pDist n]);
                }
            }
        }
    }
}

@end
