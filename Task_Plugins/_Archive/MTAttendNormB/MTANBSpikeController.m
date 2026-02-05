//
//  MTANBSpikeController.m
//  MTAttendNormB
//
//  Window with summary information about behavioral performance.
//
//  Copyright (c) 2009 All rights reserved.
//

#define NoGlobals

enum {kSpontCondition = 0, kNullCondition, kPreferredAndNullCondition, kPreferredCondition, kConditions};

#import "MTANB.h"
#import "UtilityFunctions.h"
#import "MTANBSpikeController.h"

#define	kColors				3
#define kHistHeightPix		200
#define kHistWidthPix		200
#define kMarginPix			4
#define kMaxTicks			6
#define kPlotBinsDefault	10
#define kPlotHeightPix		250
#define kPlotRows			1
#define kPlotWidthPix		(2 * kHistWidthPix)
#define kSpikeCountPeriodMS	200
#define kSpikeCountDelayMS	50
#define	kXTickSpacing		100

#define contentWidthPix		(histsPerRow * (kHistWidthPix + kMarginPix) + kMarginPix)
#define contentHeightPix	(kPlotHeightPix + histRows * (kHistHeightPix + kMarginPix) + kMarginPix)
#define histRows			stimParams.levels
#define histsPerSet			stimParams.levels
#define histsPerRow			(stimParams.levels * kHistSets)
#define setOffsetPix		(stimParams.levels * (kMarginPix + kHistWidthPix))

@implementation MTANBSpikeController


- (void)changeHistTimeMS;
{
    long set, c0, c1, index, base, labelSpacing, histDurMS;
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
	
	for (set = 0; set < kHistSets; set++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				hist = histViews[set][c0][c1];
				[hist setDataLength:histDurMS];
				[hist setDisplayXMin:0 xMax:histDurMS];
				[hist setXAxisTickSpacing:kXTickSpacing];
				[hist setXAxisTickLabelSpacing:labelSpacing];
				[hist clearAllFills]; 
				[hist fillXFrom:interstimDurMS to:(interstimDurMS + stimDurMS) 
						  color:[NSColor colorWithCalibratedRed:0.75 green:0.75 blue:0.75 alpha:1.0]];
				[hist setNeedsDisplay:YES];
			}
		}
	}
}

- (void)checkParams;
{
	long c;
	float plotLevel;
	NSColor *color;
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
		[ratePlotNorm setPoints:pCurrent->levels];
		if (pCurrent->levels != pLast->levels) {
			for (c = 0; c < pCurrent->levels; c++) {
				plotLevel = valueFromIndex(c, pCurrent, kAttOutPreferred) / 100.0;
				color = [NSColor colorWithCalibratedRed:plotLevel green:0 blue:1.0 - plotLevel alpha:1.0];
				[ratePlotNorm setColor:color forPlot:c];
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
    long index, c0;
	
	for (c0 = 0; c0 < kMaxContrasts; c0++) {
		[ratesNorm[c0] release];
		[labelArray[c0] release];
	}
	for (index = 0; index < kPlotStates; index++) {
		[ratesFeature[index] release];
		[ratesSpatial[index] release];
	}
	[xAxisLabelArray release];
	[stimList release];
	[stimTimes release];
	[trialSpikes release];
	[super dealloc];
}

- (id) init;
{
    if ((self = [super initWithWindowNibName:@"MTANBSpikeController" defaults:[task defaults]]) != nil) {
		experimentType = -1;
    }
    return self;
}

- (LLHistView *)myInitHistWithScaling:(LLViewScale *)scaling doXAxisLabel:(BOOL)doLabel; 
{
	LLHistView *h;
	h = [[[LLHistView alloc] initWithFrame:NSMakeRect(0, 0, kHistWidthPix, kHistHeightPix)
								   scaling:scaling] autorelease];
	[h setScale:scaling];
	[h setPlotBins:kPlotBinsDefault];
	[h setAutoBinWidth:NO];
	[h setSumWhenBinning:NO];
	[h setHidden:YES];
	[h setXAxisLabel:(doLabel ? @"time (ms)" : @"")];
	[documentView addSubview:h];
	return h;
}

- (void)makeLabels;
{
    long c0, c1;
	float stimValue0, stimValue1;
	NSString *string;
	
	for (c0 = 0; c0 < stimParams.levels; c0++) {
		[labelArray[c0] removeAllObjects];
		for (c1 = 0; c1 < stimParams.levels; c1++) {
			stimValue0 = valueFromIndex(c0, &stimParams, kAttOutPreferred);
			stimValue1 = valueFromIndex(c1, &stimParams, kAttOutPreferred);
			string = [NSString stringWithFormat:@"Pref %.*f, Null %.*f",  
					  (int)[LLTextUtil precisionForValue:stimValue0 significantDigits:2], stimValue0,
					  (int)[LLTextUtil precisionForValue:stimValue1 significantDigits:2], stimValue1];
			[labelArray[c0] addObject:string];
		}
	}
}

- (void)mouseDown:(NSEvent *)theEvent;
{
    long set, c0, c1;
	
	for (set = 0; set < kHistSets; set++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				[histViews[set][c0][c1] mouseDown:theEvent];
			}
		}
	}
	[ratePlotFeature mouseDown:theEvent];
	[ratePlotNorm mouseDown:theEvent];
	[ratePlotSpatial mouseDown:theEvent];
}

