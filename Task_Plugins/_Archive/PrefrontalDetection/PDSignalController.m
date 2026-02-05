//
//  PDSignalController.m
//  PrefrontalDetection
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2013. All rights reserved.
//

#define NoGlobals

#import "PDSignalController.h"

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
#define kMaxPlotPoints      12
#define kPlotHeightPix		250
#define kPlotsPerRow		kLocations
#define kPlotWidthPix		250

#define contentWidthPix		(kPlotsPerRow * kPlotWidthPix + (kPlotsPerRow + 1) * kMarginPix)
#define contentHeightPix	(2 * kPlotHeightPix + 3 * kMarginPix)

@implementation PDSignalController

- (void)checkParams;
{
	long index, sIndex, tIndex, p;
    float *pOri;
    double stimValue;
    NSString *string;
    
	BlockStatus *pCurrent, *pLast;
	BOOL dirty = NO;
	
	pCurrent = &blockStatus;
	pLast = &lastBlockStatus;
	
	if (pCurrent->numOri == 0) {								// not initialized yet
		return;
	}
	if (pCurrent->numOri != pLast->numOri) {
		dirty = YES;
		pLast->numOri = pCurrent->numOri;
	}
    if (pCurrent->invalidChangeDeg != pLast->invalidChangeDeg) {
        dirty = YES;
		pLast->invalidChangeDeg = pCurrent->invalidChangeDeg;
    }
	for (index = 0; index < pCurrent->numOri; index++) {
		if (pCurrent->orientationsDeg[index] != pLast->orientationsDeg[index]) {
			dirty = YES;
			pLast->orientationsDeg[index] = pCurrent->orientationsDeg[index];
		}
	}
	if (!dirty) {
		return;
	}
    pOri = blockStatus.orientationsDeg;
    minOriChangeDeg = FLT_MAX;
    maxOriChangeDeg = 0.0;
    for (sIndex = 0; sIndex < blockStatus.numOri - 1; sIndex++) {
        for (tIndex = sIndex + 1; tIndex < blockStatus.numOri; tIndex++) {
            maxOriChangeDeg = MAX(maxOriChangeDeg, fabs(pOri[sIndex] - pOri[tIndex]));
            minOriChangeDeg = MIN(minOriChangeDeg, fabs(pOri[sIndex] - pOri[tIndex]));
        }
    }
    maxOriChangeDeg = MAX(maxOriChangeDeg, blockStatus.invalidChangeDeg);
    minOriChangeDeg = MIN(minOriChangeDeg, blockStatus.invalidChangeDeg);
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (index = 0; index < kMaxPlotPoints; index++) {
        if ((index > 0) && !(index % 2)) {
            [xAxisLabelArray addObject: @""];
        }
        else {
            stimValue = [self valueForChangeIndex:index];
            if (index == 0) {
                string = [NSString stringWithUTF8String:"0\xC2\xB0"];
            }
            else {
                string = [NSString stringWithFormat:@"%.*f%@",
                          [LLTextUtil precisionForValue:stimValue significantDigits:2],
                          stimValue, [NSString stringWithUTF8String:"\xC2\xB0"]];
            }
            [labelArray addObject:string];
            [xAxisLabelArray addObject:string];
        }
    }
	for (p = 0; p < kLocations; p++) {
        [hitPlot[p] setTitle:[self titleForPlot:p]];
        [PDPlot[p] setTitle:[self titleForPlot:p]];
    }
	[self reset:[NPData data] eventTime:[NSNumber numberWithLong:0L]];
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
    long index, plot, p, v, x, y;
    LLViewScale *viewScaling;
    
    NSColor *outcomeColors[kValids][kOutcomePlots] = {
        {   [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:1.0],  // hit (green)
            [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:1.0],  // false alarm (red)
            [NSColor clearColor],                                           // Miss (not Used
            [NSColor clearColor],                                           // CR (not used)
            [NSColor blueColor],                                            // broke trials
            [NSColor grayColor],                                            // ignored trials
            [NSColor colorWithDeviceRed:0.9 green:0.5 blue:0.3 alpha:1.0]}, // misdirected trials
        {   [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.2 alpha:0.5],  // hit invalid (light green)
            [NSColor colorWithDeviceRed:0.8 green:0.1 blue:0.0 alpha:0.5],  // false alarm invalid (light red)
            [NSColor clearColor],                                           // Miss (not Used
            [NSColor clearColor],                                           // CR (not used)
            [NSColor blueColor],                                            // broke trials
            [NSColor grayColor],                                            // ignored trials
            [NSColor colorWithDeviceRed:0.9 green:0.5 blue:0.3 alpha:1.0]}  // misdirected trials

    };
    NSColor *PDColors[] = {
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:1.0],      // d-prime (blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:1.0],      // criterion (magenta)
        [NSColor colorWithDeviceRed:0.3 green:0.3 blue:1.0 alpha:0.5],      // d-prime invalid (light blue)
        [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.8 alpha:0.5]       // criterion invalid (light magenta)
    };
    
    if ((self = [super initWithWindowNibName:@"PDSignalController" defaults:[task defaults]]) == nil) {
        return self;
    }
    highlightedPlotIndex = highlightedPointIndex = -1;
    [[self window] setTitle:@"Signal Detection Analysis"];
    [[self window] setFrameAutosaveName:@"PDSignalWindow"];
    documentView = [scrollView documentView];
    labelArray = [[NSMutableArray alloc] init];
    timeLabelArray = [[NSMutableArray alloc] init];
    xAxisLabelArray = [[NSMutableArray alloc] init];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    viewScaling = [[[LLViewScale alloc] init] autorelease];
    
    for (plot = 0; plot < kLocations; plot++) {
 
        // Initialize the hit/FA by change value plot.  We set the color for kEOTFail to clear, because we don't
        // want to see those values.  They are mirror image to the correct data

        x = (plot * (kPlotHeightPix + kMarginPix) + kMarginPix);
        y = (kPlotHeightPix + kMarginPix) + kMarginPix;
        hitPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                          autorelease];
        for (v = 0; v < kValids; v++) {
            for (p = 0; p < kOutcomePlots; p++) {
                hits[plot][v][p] = [[NSMutableArray alloc] init];
                for (index = 0; index < kMaxPlotPoints; index++) {
                    [hits[plot][v][p] addObject:[[[LLBinomDist alloc] init] autorelease]];
                }
                if (p <= kFA) {                 // only plot hits and FAs, others are redundant
                    [hitPlot[plot] addPlot:hits[plot][v][p] plotColor:outcomeColors[v][p]];
                    [hits[plot][v][p] release];
                }
                if (p >= kPDBroke) {
                    [hitPlot[plot] addPlot:hits[plot][v][p] plotColor:outcomeColors[v][p]];
                    [hits[plot][v][p] release];
                }
            }
        }
        [hitPlot[plot] setXAxisLabel:@"Orientation Change"];
        [hitPlot[plot] setYAxisLabel:@"Hit and False Alarm Rates"];
        [hitPlot[plot] setXAxisTickLabels:xAxisLabelArray];
        [[hitPlot[plot] scale] setAutoAdjustYMax:NO];
        [[hitPlot[plot] scale] setHeight:1];
        [hitPlot[plot] setHighlightXRangeColor:highlightColor];
		[hitPlot[plot] setPoints:kMaxPlotPoints];
        [documentView addSubview:hitPlot[plot]];
    
    // Do the signal detection plots
    
        y = kMarginPix;
        PDPlot[plot] = [[[LLPlotView alloc] initWithFrame:NSMakeRect(x, y, kPlotWidthPix, kPlotHeightPix)]
                          autorelease];
        [PDPlot[plot] setScale:viewScaling];
        for (p = 0; p < kNumPDPlots; p++) {
            signals[plot][p] = [[[NSMutableArray alloc] init] autorelease];
            for (index = 0; index < kMaxPlotPoints; index++) {
                [signals[plot][p] addObject:[[[LLPointDist alloc] init] autorelease]];
            }
            [PDPlot[plot] addPlot:signals[plot][p] plotColor:PDColors[p]];
        }
        [PDPlot[plot] setXAxisLabel:@"Orientation Change"];
        [PDPlot[plot] setYAxisLabel:@"d' and PrefrontalDetection"];
        [PDPlot[plot] setXAxisTickLabels:xAxisLabelArray];
        [[PDPlot[plot] scale] setAutoAdjustYMax:YES];
        [[PDPlot[plot] scale] setAutoAdjustYMin:YES];
        [[PDPlot[plot] scale] setHeight:1];
        [PDPlot[plot] setHighlightXRangeColor:highlightColor];
        [PDPlot[plot] setHighlightYRangeColor:highlightColor];
        [PDPlot[plot] setHighlightYRangeFrom:-0.02 to:0.02];
        [PDPlot[plot] setPoints:kMaxPlotPoints];
        [documentView addSubview:PDPlot[plot]];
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

