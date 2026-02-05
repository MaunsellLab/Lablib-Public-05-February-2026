//
//  MTFSpikeController.m
//  MTFeature
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2006. All rights reserved.
//

#define NoGlobals

enum {kSpontCondition = 0, kNullCondition, kPreferredAndNullCondition, kPreferredCondition, kConditions};

#import "MTF.h"
#import "UtilityFunctions.h"
#import "MTFSpikeController.h"

#define contentHeightPix	((kPlotHeightPix + kHistHeightPix * kHistRows) + (kHistRows + 2) * kMarginPix)
#define kContentWidthPix	((kHistWidthPix + kMarginPix) * kHistsPerRow + kMarginPix)
#define kHistRows			((experimentType == kExpAttend) ? kDirections : stimParams.levels)
#define kHistsPerRow		((experimentType == kExpAttend) ? kConditions : MAX(kConditions, stimParams.levels)) 
#define kHistHeightPix		200
#define kHistWidthPix		200
#define kMarginPix			10
#define kMaxTicks			6
#define kPlotBinsDefault	10
#define kPlotHeightPix		250
#define kPlotRows			1
#define kPlotWidthPix		250
#define kSpikeCountPeriodMS	200
#define kSpikeCountDelayMS	50
#define	kXTickSpacing		100

#define contentWidthPix		(kHistsPerRow  * kHistWidthPix + (kHistsPerRow + 1) * kMarginPix)
#define histRows			kDirections

@implementation MTFSpikeController