- (void)positionPlots;
{
	long set, c0, c1, contrasts;
	
	float stimValue;
	BOOL hidden;
	NSString *string;
	NSMutableArray *xAxisArray;

// Make new contrast labels for the x axis of the normalization plot
	
	contrasts = stimParams.levels;
	xAxisArray = [[[NSMutableArray alloc] init] autorelease];
	for (c0 = 0; c0 < contrasts; c0++) {
		stimValue = valueFromIndex(c0, &stimParams, kAttOutInter);
		string = [NSString stringWithFormat:@"%.*f", (int)[LLTextUtil precisionForValue:stimValue significantDigits:2],
				  stimValue];
		[xAxisArray addObject:string];
	}
    [ratePlotNorm setXAxisTickLabels:xAxisArray];

// Reposition the plots
	
	[ratePlotNorm setFrameOrigin:NSMakePoint(kMarginPix, kMarginPix + histRows * (kHistHeightPix + kMarginPix))];
	[ratePlotFeature setFrameOrigin:NSMakePoint(kMarginPix + setOffsetPix, 
												kMarginPix + histRows * (kHistHeightPix + kMarginPix))];
	[ratePlotSpatial setFrameOrigin:NSMakePoint(kMarginPix + setOffsetPix * 2, 
												kMarginPix + histRows * (kHistHeightPix + kMarginPix))];
// Reposition the histograms
	
	for (set = 0; set < kHistSets; set++) {
		for (c0 = 0; c0 < contrasts; c0++) {
			for (c1 = 0; c1 < contrasts; c1++) {
				hidden = YES;
				[histViews[set][c0][c1] setTitle:[labelArray[c0] objectAtIndex:c1]];
				[histViews[set][c0][c1] setFrameOrigin:NSMakePoint(
							kMarginPix + set * setOffsetPix + c0 * (kMarginPix + kHistWidthPix),
							kMarginPix + c1 * (kMarginPix + kHistWidthPix))];
				if (set != kSpatialHists || ((c0 == 0 || c0 == contrasts -1) && (c1 == 0 || c1 == contrasts - 1))) {
					hidden = NO;
				}
				[histViews[set][c0][c1] setHidden:hidden];
			}
		}
	}

// Resize the window

	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

- (void)windowDidLoad;
{
    long index, condition, set, c0, c1;
	NSColor *redColor = [NSColor colorWithDeviceRed:0.6 green:0.0 blue:0.0 alpha:0.7];		// Attend Out Preferred
	NSColor *greenColor = [NSColor colorWithDeviceRed:0.0 green:0.4 blue:0.0 alpha:0.7];		// Attend Out Null
	NSColor *blueColor = [NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.8 alpha:0.7];		// Attend Out Intermediate}
	NSColor *colors[kColors] = {redColor, greenColor, blueColor};
	
	[super windowDidLoad];
	for (c0 = 0; c0 < kMaxContrasts; c0++) {
		labelArray[c0] = [[NSMutableArray alloc] init];
	}
	xAxisLabelArray = [[NSMutableArray alloc] init];
	stimList = [[NSMutableArray alloc] init];
	stimTimes = [[NSMutableArray alloc] init];
	trialSpikes = [[NSMutableData alloc] init];
	documentView = [scrollView documentView];
	
	// Initialize the rate plots for the normalization task
	
	ratePlotFeature = [[[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] 
					   autorelease];
	ratePlotSpatial = [[[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] 
					   autorelease];
	ratePlotNorm = [[[LLPlotView alloc] initWithFrame:NSMakeRect(0, 0, kPlotWidthPix, kPlotHeightPix)] 
					   autorelease];
    [ratePlotFeature setXAxisTickLabels:[NSArray arrayWithObjects:@"Spont", @"Null", @"Pref+Null", @"Pref", nil]];
    [ratePlotSpatial setXAxisTickLabels:[NSArray arrayWithObjects:@"Spont", @"Null", @"Pref+Null", @"Pref", nil]];
	for (index = 0; index < kPlotStates; index++) {
		ratesFeature[index] = [[NSMutableArray alloc] init];
		ratesSpatial[index] = [[NSMutableArray alloc] init];
		for (condition = 0; condition < kConditions; condition++) {
			[ratesFeature[index] addObject:[[[LLNormDist alloc] init] autorelease]];
			[ratesSpatial[index] addObject:[[[LLNormDist alloc] init] autorelease]];
		}
		[ratePlotFeature addPlot:ratesFeature[index] plotColor:colors[index]];
		[ratePlotSpatial addPlot:ratesSpatial[index] plotColor:colors[index]];
	}
	for (c0 = 0; c0 < kMaxContrasts; c0++) {
		ratesNorm[c0] = [[NSMutableArray alloc] init];
		for (c1 = 0; c1 < kMaxContrasts; c1++) {
			[ratesNorm[c0] addObject:[[[LLNormDist alloc] init] autorelease]];
		}
		[ratePlotNorm addPlot:ratesNorm[c0]  plotColor:(c0 < kColors ? colors[kColors - 1 - c0] : nil)];
	}
	[ratePlotFeature setPoints:kConditions];
	[ratePlotSpatial setPoints:kConditions];
	[ratePlotNorm setPoints:3];
	[ratePlotNorm setXAxisLabel:@"Null Contrast"];
	[documentView addSubview:ratePlotFeature];
	[documentView addSubview:ratePlotSpatial];
	[documentView addSubview:ratePlotNorm];
	
    histScaling = [[[LLViewScale alloc] init] autorelease];
	for (set = 0; set < kHistSets; set++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				histViews[set][c0][c1] = [self myInitHistWithScaling:histScaling doXAxisLabel:(c1 == 0)];
				switch (set) {
					case kNormHists:
						[histViews[set][c0][c1] setData:spikeHists[kAttOutInter][c0][c1] length:kMaxSpikeMS 
										color:blueColor];
						break;
					case kFeatureHists:
						[histViews[set][c0][c1] setData:spikeHists[kAttOutPreferred][c0][c1] length:kMaxSpikeMS 
										color:redColor];
						[histViews[set][c0][c1] setData:spikeHists[kAttOutNull][c0][c1] length:kMaxSpikeMS 
										color:greenColor];
						break;
					case kSpatialHists:
						[histViews[set][c0][c1] setData:spikeHists[kAttInLoc0][c0][c1] length:kMaxSpikeMS 
										color:redColor];
						[histViews[set][c0][c1] setData:spikeHists[kAttInLoc1][c0][c1] length:kMaxSpikeMS 
										color:greenColor];
						break;
				}
			}
		}
	}
	[self checkParams];
	[self changeHistTimeMS];
}

- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimParams];
	[self checkParams];
}

