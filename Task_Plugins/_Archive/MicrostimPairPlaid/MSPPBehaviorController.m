//
//  MSPPBehaviorController.m
//  MicrostimPair
//
//  Window with summary information about behavioral performance.
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2005. All rights reserved.
//

#define NoGlobals

#import "MSPP.h"
#import "UtilityFunctions.h"
#import "MSPPBehaviorController.h"

enum {kPoint0ValueIndex = 0, kPointPairValueIndex, kPoint1ValueIndex};
#define pointPlotCols			(stimParams[stimType][0].levels)
#define pointPlotRows			(stimParams[stimType][1].levels)
#define kPointPlotHeightPix		150
#define kPointPlotWidthPix		150
#define kPointPlotMarginPix		-12
#define totalPointPlotHeightPix	(kPlotMarginPix * 2 + pointPlotRows  * (kPointPlotWidthPix + kPointPlotMarginPix))
#define totalPointPlotWidthPix	(kPlotMarginPix * 2 + pointPlotCols  * (kPointPlotWidthPix + kPointPlotMarginPix))

#define kPlotsPerRow			4
#define kPlotBinsDefault		10
#define kPlotHeightPix			250
#define kPlotMarginPix			50
#define kPlotWidthPix			250
#define kTotalPlotWidthPix		(kPlotsPerRow  * (kPlotWidthPix +  kPlotMarginPix) + kPlotMarginPix)
#define	kXTickSpacing			100

#define contentWidthPix		MAX(kTotalPlotWidthPix, totalPointPlotWidthPix)
#define contentHeightPix	(kPlotHeightPix + kPlotMarginPix + totalPointPlotHeightPix)

NSString *typeStrings[kStimTypes] = {@"Contrast", @"Current"};

@implementation MSPPBehaviorController

- (void)checkParams;
{
	StimParams *pCurrent, *pLast;
	
	pCurrent = &stimParams[stimType][0];
	pLast = &lastStimParams[stimType][0];
	
	if (pCurrent[0].levels == 0) {					// not initialized yet
		return;
	}
	if (stimType != lastStimType ||
			pCurrent[0].levels != pLast[0].levels ||
			pCurrent[0].maxValue != pLast[0].maxValue ||
			pCurrent[0].factor != pLast[0].factor ||
			pCurrent[1].levels != pLast[1].levels ||
			pCurrent[1].maxValue != pLast[1].maxValue ||
			pCurrent[1].factor != pLast[1].factor) {
			[self makeLabels];
		[stim0Plot setPoints:pCurrent[0].levels];
		[stim0Plot setXAxisLabel:[NSString stringWithString:typeStrings[stimType]]];
		[stim1Plot setPoints:pCurrent[1].levels];
		[stim1Plot setXAxisLabel:[NSString stringWithString:typeStrings[stimType]]];
		[stimPairedPlot setPoints:MIN(pCurrent[0].levels, pCurrent[1].levels)];
		[stimPairedPlot setXAxisLabel:[NSString stringWithString:typeStrings[stimType]]];
		[intervalCorrectPlot setPoints:MIN(pCurrent[0].levels, pCurrent[1].levels)];
		[intervalCorrectPlot setXAxisLabel:[NSString stringWithString:typeStrings[stimType]]];
		[self positionPlots];
		pLast->levels = pCurrent->levels;
		pLast->maxValue = pCurrent->maxValue;
		pLast->factor = pCurrent->factor;

// If settings have changed (number of stimulus levels, type of stim, etc.  we reset and redraw

		[self reset:[NSData data] eventTime:[NSNumber numberWithLong:0L]]; 
	}
}

- (void)dealloc;
{
//    [stim0LabelArray release];
	[stim0XAxisArray release];
	[stim0Label release];
//    [stim1LabelArray release];
    [stim1XAxisArray release];
	[stim1Label release];
    [stimPairedLabelArray release];
    [stimPairedXAxisArray release];
	[super dealloc];
}

- (id) init {

    if ((self = [super initWithWindowNibName:@"MSPPBehaviorController" defaults:[task defaults]]) != nil) {
    }
    return self;
}