- (void)changeHistTimeMS;
{
    long h, c, cP, cN, index, base, labelSpacing, histDurMS;
	LLHistView *hist;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels

	histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
	index = 0;
	base = 1;
    while ((histDurMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

// Change the ticks and tick label spacing for each histogram

	for (h = 0; h < kDirections; h++) {
		for (c = 0; c < kConditions; c++) {
			hist = [histViews[h] objectAtIndex:c];
			[hist setDataLength:MIN(histDurMS, kMaxSpikeMS)];
			[hist setDisplayXMin:0 xMax:MIN(histDurMS, kMaxSpikeMS)];
			[hist setXAxisTickSpacing:kXTickSpacing];
			[hist setXAxisTickLabelSpacing:labelSpacing];
			[hist clearAllFills]; 
			[hist fillXFrom:interstimDurMS to:(interstimDurMS + stimDurMS) 
					color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
			[hist setNeedsDisplay:YES];
		}
	}
	
	for (cP = 0; cP < kMaxContrasts; cP++) {
		for (cN = 0; cN < kMaxContrasts; cN++) {
			hist = histNormViews[cP][cN];
			[hist setDataLength:MIN(histDurMS, kMaxSpikeMS)];
			[hist setDisplayXMin:0 xMax:MIN(histDurMS, kMaxSpikeMS)];
			[hist setXAxisTickSpacing:kXTickSpacing];
			[hist setXAxisTickLabelSpacing:labelSpacing];
			[hist clearAllFills]; 
			[hist fillXFrom:interstimDurMS to:(interstimDurMS + stimDurMS) 
					  color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
			[hist setNeedsDisplay:YES];
		}
	}
	
}

- (void)checkParams;
{
	long c, cP, cN;
	float plotLevel, contrastPreferred, contrastNull;
	NSColor *color;
	NSString *title;
	StimParams *pCurrent, *pLast;
	
	pCurrent = &stimParams;
	pLast = &lastStimParams;
	
	if (pCurrent->levels == 0) {								// not initialized yet
		return;
	}
	if (pCurrent->levels != pLast->levels || pCurrent->maxValue != pLast->maxValue ||
				pCurrent->factor != pLast->factor) {
		xAxisTickSpacing = 1;
		while (pCurrent->levels / xAxisTickSpacing > kMaxTicks) {
			xAxisTickSpacing++;
		}
		[self makeLabels];
		[ratePlotPreferred setPoints:pCurrent->levels];
		[ratePlotNull setPoints:pCurrent->levels];
		if (pCurrent->levels != pLast->levels) {
			for (c = 0; c < pCurrent->levels; c++) {
				plotLevel = valueFromIndex(c, pCurrent) / 100.0;
				color = [NSColor colorWithCalibratedRed:plotLevel green:0 blue:1.0 - plotLevel alpha:1.0];
				[ratePlotPreferred setColor:color forPlot:c];
				[ratePlotNull setColor:color forPlot:c];
			}
			for (cP = 0; cP < kMaxContrasts; cP++) {
				for (cN = 0; cN < kMaxContrasts; cN++) {
					if (cP >= pCurrent->levels || cN >= pCurrent->levels) {
						[histNormViews[cP][cN] setHidden:YES];
					}
					else {
						[histNormViews[cP][cN] setHidden:(experimentType != kExpNormalize)];
						[histNormViews[cP][cN] setXAxisLabel:(cN == 0) ? @"time (ms)" : @""];
						contrastPreferred = valueFromIndex(cP, &stimParams);
						contrastNull = valueFromIndex(cN, &stimParams);
						title = [NSString stringWithFormat:@"Pref %.*f, Null %.*f",  
								 [LLTextUtil precisionForValue:contrastPreferred significantDigits:2], 
								 contrastPreferred,
								[LLTextUtil precisionForValue:contrastNull significantDigits:2], contrastNull];
						[histNormViews[cP][cN] setTitle:title];
					}
				}
			}

// Set the window to the correct size for the new number of rows and columns, forcing a 
// re-draw of all the exposed histograms.

			[self positionPlots];
		}
		pLast->levels = pCurrent->levels;
		pLast->maxValue = pCurrent->maxValue;
		pLast->factor = pCurrent->factor;
		
// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]]; 
	}
}

- (void)dealloc;
{
	long cP, cN;
	
	for (cP = 0; cP < kMaxContrasts; cP++) {
		for (cN = 0; cN < kMaxContrasts; cN++) {
			[histNormViews[cP][cN] release];
		}
	}
    [histViews[0] release];
    [histViews[1] release];
    [labelArray release];
	[xAxisLabelArray release];
	[stimList release];
	[stimTimes release];
	[trialSpikes release];
	[super dealloc];
}

- (id) init;
{
    if ((self = [super initWithWindowNibName:@"MTFSpikeController" defaults:[task defaults]]) != nil) {
		experimentType = -1;
    }
    return self;
}

- (void)initHist:(LLHistView *)h xAxisLabel:(BOOL)xLabel;
{
	[h setPlotBins:kPlotBinsDefault];
	[h setAutoBinWidth:NO];
	[h setSumWhenBinning:NO];
	[h hide:NO];
	[h setXAxisLabel:((xLabel) ? @"time (ms)" : @"")];
	[documentView addSubview:h];
	[h setNeedsDisplay:YES];
}

- (LLHistView *)initHistWithIndex:(long)index direction:(long)dir scaling:(LLViewScale *)scaling;
{
	NSPoint origin;
	LLHistView *h;
	NSString *titles[] = {@"Spont", @"Null", @"Pref+Null", @"Pref"};

	origin = NSMakePoint(kMarginPix + index * (kHistWidthPix + kMarginPix),
						kMarginPix + (kDirections - dir - 1) * (kMarginPix + kHistHeightPix));
	h = [[[LLHistView alloc] initWithFrame:NSMakeRect(origin.x, origin.y, kHistWidthPix, kHistHeightPix)
								   scaling:scaling] autorelease];
	[h setScale:scaling];
	if (dir == kPreferredDir) {
		[h setData:spikeHists[dir][index] length:kMaxSpikeMS 
								color:[NSColor colorWithDeviceRed:1.0 green:0.0 blue:0.0 alpha:0.6]];
	}
	else {
		[h setData:spikeHists[dir][index] length:kMaxSpikeMS 
								color:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.4]];
	}
	[h setTitle:titles[index]];
	[self initHist:h xAxisLabel:(dir == kNullDir)];
	return h;
}

// Histograms for the normalization task.  Because these are going into an array rather than an NSArray,
// we don't autorelease them.

- (LLHistView *)initHistNormWithPIndex:(long)cP nIndex:(long)cN scaling:(LLViewScale *)scaling;
{
	NSPoint origin;
	LLHistView *h;
	
	origin = NSMakePoint(kMarginPix + cP * (kHistWidthPix + kMarginPix),
						 kMarginPix +  cN * (kMarginPix + kHistHeightPix));
	h = [[LLHistView alloc] initWithFrame:NSMakeRect(origin.x, origin.y, kHistWidthPix, kHistHeightPix)
								   scaling:scaling];
	[h setScale:scaling];
	[h setData:spikeNormHists[cP][cN] length:kMaxSpikeMS 
						color:[NSColor colorWithDeviceRed:1.0 green:0.0 blue:0.0 alpha:0.6]];
	[self initHist:h xAxisLabel:NO];
	return h;
}

- (LLPlotView *)initRatePlot:(NSMutableArray **)plots label:(NSString *)label offset:(long)offset;
{
	long index, c;
	LLPlotView *plot;

	plot = [[[LLPlotView alloc] initWithFrame:
			 NSMakeRect(offset * (kPlotWidthPix + kMarginPix) + kMarginPix, 
						kDirections * (kHistHeightPix + kMarginPix) + kMarginPix, 
						kPlotWidthPix, kPlotHeightPix)] autorelease];
	[plot setXAxisLabel:[NSString stringWithFormat:@"%@ Contrast",label]];
	[documentView addSubview:plot];
	for (c = 0; c < kMaxContrasts; c++) {
		plots[c] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kMaxContrasts; index++) {
			[plots[c] addObject:[[[LLNormDist alloc] init] autorelease]];
		}
		[plot addPlot:plots[c] plotColor:[NSColor blackColor]];
	}
    [plot setXAxisTickLabels:labelArray];
	[plot setPoints:stimParams.levels];
	return plot;
}

- (void)makeLabels;
{
    long c;
	float stimValue;
	NSString *string;
	
    [labelArray removeAllObjects];
    [xAxisLabelArray removeAllObjects];
    for (c = 0; c < stimParams.levels; c += xAxisTickSpacing) {
		stimValue = valueFromIndex(c, &stimParams);
		string = [NSString stringWithFormat:@"%.*f",  
				  [LLTextUtil precisionForValue:stimValue significantDigits:2], 
				  stimValue];
		[labelArray addObject:string];
//		[xAxisLabelArray addObject:string];
    }
}

- (void)mouseDown:(NSEvent *)theEvent;
{
	long d, cP, cN;
	
	if (experimentType == kExpAttend) {
		for (d = 0; d < kDirections; d++) {
			[histViews[d] makeObjectsPerformSelector:@selector(mouseDown:) withObject:theEvent];
		}
	}
	else if (experimentType == kExpNormalize) {
		for (cP = 0; cP < kMaxContrasts; cP++) {
			for (cN = 0; cN < kMaxContrasts; cN++) {
				[histNormViews[cP][cN] mouseDown:theEvent];
			}
		}
	}
	[ratePlot mouseDown:theEvent];
	[ratePlotPreferred mouseDown:theEvent];
	[ratePlotNull mouseDown:theEvent];
}

- (void)positionPlots;
{
//	NSWindow *window = [self window];
//	NSRect frame, windowRect;
	
	[ratePlot setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix + kHistRows * (kHistHeightPix + kMarginPix))];
	[ratePlotPreferred setFrameOrigin:NSMakePoint(kMarginPix, 
												  kMarginPix + kHistRows * (kHistHeightPix + kMarginPix))];
	[ratePlotNull setFrameOrigin:NSMakePoint(kMarginPix + kPlotWidthPix + kMarginPix, 
											 kMarginPix + kHistRows * (kHistHeightPix + kMarginPix))];
	
	[documentView setFrame:NSMakeRect(0, 0, kContentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(kContentWidthPix, contentHeightPix)];
}

- (void)tallyAttendResponses;
{
	long pIndex, nIndex, dirIndex, c100Index, conditionIndex, stimTime, startTime;
	long spike, spikes, spikeCount, bin, histDurMS, minN;
	short *pSpike;
	StimDesc stimDesc;
	LLHistView *hist;
	NSValue *value;
	NSNumber *number;
	NSEnumerator *stimEnumerator, *timeEnumerator;
	
	stimEnumerator = [stimList objectEnumerator];
	timeEnumerator = [stimTimes objectEnumerator];
	c100Index = stimParams.levels - 1;
	dirIndex = trial.directionIndex;
	histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
	spikes = [trialSpikes length] / sizeof(short);
	while (value = [stimEnumerator nextObject]) {					// For each stimulus
		[value getValue:&stimDesc];
		pIndex = stimDesc.contrastPreferredIndex;
		nIndex = stimDesc.contrastNullIndex;
		if ((pIndex > 0 && pIndex != c100Index) || (nIndex > 0 && nIndex != c100Index)) {					
			continue;
		}
		if (c100Index == 0) {										// only 100% contrast stimuli in use
			conditionIndex = kPreferredAndNullCondition;
		}
		else if (pIndex == c100Index) {
			conditionIndex = (nIndex == c100Index) ? kPreferredAndNullCondition : kPreferredCondition;
		}
		else {
			conditionIndex = (nIndex == c100Index) ? kNullCondition : kSpontCondition;
		}
		number = [timeEnumerator nextObject];
		stimTime = [number longValue] - trialStartTime;
		startTime = stimTime - interstimDurMS;
		for (spike = spikeCount = 0, pSpike = (short *)[trialSpikes bytes]; spike < spikes; spike++, pSpike++) {
			bin = *pSpike - startTime;
			if (bin >= 0 && bin < histDurMS) {
				spikeHists[dirIndex][conditionIndex][bin]++;
			}
			bin -= interstimDurMS;					// get rid of preresponse offset
			if (bin >= kSpikeCountDelayMS && bin < kSpikeCountDelayMS + kSpikeCountPeriodMS) {
				spikeCount++;
			}
		}
		hist = [histViews[dirIndex] objectAtIndex:conditionIndex];
		[hist setYUnit:(1000.0 / ++spikeHistsN[dirIndex][conditionIndex])]; 
		[hist setNeedsDisplay:YES];
		[[rates[dirIndex] objectAtIndex:conditionIndex]	addValue:(spikeCount * 1000.0 / kSpikeCountPeriodMS)];
	}
	for (dirIndex = 0, minN = LONG_MAX; dirIndex < kDirections; dirIndex++) {
		for (conditionIndex = 0; conditionIndex < kConditions; conditionIndex++) {
			minN = MIN(minN, [[rates[dirIndex] objectAtIndex:conditionIndex] n]);
		}
	}
	[ratePlot setTitle:[NSString stringWithFormat:@"Average Firing Rate (n >= %d)", minN]];
	[ratePlot setNeedsDisplay:YES];
}

- (void)tallyNormalizeResponses;
{
	long pIndex, nIndex, stimTime, startTime;
	long spike, spikes, spikeCount, bin, histDurMS, minN;
	short *pSpike;
	float rate;
	StimDesc stimDesc;
	LLHistView *hist;
	NSValue *value;
	NSNumber *number;
	NSEnumerator *stimEnumerator, *timeEnumerator;
	
	stimEnumerator = [stimList objectEnumerator];
	timeEnumerator = [stimTimes objectEnumerator];
	histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
	spikes = [trialSpikes length] / sizeof(short);
	while (value = [stimEnumerator nextObject]) {					// For each stimulus
		[value getValue:&stimDesc];
		pIndex = stimDesc.contrastPreferredIndex;
		nIndex = stimDesc.contrastNullIndex;
		number = [timeEnumerator nextObject];
		stimTime = [number longValue] - trialStartTime;
		startTime = stimTime - interstimDurMS;
		for (spike = spikeCount = 0, pSpike = (short *)[trialSpikes bytes]; spike < spikes; spike++, pSpike++) {
			bin = *pSpike - startTime;
			if (bin >= 0 && bin < histDurMS) {
				spikeNormHists[pIndex][nIndex][bin]++;
			}
			bin -= interstimDurMS;					// get rid of preresponse offset
			if (bin >= kSpikeCountDelayMS && bin < kSpikeCountDelayMS + kSpikeCountPeriodMS) {
				spikeCount++;
			}
		}
		hist = histNormViews[pIndex][nIndex];
		[hist setYUnit:(1000.0 / ++spikeNormHistsN[pIndex][nIndex])]; 
		[hist setNeedsDisplay:YES];
		rate = spikeCount * 1000.0 / kSpikeCountPeriodMS;
		[[ratesPreferred[nIndex] objectAtIndex:pIndex] addValue:rate];
		[[ratesNull[pIndex] objectAtIndex:nIndex] addValue:rate];
	}
	for (pIndex = 0, minN = LONG_MAX; pIndex < stimParams.levels; pIndex++) {
		for (nIndex = 0; nIndex < stimParams.levels; nIndex++) {
			minN = MIN(minN, [[ratesPreferred[nIndex] objectAtIndex:pIndex] n]);
		}
	}
	[ratePlotPreferred setTitle:[NSString stringWithFormat:@"Average Firing Rate (n >= %d)", minN]];
	[ratePlotPreferred setNeedsDisplay:YES];
	[ratePlotNull setTitle:[NSString stringWithFormat:@"Average Firing Rate (n >= %d)", minN]];
	[ratePlotNull setNeedsDisplay:YES];
}

// Switch the display between the attention and normalization experiments

- (void)updateExperiment;
{
	long dir, condition, cP, cN;
	
	[ratePlot setHidden:(experimentType != kExpAttend)];
	[ratePlotPreferred setHidden:(experimentType != kExpNormalize)];
	[ratePlotNull setHidden:(experimentType != kExpNormalize)];
	for (dir = 0; dir < kDirections; dir++) {
		for (condition = 0; condition < kConditions; condition++) {
			[[histViews[dir] objectAtIndex:condition] setHidden:(experimentType != kExpAttend)];
		}
	}
	for (cP = 0; cP < kMaxContrasts; cP++) {
		for (cN = 0; cN < kMaxContrasts; cN++) {
			[histNormViews[cP][cN] setHidden:((experimentType != kExpNormalize) || cP >= stimParams.levels ||
											  cN >= stimParams.levels)];
		}
	}
	if (stimParams.levels > 0) {
		[self positionPlots];
	}
}

- (void)windowDidLoad;
{
    long index, dir, h, cP, cN;
	NSPoint origin;
	NSColor *plotColors[] = {[NSColor redColor], [NSColor blueColor]};
	
	[super windowDidLoad];
	histViews[0] = [[NSMutableArray alloc] init];
	histViews[1] = [[NSMutableArray alloc] init];
	labelArray = [[NSMutableArray alloc] init];
	xAxisLabelArray = [[NSMutableArray alloc] init];
	stimList = [[NSMutableArray alloc] init];
	stimTimes = [[NSMutableArray alloc] init];
	trialSpikes = [[NSMutableData alloc] init];
	documentView = [scrollView documentView];
	
// Initialize the rate plot for the attention task

	origin = NSMakePoint(kMarginPix, kDirections * (kHistHeightPix + kMarginPix) + kMarginPix);
	ratePlot = [[[LLPlotView alloc] initWithFrame:
			NSMakeRect(origin.x, origin.y, kPlotWidthPix, kPlotHeightPix)] autorelease];
    [ratePlot setXAxisTickLabels:[NSArray arrayWithObjects:@"Spont", @"Null", @"Pref+Null", @"Pref", nil]];
	[documentView addSubview:ratePlot];
	for (dir = 0; dir < kDirections; dir++) {
		rates[dir] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kConditions; index++) {
			[rates[dir] addObject:[[[LLNormDist alloc] init] autorelease]];
		}
		[ratePlot addPlot:rates[dir] plotColor:plotColors[dir]];
	}
	[ratePlot setPoints:kConditions];

// Initialize the rate plots for the normalization task
	
	origin = NSMakePoint(kMarginPix, kDirections * (kHistHeightPix + kMarginPix) + kMarginPix);
	ratePlotPreferred = [self initRatePlot:ratesPreferred label:@"Preferred" offset:0];
	ratePlotNull = [self initRatePlot:ratesNull label:@"Null" offset:1];
	
// Initialize the histogram views
    
    histScaling = [[[LLViewScale alloc] init] autorelease];
	for (dir = 0; dir < kDirections; dir++) {
		for (h = 0; h < kConditions; h++) {
			[histViews[dir] addObject:[self initHistWithIndex:h direction:dir scaling:histScaling]];
		}
	}
	for (cP = 0; cP < kMaxContrasts; cP++) {
		for (cN = 0; cN < kMaxContrasts; cN++) {
			histNormViews[cP][cN] = [self initHistNormWithPIndex:cP nIndex:cN scaling:histScaling];
		}
	}
	[self updateExperiment];
    [self checkParams];
	[self changeHistTimeMS];
}

- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimParams];
	[self checkParams];
}