- (void)interstimMS:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&interstimDurMS];
	[self changeHistTimeMS];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, contrast, state, c0, c1, bin;
	
	for (index = 0; index < 2; index++) {
		[ratesFeature[index] makeObjectsPerformSelector:@selector(clear)];
		[ratesSpatial[index] makeObjectsPerformSelector:@selector(clear)];
	}
	for (contrast = 0; contrast < kMaxContrasts; contrast++) {
		[ratesNorm[contrast] makeObjectsPerformSelector:@selector(clear)];
	}
	for (state = 0; state < kNumStates; state++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				spikeHistsN[state][c0][c1] = 0;
				for (bin = 0; bin < kMaxSpikeMS; bin++) {
					spikeHists[state][c0][c1][bin] = 0;
				}
			}
		}
	}
	[[ratePlotSpatial scale] setHeight:10];						// Reset scaling as well
	[[ratePlotFeature scale] setHeight:10];
	[[ratePlotNorm scale] setHeight:10];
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
	long t;
	BOOL valid;
	StimDesc *pSD;
	
	pSD = (StimDesc *)[eventData bytes];
	for (t = 0, valid = YES; t < kNumStim; t++) {
		valid = (pSD->types[t] == kValidStim) ? valid : NO;
	}
	if (valid) {
		[stimList addObject:[NSValue valueWithBytes:pSD objCType:@encode(StimDesc)]];
		[stimTimes addObject:eventTime];
	}
}