- (LLPlotView *)initPlotInPosition:(long)position dataArray:(NSMutableArray **)dataArray forAllEOTs:(BOOL)allEOTs;
{
	long index, p;
	NSString *titles[] = {@"Stimulus 0", @"Stimulus 1", @"Paired Stimuli"};
	NSMutableArray *axisLabels[] = {stim0XAxisArray, stim1XAxisArray, stimPairedXAxisArray};
	NSColor *colors[] = {stim0Color, stim1Color, stimPairedColor};
	
	LLPlotView *plot = [[[LLPlotView alloc] initWithFrame:
				 NSMakeRect(kPlotMarginPix + position * kPlotWidthPix, 0, kPlotWidthPix, kPlotHeightPix)] autorelease];
	for (p = 0; p < ((allEOTs) ? kEOTs : 1); p++) {
		dataArray[p] = [[[NSMutableArray alloc] init] autorelease];
		for (index = 0; index < kMaxLevels; index++) {
			[dataArray[p] addObject:[[[LLBinomDist alloc] init] autorelease]];
		}		
		if (p != kEOTWrong) {
			if (allEOTs) {
				[plot addPlot:dataArray[p] plotColor:[LLStandardDataEvents eotColor:p]];
			}
			else {
				[plot addPlot:dataArray[p] plotColor:colors[position]];
			}
		}
		else {
			[plot addPlot:performance[p] plotColor:[NSColor clearColor]];
		}
	}
	[plot setTitle:titles[position]];
	[plot setXAxisTickLabels:axisLabels[position]];
	[[plot scale] setAutoAdjustYMax:NO];
	[[plot scale] setHeight:1];
	[plot setHighlightXRangeColor:highlightColor];
	[plot setHighlightYRangeFrom:0.49 to:0.51];
	[plot setHighlightYRangeColor:highlightColor];
	[documentView addSubview:plot];
	return plot;
}

- (LLPlotView *)initPointPlot:(long)index;
{
	NSArray *blankAxisTickLabels = [NSArray arrayWithObjects:@"", nil];
	LLPlotView *plot = [[[LLPlotView alloc] initWithFrame:
						NSMakeRect(kPointPlotMarginPix + index * kPointPlotWidthPix, 0, 
						kPointPlotWidthPix, kPointPlotHeightPix)] autorelease];
	
	point0Performance[index] = [NSMutableArray arrayWithObjects:
								   [[[LLBinomDist alloc] init] autorelease], [[[LLBinomDist alloc] init] autorelease],
								   [[[LLBinomDist alloc] init] autorelease], nil];
	point1Performance[index] = [NSMutableArray arrayWithObjects:
								   [[[LLBinomDist alloc] init] autorelease], [[[LLBinomDist alloc] init] autorelease],
								   [[[LLBinomDist alloc] init] autorelease], nil];
	pointPairPerformance[index] = [NSMutableArray arrayWithObjects:
								   [[[LLBinomDist alloc] init] autorelease], [[[LLBinomDist alloc] init] autorelease],
								   [[[LLBinomDist alloc] init] autorelease], nil];
	pointProbPredict[index] = [NSMutableArray arrayWithObjects:
								   [[[LLPointDist alloc] init] autorelease], [[[LLPointDist alloc] init] autorelease],
								   [[[LLPointDist alloc] init] autorelease], nil];
	[plot addPlot:point0Performance[index] plotColor:stim0Color];
	[plot addPlot:point1Performance[index] plotColor:stim1Color];
	[plot addPlot:pointProbPredict[index] plotColor:[NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.0 alpha:1.0]];
	[plot addPlot:pointPairPerformance[index] plotColor:stimPairedColor];
	[plot setXAxisTickLabels:blankAxisTickLabels];
	[plot setYAxisTickLabels:blankAxisTickLabels];
	[[plot scale] setAutoAdjustYMax:NO];
	[[plot scale] setHeight:1];
	[plot setPoints:3];
	[plot setHighlightXRangeColor:highlightColor];
	[plot setHighlightYRangeFrom:0.48 to:0.52];
	[plot setHighlightYRangeColor:highlightColor];
	[documentView addSubview:plot];
	return plot;
}