// Return the index forthe plot point for the orientation change on this trial

- (long)plotPointForChangeDeg;
{
    long index;
    float logChangeDeg, logMinChangeDeg, logMaxChangeDeg;
    
    if (trial.matchTrial) {
        index = 0;
    }
    else {
        logChangeDeg = log(fabs(trial.trialSide[trial.correctLoc].oriChangeDeg));
        logMinChangeDeg = log(minOriChangeDeg);
        logMaxChangeDeg = log(maxOriChangeDeg);
        if (logMaxChangeDeg <= logMinChangeDeg) {
            index = kMaxPlotPoints - 1;
        }
        else {
            index = (logChangeDeg - logMinChangeDeg) / (logMaxChangeDeg - logMinChangeDeg) * (kMaxPlotPoints - 2) + 1;
        }
    }
    return index;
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
            NSLog(@"%@ %@:  Hits   Misses   FAs     PDs", (validIndex == kValid) ? @"Valid" : @"Inval",
                  [self titleForLocation:correctLoc]);
            for (index = 0; index < blockStatus.numOri; index++) {
                for (outcomeIndex = 0; outcomeIndex < kOutcomes; outcomeIndex++) {
                    switch (outcomeIndex) {
                        case kFA:
                            pDist = [hits[correctLoc][validIndex][kMiss] objectAtIndex:index];
                            break;
                        case kMiss:
                            pDist = [hits[correctLoc][validIndex][kFA] objectAtIndex:index];
                            break;
                        default:
                            pDist = [hits[correctLoc][validIndex][outcomeIndex] objectAtIndex:index];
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
                stimValue = blockStatus.orientationsDeg[index];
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
    
    for (level = 0, minN = LONG_MAX; level < blockStatus.numOri; level++) {
        for (vIndex = 0; vIndex < kValids; vIndex++) {
            for (oIndex = 0; oIndex <= kFA; oIndex++) {
                minN = MIN(minN, [[hits[plotIndex][vIndex][oIndex] objectAtIndex:level] n]);
            }
        }
    }
    return [NSString stringWithFormat:@"%@%@", [self titleForLocation:plotIndex],
            (minN > 0) ? [NSString stringWithFormat:@" (n >= %ld)", minN] : @""];
}

- (float)valueForChangeIndex:(long)index;
{
    float value, logMin, logMax;
    
    if (index < 0 || index >= kMaxPlotPoints) {
        NSLog(@"[PDSignalController valueForChangeIndex:] invalide index %ld", index);
        value = -1;
    }
    else if (index == 0) {
        value = 0.0;
    }
    else {
        logMax = log(maxOriChangeDeg);
        logMin = log(minOriChangeDeg);
        value = exp(logMin + (index - 1) * (logMax - logMin) / (kMaxPlotPoints - 2));
    }
    return value;
}

- (void)blockStatus:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&blockStatus length:sizeof(BlockStatus)];
	[self checkParams];
}

- (void)signalDetectResult:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&SDResult length:sizeof(long)];
}