- (void)tallyResponses;
{
	long index, pIndex, nIndex, state, prefIndex, nullIndex, c100Index, conditionIndex, stimTime, startTime;
	long attendIndex, spike, numSpikes, spikeCount, bin, histDurMS, minNFeature, minNSpatial, minNNorm;
	short *pSpike;
	StimDesc stimDesc;
	LLHistView *hist;
	NSValue *value;
	NSNumber *number;
	NSEnumerator *stimEnumerator, *timeEnumerator;
	
	stimEnumerator = [stimList objectEnumerator];
	timeEnumerator = [stimTimes objectEnumerator];
	state = trial.attendState;
	c100Index = stimParams.levels - 1;
	histDurMS = MIN(interstimDurMS + stimDurMS + interstimDurMS, kMaxSpikeMS);
	numSpikes = [trialSpikes length] / sizeof(short);
	while (value = [stimEnumerator nextObject]) {					// For each stimulus
		[value getValue:&stimDesc];
		if (stimDesc.dirTypes[kInGabor0] == kPreferredDirection) {	// Find which RF locations had preferred & null
			prefIndex = stimDesc.contrastIndices[kInGabor0];
			nullIndex = stimDesc.contrastIndices[kInGabor1];
		}
		else {
			prefIndex = stimDesc.contrastIndices[kInGabor1];
			nullIndex = stimDesc.contrastIndices[kInGabor0];
		}
		if (state <= kAttInLoc1) {									// Redirect attend in, which has only two contrasts
			prefIndex = (prefIndex == 0) ? 0 : c100Index;
			nullIndex = (nullIndex == 0) ? 0 : c100Index;
			attendIndex = (stimDesc.dirTypes[state] == kNullDirection); // 0 attend Pref, 1 attend Null
		}
		else {
			attendIndex = state;
		}
		if (prefIndex == 0 && nullIndex == 0) {
			conditionIndex = kSpontCondition;
		}
		else if (prefIndex == 0 && nullIndex == c100Index) {
			conditionIndex = kNullCondition;
		}
		else if (prefIndex == c100Index && nullIndex == c100Index) {
			conditionIndex = kPreferredAndNullCondition;
		}
		else if (prefIndex == c100Index && nullIndex == 0) {
			conditionIndex = kPreferredCondition;
		}
		else {
			conditionIndex = -1;
		}
		number = [timeEnumerator nextObject];
		stimTime = [number longValue] - trialStartTime;
		startTime = stimTime - interstimDurMS;
		for (spike = spikeCount = 0, pSpike = (short *)[trialSpikes bytes]; spike < numSpikes; spike++, pSpike++) {
			bin = *pSpike - startTime;
			if (bin >= 0 && bin < histDurMS) {
				spikeHists[attendIndex][prefIndex][nullIndex][bin]++;
			}
			bin -= interstimDurMS;					// get rid of preresponse offset
			if (bin >= kSpikeCountDelayMS && bin < kSpikeCountDelayMS + kSpikeCountPeriodMS) {
				spikeCount++;
			}
		}
		
		// Update the histograms and the plots
		
		switch (attendIndex) {
			case kAttInLoc0:
			case kAttInLoc1:
				hist = histViews[kSpatialHists][prefIndex][nullIndex];
				if (conditionIndex >= 0) {
					[[ratesSpatial[attendIndex] objectAtIndex:conditionIndex]	
					 addValue:(spikeCount * 1000.0 / kSpikeCountPeriodMS)];
				}
				break;
			case kAttOutPreferred:
			case kAttOutNull:
				hist = histViews[kFeatureHists][prefIndex][nullIndex];
				if (conditionIndex >= 0) {
					[[ratesFeature[attendIndex - kAttOutPreferred] objectAtIndex:conditionIndex]	
					 addValue:(spikeCount * 1000.0 / kSpikeCountPeriodMS)];
				}
				break;
			case kAttOutInter:
            default:
				hist = histViews[kNormHists][prefIndex][nullIndex];
				[[ratesNorm[prefIndex] objectAtIndex:nullIndex]
				 addValue:(spikeCount * 1000.0 / kSpikeCountPeriodMS)];
				break;
		}
		[hist setYUnit:(1000.0 / ++spikeHistsN[attendIndex][prefIndex][nullIndex])]; 
		[hist setNeedsDisplay:YES];
	}
	minNFeature = minNSpatial = LONG_MAX;
	for (index = 0; index < 2; index++) {
		for (conditionIndex = 0; conditionIndex < kConditions; conditionIndex++) {
			minNFeature = MIN(minNFeature, [[ratesFeature[index] objectAtIndex:conditionIndex] n]);
			minNSpatial = MIN(minNSpatial, [[ratesSpatial[index] objectAtIndex:conditionIndex] n]);
		}
	}
	[ratePlotFeature setTitle:[NSString stringWithFormat:@"Feature Attention (n >= %ld)", minNFeature]];
	[ratePlotFeature setNeedsDisplay:YES];
	[ratePlotSpatial setTitle:[NSString stringWithFormat:@"Spatial Attention (n >= %ld)", minNSpatial]];
	[ratePlotSpatial setNeedsDisplay:YES];
	minNNorm = LONG_MAX;
	for (pIndex = 0; pIndex < stimParams.levels; pIndex++) {
		for (nIndex = 0; nIndex < stimParams.levels; nIndex++) {
			minNNorm = MIN(minNNorm, [[ratesNorm[pIndex] objectAtIndex:nIndex] n]);
		}
	}
	[ratePlotNorm setTitle:[NSString stringWithFormat:@"Normalization (n >= %ld)", minNNorm]];
	[ratePlotNorm setNeedsDisplay:YES];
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
	
	[self tallyResponses];
}

@end