- (void) makeLabels;
{
    long index, levels;
	double stimValue0, stimValue1;
	NSString *string;
    
	if ((levels = stimParams[stimType][0].levels) == 0) {
		return;
	}
//	[self makeLabels:stimParams[stimType][0] array:stim0LabelArray axisArray:stim0XAxisArray];
//	[self makeLabels:stimParams[stimType][1] array:stim1LabelArray axisArray:stim1XAxisArray];
	[self makeLabels:stimParams[stimType][0] axisArray:stim0XAxisArray];
	[self makeLabels:stimParams[stimType][1] axisArray:stim1XAxisArray];
	levels = MIN(stimParams[stimType][0].levels, stimParams[stimType][1].levels);
    [stimPairedLabelArray removeAllObjects];
    [stimPairedXAxisArray removeAllObjects];
    for (index = 0; index < levels; index++) {
		stimValue0 = valueFromIndex(index, &stimParams[stimType][0]);
		stimValue1 = valueFromIndex(index, &stimParams[stimType][1]);
		if (fabs(stimValue0 - stimValue1) < fabs(0.1 * stimValue0)) {
			string = [NSString stringWithFormat:@"%.*f",  
					  [LLTextUtil precisionForValue:stimValue0 significantDigits:2], stimValue0];
		}
		else {
			string = [NSString stringWithFormat:@"%.*f/%.*f",  
					[LLTextUtil precisionForValue:stimValue0 significantDigits:2], stimValue0,
					[LLTextUtil precisionForValue:stimValue1 significantDigits:2], stimValue1];
		}
		[stimPairedLabelArray addObject:string];
		if ((levels >= 6) && ((index % 2) == (levels % 2))) {
			[stimPairedXAxisArray addObject:@""];
		}
		else {
			[stimPairedXAxisArray addObject:string];
		}
    }
}

- (void)makeLabels:(StimParams)params axisArray:(NSMutableArray *)axisLabels;
{
	long index, levels;
	double stimValue;
	NSString *string;
	
	levels = params.levels;
 //   [array removeAllObjects];
    [axisLabels removeAllObjects];
    for (index = 0; index < levels; index++) {
		stimValue = valueFromIndex(index, &params);
		string = [NSString stringWithFormat:@"%.*f",  
				  [LLTextUtil precisionForValue:stimValue significantDigits:2], stimValue];
	//	[array addObject:string];
		if ((levels >= 6) && ((index % 2) == (levels % 2))) {
			[axisLabels addObject:@""];
		}
		else {
			[axisLabels addObject:string];
		}
    }
}

- (NSTextField *)makeTextLabel:(NSString *)contents;
{
	NSTextField *textField = [[NSTextField alloc] init];
	
	[textField setStringValue:contents];
	[textField setEditable:NO];
	[textField setDrawsBackground:NO];
	[textField setBordered:NO];
	[textField setAlignment:NSCenterTextAlignment];
	[textField sizeToFit];
	return textField;
}

// Position the plots

- (void)positionPlots;
{
	long x, y, index;
	NSRect frameRect;
	
	[stim0Plot setFrameOrigin:
				NSMakePoint(kPlotMarginPix + 0 *(kPlotWidthPix + kPlotMarginPix), totalPointPlotHeightPix)];
	[stim1Plot setFrameOrigin:
				NSMakePoint(kPlotMarginPix + 1 * (kPlotWidthPix + kPlotMarginPix), totalPointPlotHeightPix)];
	[stimPairedPlot setFrameOrigin:
				NSMakePoint(kPlotMarginPix + 2 * (kPlotWidthPix + kPlotMarginPix), totalPointPlotHeightPix)];
	[intervalCorrectPlot setFrameOrigin:
				NSMakePoint(kPlotMarginPix + 3 * (kPlotWidthPix + kPlotMarginPix), totalPointPlotHeightPix)];

	for (x = index = 0; x < stimParams[stimType][0].levels; x++) {
		for (y = 0; y < stimParams[stimType][1].levels; y++) {
			[pointPlots[index] setFrameOrigin:
					NSMakePoint(kPlotMarginPix + x * (kPointPlotWidthPix + kPointPlotMarginPix), 
					kPlotMarginPix + y * (kPointPlotHeightPix + kPointPlotMarginPix))];
			[pointPlots[index] setHidden:NO];
			[pointPlots[index] setXAxisLabel:((y == 0) ? [self stringForStim:0 level:x] : @"")];
			[pointPlots[index] setYAxisLabel:((x == 0) ? [self stringForStim:1 level:y] : @"")];
			index++;
		}
	}
	for ( ; index < kMaxLevels * kMaxLevels; index++) {
		[pointPlots[index] setHidden:YES];
	}
	frameRect = [stim0Label frame];
	[stim0Label setFrameOrigin:NSMakePoint(kPlotMarginPix + stimParams[stimType][0].levels / 2.0 * 
						(kPointPlotWidthPix + kPointPlotMarginPix) - frameRect.size.width / 2.0, kPlotMarginPix * 0.5)];
	frameRect = [stim1Label frame];
	[stim1Label setFrameOrigin:NSMakePoint(kPlotMarginPix * 0.75,
				kPlotMarginPix + stimParams[stimType][1].levels / 2.0 * (kPointPlotWidthPix + kPointPlotMarginPix) -
				frameRect.size.width / 2.0)];
	
	
// Set the window to the correct size for the new number of rows and columns, forcing a 
// re-draw of all the exposed histograms.

	[documentView setFrame:NSMakeRect(0, 0, contentWidthPix, contentHeightPix)];
	[super setBaseMaxContentSize:NSMakeSize(contentWidthPix, contentHeightPix)];
}