- (void)incompleteCode:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&incompleteCode length:sizeof(long)];
}

- (void)reset:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, v, plot;
    
	for (plot = 0; plot < kLocations; plot++) {
		for (p = 0; p < kOutcomePlots; p++) {
            for (v = 0; v < kValids; v++) {
                [hits[plot][v][p] makeObjectsPerformSelector:@selector(clear)];
            }
		}
		for (p = 0; p < kNumPDPlots; p++) {
			[signals[plot][p] makeObjectsPerformSelector:@selector(clear)];
		}
	}
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)stimSetting:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimSetting length:sizeof(StimSetting)];
	[self checkParams];
}

- (void)taskMode:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    long p, taskMode;
    
	[eventData getBytes:&taskMode length:sizeof(long)];
    if (taskMode == kTaskIdle) {
		for (p = 0; p < kLocations; p++) {
			[hitPlot[p] setHighlightXRangeFrom:0 to:0];
			[PDPlot[p] setHighlightXRangeFrom:0 to:0];
		}
    }
}

// Called by the trial event, which occurs at the start of each trial

- (void)trial:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (highlightedPointIndex >= 0) {        // Clear any existing highlighting
		[hitPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		[PDPlot[highlightedPlotIndex] setHighlightXRangeFrom:0 to:0];
		highlightedPointIndex = -1;
	}
    
    // Decide whether we need to do anything
    
	[eventData getBytes:&trial length:sizeof(TrialDesc)];
	if (trial.instructTrial || trial.decoyTrial || trial.redoingError) {    // Don't do anything on instruction or decoy trials
		return;
	}
    
    // Highlight the appropriate performance time plot
    highlightedPlotIndex = trial.correctLoc;
    highlightedPointIndex = [self plotPointForChangeDeg];
    [hitPlot[highlightedPlotIndex]
            setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
    [PDPlot[highlightedPlotIndex]
            setHighlightXRangeFrom:highlightedPointIndex - 0.25 to:highlightedPointIndex + 0.25];
}

- (void)trialEnd:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode, correctLoc, index, invalidOffset, changeIndex, ignoredValue, brokeValue;
    enum Valids validIndex;
    float falseAlarmRate, hitRate, falseAlarmZ, hitZ;
	LLBinomDist *pFADist, *pHitDist;

	if (trial.instructTrial || trial.decoyTrial) {   // No update on instruction, decoy, or repeated error trials
		return;
	}
    [eventData getBytes:&eotCode length:sizeof(long)];
    correctLoc =  trial.correctLoc;
    validIndex = 1 - trial.validTrial;
    
    // Count misdirected saccades
    for (index = 0; index < kMaxPlotPoints; index++) {
        if (incompleteCode == kMisdirected) {
            [[hits[correctLoc][validIndex][kPDMisdirected] objectAtIndex:index] addValue:1];
        }
        if (incompleteCode == -1 && eotCode != kEOTIgnored && eotCode != kEOTQuit) {
            [[hits[correctLoc][validIndex][kPDMisdirected] objectAtIndex:index] addValue:0];
        }
    }
    
    // Update the brokes and ignores. They are always assigned to the valid side
    brokeValue = (eotCode == kEOTBroke);
    ignoredValue = (eotCode == kEOTIgnored);
    for (index = 0; index < kMaxPlotPoints; index++) {
        [[hits[correctLoc][0][kPDBroke] objectAtIndex:index] addValue:brokeValue];
        [[hits[correctLoc][0][kPDIgnored] objectAtIndex:index] addValue:ignoredValue];
    }
    if (eotCode == kEOTBroke || eotCode == kEOTIgnored) {
        [hitPlot[correctLoc] setNeedsDisplay:YES];
        return;
    }
    
    // No update of H, FA, c, d' if redoing error
    if (trial.redoingError) {
        for (index = 0; index < kLocations; index++) {            // redisplay all in case scale has changed
            [hitPlot[index] setNeedsDisplay:YES];
        }
        return;
    }
    
    // For behavior as a function of orientation change, we need to convert the EOT code into an outcome

    changeIndex = [self plotPointForChangeDeg];
    switch (SDResult) {
        case kHit:
            [[hits[correctLoc][validIndex][kHit] objectAtIndex:changeIndex]
                                                             addValue:(eotCode == kEOTCorrect) ? 1 : 0];
            [[hits[correctLoc][validIndex][kMiss] objectAtIndex:changeIndex]
             addValue:(eotCode == kEOTCorrect) ? 0 : 1];
            break;
        case kMiss:
            [[hits[correctLoc][validIndex][kHit] objectAtIndex:changeIndex]
                                addValue:(eotCode == kEOTCorrect) ? 1 : 0];
            [[hits[correctLoc][validIndex][kMiss] objectAtIndex:changeIndex]
                                addValue:(eotCode == kEOTCorrect) ? 0 : 1];
            break;
        case kCR:
            [[hits[correctLoc][validIndex][kCR] objectAtIndex:0] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
            [[hits[correctLoc][validIndex][kFA] objectAtIndex:0] addValue:(eotCode == kEOTCorrect) ? 0 : 1];
            break;
        case kFA:
            [[hits[correctLoc][validIndex][kFA] objectAtIndex:0] addValue:1];
            [[hits[correctLoc][validIndex][kCR] objectAtIndex:0] addValue:0];
            break;
        default:                                                // do nothing for breaks and ignores
            break;
    }
    
    // Count missed test2 as CR trial
    if (trial.countMissedTest2 && incompleteCode == kMissedCR) {
        [[hits[correctLoc][validIndex][kCR] objectAtIndex:0] addValue:1];
        [[hits[correctLoc][validIndex][kFA] objectAtIndex:0] addValue:0];
    }
    
    for (index = 0; index < kLocations; index++) {
        [hitPlot[index] setTitle:[self titleForPlot:index]];
        [hitPlot[index] setNeedsDisplay:YES];
    }

	// Update the signal detection plot
    
    
    //  Nov 12, 2013 - Thomas was attempting to calculate criterion: c = -0.5(zH + zFA). The commented chunk of code was what was present before. Criterion is meaningful for the valid condition only if (1) Count FA is turned on (2) there is only one orientation change in play. Criterion is always meaningful for the invalid condition. However, because criterion assumes that target:nontarget probability is 0.5:0.5, if there are few trials, or if the monkey is purposely not completing either target or nontarget trials, criterion becomes unmeaningful.
    
//    pFADist = [hits[correctLoc][validIndex][kFA] objectAtIndex:0];
//    invalidOffset = (trial.validTrial) ? 0 : 2;                 // used to addressed appropriate data for valid state
//    falseAlarmRate = 0;
//    if ([pFADist n] > 5) {
//        falseAlarmRate = [pFADist mean];
//        if (falseAlarmRate < 0.01 || falseAlarmRate > 0.99) {
//            [signals[correctLoc][kPrefrontalDetection + invalidOffset] makeObjectsPerformSelector:@selector(clear)];
//        }
//        else {
//            falseAlarmZ = [self normsinv:(1.0 - falseAlarmRate)];
//            [[signals[correctLoc][kPrefrontalDetection + invalidOffset] objectAtIndex:0]
//                        addValue:[self normsinv:(1.0 - falseAlarmRate)]];
//        }
//    }
//    pHitDist = [hits[correctLoc][validIndex][kHit] objectAtIndex:changeIndex];
//    if ([pHitDist n] > 5) {
//        hitRate = [pHitDist mean];
//        if ((hitRate < 0.01 || hitRate > 0.99) || (falseAlarmRate < 0.01 || falseAlarmRate > 0.99)) {
//            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:changeIndex] clear];
//        }
//        else {
//            hitZ = -[self normsinv:(1.0 - hitRate)];
//            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:changeIndex] addValue:hitZ + falseAlarmZ];
//        }
//    }
//    [PDPlot[correctLoc] setTitle:[self titleForPlot:correctLoc]];
//    for (index = 0; index < kLocations; index++) {            // redisplay all in case scale has changed
//        [PDPlot[index] setNeedsDisplay:YES];
//    }
    
    pFADist = [hits[correctLoc][validIndex][kFA] objectAtIndex:0];
    pHitDist = [hits[correctLoc][validIndex][kHit] objectAtIndex:changeIndex];
    
    invalidOffset = (trial.validTrial) ? 0 : 2;                 // used to addressed appropriate data for valid state
    falseAlarmRate = 0;
    
    if ([pHitDist n] > 5 && [pFADist n] > 5) {
        
        hitRate = [pHitDist mean];
        falseAlarmRate = [pFADist mean];
        
        if ((hitRate < 0.01 || hitRate > 0.99) || (falseAlarmRate < 0.01 || falseAlarmRate > 0.99)) {
            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:changeIndex] clear];
            [[signals[correctLoc][kPrefrontalDetection + invalidOffset] objectAtIndex:changeIndex] clear];
        }
        else {
            hitZ = -[self normsinv:(1.0 - hitRate)];
            falseAlarmZ = [self normsinv:(1.0 - falseAlarmRate)];
            [[signals[correctLoc][kDPrime + invalidOffset] objectAtIndex:changeIndex] addValue:hitZ + falseAlarmZ];
            [[signals[correctLoc][kPrefrontalDetection + invalidOffset] objectAtIndex:changeIndex]
             addValue:0.5*(-hitZ + falseAlarmZ)];
        }
    }
    [PDPlot[correctLoc] setTitle:[self titleForPlot:correctLoc]];
    for (index = 0; index < kLocations; index++) {            // redisplay all in case scale has changed
        [PDPlot[index] setNeedsDisplay:YES];
    }
    
//    [self reportPerformance];
}

@end