- (void)expType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long newExpType;
	
    [eventData getBytes:&newExpType];
	if (newExpType != experimentType) {
		experimentType = newExpType;
		[self updateExperiment];
	}
}

- (void)interstimMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&interstimDurMS];
	[self changeHistTimeMS];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, loc, c0, c1, bin;
        
	for (c0 = 0; c0 < kMaxContrasts; c0++) {
		[ratesPreferred[c0] makeObjectsPerformSelector:@selector(clear)];
		[ratesNull[c0] makeObjectsPerformSelector:@selector(clear)];
		for (c1 = 0; c1 < kMaxContrasts; c1++) {
			spikeNormHistsN[c0][c1] = 0;
			for (bin = 0; bin < kMaxSpikeMS; bin++) {
				spikeNormHists[c0][c1][bin] = 0;
			}
		}
	}
	for (loc = 0; loc < kDirections; loc++) {
		[rates[loc] makeObjectsPerformSelector:@selector(clear)];
		for (index = 0; index < kConditions; index++) {
			spikeHistsN[loc][index] = 0;
			for (bin = 0; bin < kMaxSpikeMS; bin++) {
				spikeHists[loc][index][bin] = 0;
			}
		}
	}
	[[ratePlot scale] setHeight:10];						// Reset scaling as well
	[[ratePlotPreferred scale] setHeight:10];
	[[ratePlotNull scale] setHeight:10];
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void)spikeData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[trialSpikes appendData:eventData];
}

- (void)stimDurationMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimDurMS];
	[self changeHistTimeMS];
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc *pSD;
	
	pSD = (StimDesc *)[eventData bytes];
	if (pSD->typePreferred == kValidStim && pSD->typeNull == kValidStim && pSD->typeAttended == kValidStim) {
		[stimList addObject:[NSValue valueWithBytes:pSD objCType:@encode(StimDesc)]];
		[stimTimes addObject:eventTime];
	}
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&trial];
	trialStartTime = [eventTime longValue];

// Highlight the appropriate histogram

	[trialSpikes setLength:0];
	[stimList removeAllObjects];
	[stimTimes removeAllObjects];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long eotCode;
	
// Don't update on incorrectly completed trials
	
	[eventData getBytes:&eotCode];
	if (eotCode != kEOTCorrect) {
		return;
	}
	
// Only add spikes when both the preferred and null stimuli are both either 100% or 0% contrast.  The stimulus list
// has already been screened to contain only valid stimuli.
	
	if (experimentType == kExpAttend) {
		[self tallyAttendResponses];
	}
	if (experimentType == kExpNormalize) {
		[self tallyNormalizeResponses];
	}
}

@end