- (void)probabilityPredictionForIndex:(long)index;
{
	LLBinomDist *dist0, *dist1;
	float prob0, prob1, probPred;

	dist0 = [point0Performance[index] objectAtIndex:kPoint0ValueIndex];
	dist1 = [point1Performance[index] objectAtIndex:kPoint1ValueIndex];
	if ([dist0 n] == 0 || [dist1 n] == 0) {
		return;
	}
	prob0 = MAX(0.5, [dist0 mean]);						// Always predict at least chance performance
	prob1 = MAX(0.5, [dist1 mean]);
	probPred = 1.0 - ((1.0 - (2 * prob0 - 1.0)) * (1.0 - (2.0 * prob1 - 1.0))) / 2.0;
	[[pointProbPredict[index] objectAtIndex:kPointPairValueIndex] addValue:probPred];
//	NSLog(@"Prob0 %.2f  Prob1  %.2f  ProbPred %.2f", prob0, prob1, probPred);
}

- (NSString *)stringForStim:(long)stimIndex level:(long)levelIndex;
{
	NSString *microAmpString = [NSString stringWithUTF8String:"\x20\xce\xbc\x41"];			// " µA"
	double stimValue = valueFromIndex(levelIndex, &stimParams[stimType][stimIndex]);
		
	NSString *s = [NSString stringWithFormat:@"%.*f%@",  
			[LLTextUtil precisionForValue:stimValue significantDigits:2], 
			stimValue, ((stimType == kVisualStimulus) ? @"%" : microAmpString)];
	return s;
}

- (void)windowDidLoad;
{
	long index;
    
    [super windowDidLoad];
	documentView = [scrollView documentView];
	lastStimType = -1;
    stim0XAxisArray = [[NSMutableArray alloc] init];
    stim1XAxisArray = [[NSMutableArray alloc] init];
    stimPairedLabelArray = [[NSMutableArray alloc] init];
    stimPairedXAxisArray = [[NSMutableArray alloc] init];
    [self makeLabels];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
	stim0Color = [NSColor colorWithCalibratedRed:0.0 green:0.7 blue:0.2 alpha:1.0];
	stim1Color = [NSColor colorWithCalibratedRed:0.2 green:0.0 blue:0.7 alpha:1.0];
	stimPairedColor = [NSColor colorWithCalibratedRed:0.7 green:0.0 blue:0.2 alpha:1.0];

	// Initialize the one/two choice plot

    intervalOneCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalTwoCorrect = [[[NSMutableArray alloc] init] autorelease];
    intervalOnePC = [[[NSMutableArray alloc] init] autorelease];
	for (index = 0; index < kMaxLevels; index++) {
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
    [intervalCorrectPlot setXAxisLabel:[NSString stringWithString:typeStrings[stimType]]];
	[intervalCorrectPlot setTitle:@"Correct by Interval"];
    [intervalCorrectPlot setXAxisTickLabels:stimPairedXAxisArray];
 	[intervalCorrectPlot setHighlightYRangeFrom:0.49 to:0.51];
    [intervalCorrectPlot setHighlightYRangeColor:highlightColor];
	[intervalCorrectPlot setHighlightXRangeColor:highlightColor];
    [[intervalCorrectPlot scale] setAutoAdjustYMax:NO];
    [[intervalCorrectPlot scale] setHeight:1];
	[documentView addSubview:intervalCorrectPlot];

// Initialize the performance plot.  We set the color for kEOTWrong to clear, because we don't 
// want to see those values.  They are mirror image to the correct data
 
	stim0Plot = [self initPlotInPosition:0 dataArray:&stim0Performance forAllEOTs:NO];
	stim1Plot = [self initPlotInPosition:1 dataArray:&stim1Performance forAllEOTs:NO];
	stimPairedPlot = [self initPlotInPosition:2 dataArray:&stimPairedPerformance forAllEOTs:NO];

// Initialize the point plots, which will be used to display performance on individual stimulus pairings
	
	for (index = 0; index < kMaxLevels * kMaxLevels; index++) {
		pointPlots[index] = [self initPointPlot:index];
	}
	stim0Label = [self makeTextLabel:@"Stimulus 0"];
	[stim0Label setTextColor:stim0Color];
	[documentView addSubview:stim0Label];
	stim1Label = [self makeTextLabel:@"Stimulus 1"];
	[stim1Label setFrameRotation:90.0];
	[stim1Label setTextColor:stim1Color];
	[documentView addSubview:stim1Label];

    [self checkParams];
}

// Methods related to data events follow:


- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[eventData getBytes:&stimParams[kVisualStimulus]];
	[self checkParams];
}

- (void)currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[eventData getBytes:&stimParams[kElectricalStimulus]];
	[self checkParams];
}


- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long index;
	
	[intervalOneCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalTwoCorrect makeObjectsPerformSelector:@selector(clear)];
	[intervalOnePC makeObjectsPerformSelector:@selector(clear)];
	[stim0Performance makeObjectsPerformSelector:@selector(clear)];
	[stim1Performance makeObjectsPerformSelector:@selector(clear)];
	[stimPairedPerformance makeObjectsPerformSelector:@selector(clear)];
	for (index = 0; index < kMaxLevels * kMaxLevels; index++) {
		[point0Performance[index] makeObjectsPerformSelector:@selector(clear)];
		[point1Performance[index] makeObjectsPerformSelector:@selector(clear)];
		[pointPairPerformance[index] makeObjectsPerformSelector:@selector(clear)];
		[pointProbPredict[index] makeObjectsPerformSelector:@selector(clear)];
	}
    [[[self window] contentView] setNeedsDisplay:YES];
}

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime {
    
	[eventData getBytes:&stimType];
	[self checkParams];
}

- (void) targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	targetsOnTimeMS = [eventTime unsignedLongValue];
}


// Save the trial specs and highlight the appropriate histograms and plots

- (void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	[eventData getBytes:&trial];

	[intervalCorrectPlot setHighlightXRangeFrom:trial.dominantIndex - 0.25 to:trial.dominantIndex + 0.25];
	if (trial.stimulusIndex1 == 0) {
		[stim0Plot setHighlightXRangeFrom:trial.stimulusIndex0 - 0.25 to:trial.stimulusIndex0 + 0.25];
	}
	if (trial.stimulusIndex0 == 0) {
		[stim1Plot setHighlightXRangeFrom:trial.stimulusIndex1 - 0.25 to:trial.stimulusIndex1 + 0.25];
	}
	if (trial.stimulusIndex0 == trial.stimulusIndex1) {
		[stimPairedPlot setHighlightXRangeFrom:trial.stimulusIndex0 - 0.25 to:trial.stimulusIndex0 + 0.25];
	}
	[pointPlots[trial.stimulusIndex] 
				setHighlightXRangeFrom:kPointPairValueIndex - 0.25 to:kPointPairValueIndex + 0.25];
}

- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index, plotIndex, level, eot, minN, min0N, min1N, minPairedN, eotCode, ignoredValue;
    long levels = stimParams[stimType][0].levels;
	NSString *GTE = [NSString stringWithUTF8String:"\xe2\x89\xa5"];
	
	[eventData getBytes:&eotCode];
	
// We increment the counts of different eots in a customized way.  We want corrects, wrongs and
// fails to add to 100%, because these are outcomes of completed trials.  Ignores are
// computed to be percentages of all trials, and are set to be averaged across all contrast values,
// because they occur before a contrast value is defined.  We leave breaks as computed on the
// contrast of the trial, but computed as a percentage of all trials.  

	ignoredValue = 0;
	switch (eotCode) {
		case kEOTCorrect:
		case kEOTWrong:
			[[pointPairPerformance[trial.stimulusIndex] objectAtIndex:kPointPairValueIndex] 
						addValue:(eotCode == kEOTCorrect) ? 1 : 0];
			if (trial.stimulusIndex1 == 0) {
				[[stim0Performance objectAtIndex:trial.stimulusIndex0] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
				for (index = 0; index < stimParams[stimType][1].levels; index++) {
					plotIndex = trial.stimulusIndex + index;
					[[point0Performance[plotIndex] objectAtIndex:kPoint0ValueIndex] 
								addValue:(eotCode == kEOTCorrect) ? 1 : 0];
					[self probabilityPredictionForIndex:plotIndex];
					[pointPlots[plotIndex] setNeedsDisplay:YES];
				}
			}
			if (trial.stimulusIndex0 == 0) {
				[[stim1Performance objectAtIndex:trial.stimulusIndex1] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
				for (index = 0; index < stimParams[stimType][0].levels; index++) {
					plotIndex = trial.stimulusIndex + stimParams[stimType][1].levels * index;
					[[point1Performance[plotIndex] objectAtIndex:kPoint1ValueIndex] 
								addValue:(eotCode == kEOTCorrect) ? 1 : 0];
					[self probabilityPredictionForIndex:plotIndex];
					[pointPlots[plotIndex] setNeedsDisplay:YES];
				}
			}
			if (trial.stimulusIndex0 == trial.stimulusIndex1) {
				[[stimPairedPerformance objectAtIndex:trial.stimulusIndex0] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
			}
			if (trial.stimulusInterval == 0) {
				[[intervalOneCorrect objectAtIndex:trial.dominantIndex] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
				[[intervalOnePC objectAtIndex:trial.dominantIndex] addValue:1];
			}
			else {
				[[intervalTwoCorrect objectAtIndex:trial.dominantIndex] addValue:(eotCode == kEOTCorrect) ? 1 : 0];
				[[intervalOnePC objectAtIndex:trial.dominantIndex] addValue:0];
			}
			// FALL THROUGH
		case kEOTFailed:
			for (eot = 0; eot < kEOTs; eot++) {
				if (eot != kEOTIgnored) {
					[[performance[eot] objectAtIndex:trial.dominantIndex] addValue:((eot == eotCode) ? 1 : 0)];
				}
			}
			break;
		case kEOTBroke:
			[[performance[kEOTBroke] objectAtIndex:trial.dominantIndex] addValue:1];
			break;
		case kEOTIgnored:
			[[performance[kEOTBroke] objectAtIndex:trial.dominantIndex] addValue:0];
			ignoredValue = 1;
			break;
		default:
			break;
	}
	if (eotCode < kEOTs) {
		for (level = 0; level < levels; level++) {
			[[performance[kEOTIgnored] objectAtIndex:level] addValue:ignoredValue];
		}
	}
	for (level = 0, min0N = LONG_MAX; level < stimParams[stimType][0].levels; level++) {
		min0N = MIN(min0N, [[stim0Performance objectAtIndex:level] n]);
	}
	for (level = 0, min1N = LONG_MAX; level < stimParams[stimType][1].levels; level++) {
		min1N = MIN(min1N, [[stim1Performance objectAtIndex:level] n]);
	}
	for (level = 0, minPairedN = minN = LONG_MAX; level < MIN(stimParams[stimType][0].levels, stimParams[stimType][1].levels);
						level++) {
		minPairedN = MIN(minPairedN, [[stimPairedPerformance objectAtIndex:level] n]);
		minN = MIN(minN, [[intervalOneCorrect objectAtIndex:level] n]);
	}       
	
	[pointPlots[trial.stimulusIndex] setHighlightXRangeFrom:0 to:0];
	[pointPlots[trial.stimulusIndex] setNeedsDisplay:YES];
	[stim0Plot setHighlightXRangeFrom:0 to:0];
	[stim0Plot setTitle:[NSString stringWithFormat:@"Stimulus 0 (n %@ %d)", GTE, min0N]];
	[stim0Plot setNeedsDisplay:YES];
	[stim1Plot setHighlightXRangeFrom:0 to:0];
	[stim1Plot setTitle:[NSString stringWithFormat:@"Stimulus 1 (n %@ %d)", GTE, min1N]];
	[stim1Plot setNeedsDisplay:YES];
	[stimPairedPlot setHighlightXRangeFrom:0 to:0];
	[stimPairedPlot setTitle:[NSString stringWithFormat:@"Paired 0 & 1 (n %@ %d)", GTE, minPairedN]];
	[stimPairedPlot setNeedsDisplay:YES];

	[intervalCorrectPlot setHighlightXRangeFrom:0 to:0];
	[intervalCorrectPlot setTitle:[NSString stringWithFormat:@"Correct by Interval (n %@ %d)", GTE, minN]];
	[intervalCorrectPlot setNeedsDisplay:YES];
}

@end
