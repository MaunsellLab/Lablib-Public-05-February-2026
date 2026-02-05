//
//  SRFMSpikeController.m
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 9/28/05.
//  Copyright 2005 John Maunsell Lab. All rights reserved.
//

#define NoGlobals

#import "SRFM.h"
#import "SRFMSpikeController.h"
#import "JLNormDist.h"

NSString *SRFMSpikeWindowVisibleKey = @"SRFMSpikeWindowVisible";
NSString *SRFMSpikeWindowZoomKey = @"SRFMSpikeWindowZoom";
NSString *SRFMSpikeAutosaveKey = @"SRFMSpikeAutosave";

NSString *SRFMSpikeWindowHist0Key = @"SRFMSpikeWindowHist0";
NSString *SRFMSpikeWindowHist1Key = @"SRFMSpikeWindowHist1";
NSString *SRFMSpikeWindow0HistKey = @"SRFMSpikeWindow0Hist";
NSString *SRFMSpikeWindow1HistKey = @"SRFMSpikeWindow1Hist";
NSString *SRFMSpikeWindow2HistKey = @"SRFMSpikeWindow2Hist";
NSString *SRFMSpikeWindow3HistKey = @"SRFMSpikeWindow3Hist";
NSString *SRFMSpikeWindow4HistKey = @"SRFMSpikeWindow4Hist";
NSString *SRFMSpikeWindow5HistKey = @"SRFMSpikeWindow5Hist";
NSString *SRFMSpikeWindow6HistKey = @"SRFMSpikeWindow6Hist";

@implementation SRFMSpikeController

- (IBAction) changeZoom:(id)sender {

    long zoomValue;
    
    zoomValue = [[sender selectedCell] tag];
    [self setScaleFactor:zoomValue / 100.0];
    [[task defaults] setObject:[NSNumber numberWithInt:(int)zoomValue]
                forKey:SRFMSpikeWindowZoomKey];
}

- (IBAction) changeHist0:(id)sender{
	
	hist0Index = [sender indexOfSelectedItem];
	[[task defaults] setInteger:hist0Index forKey:SRFMSpikeWindowHist0Key];

}

- (IBAction) changeHist1:(id)sender{

	hist1Index = [sender indexOfSelectedItem];
	[[task defaults] setInteger:hist1Index forKey:SRFMSpikeWindowHist1Key];

}

- (void)dealloc;
{
    [labelArrayDir dealloc]; // Label for performance plot
    [labelArraySpeed dealloc]; // Label for performance plot
    [labelArrayTF dealloc]; // Label for performance plot
    [labelArraySF dealloc]; // Label for performance plot
    [labelArraySRF dealloc]; // Label for performance plot
	[super dealloc];
}

- (void)doStimulusOffWithTime:(long)stimOffTimeMS;
{
	long i, spikeNum, k;
	float spikeRate;
	float stimDurS = stimDurMS / 1000.0;

	stimOnTimeMS -= preStimTimeMS;
	stimOffTimeMS -= preStimTimeMS;
	for (i = stimOnTimeMS - kPadTimeMS, k = spikeNum = 0; i < stimOffTimeMS + kPadTimeMS; i++, k++) {
		if ((long)stimOnTimeMS - (long)kPadTimeMS >= 0) {
			switch (taskType) {
				case kDirectionTask:
					spikeHistDir[stimParams.stimStateEach][k] += trialHist[i];
					break;
				case kSpeedTask:
					spikeHistSpeed[stimParams.stimStateEach][k] += trialHist[i];
					break;
				case kSpatialFreqTask:
					spikeHistSF[stimParams.stimStateEach][k] += trialHist[i];
					break;
				case kTemporalFreqTask:
					spikeHistTF[stimParams.stimStateEach][k] += trialHist[i];
					break;
				case kSpatialRFTask:
					spikeHistSRF[stimParams.stimStateRows][stimParams.stimStateEach][k] += trialHist[i];
					break;
			}
			if (i >= stimOnTimeMS && i < stimOffTimeMS) {
				spikeNum += trialHist[i];
			}
		}
	}
	spikeRate = spikeNum / stimDurS;
	switch (taskType) {
		case kDirectionTask:
			firingRateDir[stimParams.stimStateEach] += spikeRate;
			firingRateDirSS[stimParams.stimStateEach] +=  spikeRate * spikeRate;
			countDir[stimParams.stimStateEach]++;
			countHistDir[stimParams.stimStateEach]++;
			break;
		case kSpeedTask:
			firingRateSpeed[stimParams.stimStateEach] += spikeRate;
			firingRateSpeedSS[stimParams.stimStateEach] +=  spikeRate * spikeRate;
			countSpeed[stimParams.stimStateEach]++;
			countHistSpeed[stimParams.stimStateEach]++;
			break;
		case kSpatialFreqTask:
			firingRateSF[stimParams.stimStateEach] += spikeRate;
			firingRateSFSS[stimParams.stimStateEach] += spikeRate * spikeRate;
			countSF[stimParams.stimStateEach]++;
			countHistSF[stimParams.stimStateEach]++;
			break;
		case kTemporalFreqTask:
			firingRateTF[stimParams.stimStateEach] += spikeRate;
			firingRateTFSS[stimParams.stimStateEach] +=  spikeRate * spikeRate;
			countTF[stimParams.stimStateEach]++;
			countHistTF[stimParams.stimStateEach]++;			
			break;
		case kSpatialRFTask:
			firingRateSRF[stimParams.stimStateRows][stimParams.stimStateEach] += spikeRate;
			firingRateSRFSS[stimParams.stimStateRows][stimParams.stimStateEach] +=  spikeRate * spikeRate;
			countSRF[stimParams.stimStateRows][stimParams.stimStateEach]++;
			countHistSRF[stimParams.stimStateRows][stimParams.stimStateEach]++;
			break;
	}
}

- (IBAction) selectHist0:(id)sender{

	histIndex0 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex0 forKey:SRFMSpikeWindow0HistKey];

}

- (IBAction) selectHist1:(id)sender{

	histIndex1 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex1 forKey:SRFMSpikeWindow1HistKey];

}

- (IBAction) selectHist2:(id)sender{

	histIndex2 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex2 forKey:SRFMSpikeWindow2HistKey];

}

- (IBAction) selectHist3:(id)sender{

	histIndex3 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex3 forKey:SRFMSpikeWindow3HistKey];

}

- (IBAction) selectHist4:(id)sender{

	histIndex4 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex4 forKey:SRFMSpikeWindow4HistKey];

}

- (IBAction) selectHist5:(id)sender{
	
	histIndex5 = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histIndex5 forKey:SRFMSpikeWindow5HistKey];
	
}

- (IBAction) selectHist6:(id)sender;
{	
	histSpeedIndex = [sender indexOfSelectedItem];
	[[task defaults] setInteger:histSpeedIndex forKey:SRFMSpikeWindow6HistKey];
	[histArray[6] setData:spikeHistSpeed[histSpeedIndex] length:MIN(stimDurMS+100, kMaxSpikeTime)
					color:histPlotColor];
	[histArray[6] setYUnit:1000.0 / countHistSpeed[histSpeedIndex]];				
	[histArray[6] setNeedsDisplay:YES];
}

- (id) init {

    if ((self = [super initWithWindowNibName:@"SRFMSpikeController"]) != nil) {
        [self setWindowFrameAutosaveName:SRFMSpikeAutosaveKey];
 		[self setShouldCascadeWindows:NO];
		[self window];										// Force window to load
    }
    return self;
}

// Initialization is handled through the following delegate method for our window 

- (void) windowDidLoad {

    long	numOfDir, numOfSpeeds, numOfTF, numOfSF, numOfPresent, numOfRows, index, h, i, j, k, defaultZoom;
	double	azi, ele, radius, betRows;
    NSRect maxScrollRect;
    NSScroller *hScroller, *vScroller;

	numOfDir = [[task defaults] integerForKey:SRFMNumOfDirKey];
	numOfSpeeds = [[task defaults] integerForKey:SRFMNumOfSpeedsKey];
	numOfTF = [[task defaults] integerForKey:SRFMNumOfTempFreqKey];
	numOfSF = [[task defaults] integerForKey:SRFMNumOfSpatialFreqKey];
	numOfPresent = [[task defaults] integerForKey:SRFMNumOfPresentPRowKey];
	azi = [[task defaults] floatForKey:SRFMAzimuthRFDegKey];
	ele = [[task defaults] floatForKey:SRFMElevationRFDegKey];
	radius = sqrt(azi*azi + ele*ele);
	betRows = [[task defaults] floatForKey:SRFMBetweenRowsKey];
	numOfRows = [[task defaults] integerForKey:SRFMNumOfRowsKey];

	stimDurMS = [[task defaults] integerForKey:SRFMStimDurMSKey];

	hist0Index = [[task defaults] integerForKey:SRFMSpikeWindowHist0Key];
	hist1Index = [[task defaults] integerForKey:SRFMSpikeWindowHist1Key];
	histIndex0 = [[task defaults] integerForKey:SRFMSpikeWindow0HistKey];
	histIndex1 = [[task defaults] integerForKey:SRFMSpikeWindow1HistKey];
	histIndex2 = [[task defaults] integerForKey:SRFMSpikeWindow2HistKey];
	histIndex3 = [[task defaults] integerForKey:SRFMSpikeWindow3HistKey];
	histIndex4 = [[task defaults] integerForKey:SRFMSpikeWindow4HistKey];
	histIndex5 = [[task defaults] integerForKey:SRFMSpikeWindow5HistKey];
	histSpeedIndex = [[task defaults] integerForKey:SRFMSpikeWindow6HistKey];

    labelArrayDir = [[NSMutableArray alloc] init];
    labelArraySpeed = [[NSMutableArray alloc] init];
	labelArrayTF = [[NSMutableArray alloc] init];
    labelArraySF = [[NSMutableArray alloc] init];
    labelArraySRF = [[NSMutableArray alloc] init];
	
    [self makeLabels];
    highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];

    plotScaling = [[[LLViewScale alloc] init] autorelease]; 

// Initialize the reaction time plot
	
	spikeArrayDir = [[[NSMutableArray alloc] init] autorelease];
	for (index = 0; index < kMaxPlots; index++){
		[spikeArrayDir addObject:[[[JLNormDist alloc] init] autorelease]];
//		[[spikeArrayDir objectAtIndex:index] release];
	}
	[dirPlot setXAxisTickLabels:labelArrayDir];
	[dirPlot addPlot:spikeArrayDir plotColor:[LLStandardDataEvents eotColor:0]];
	[dirPlot setTitle:[NSString stringWithFormat:@"Direction Tuning"]];
	[dirPlot setYAxisLabel:@"Firing Rate (Hz)"];
	[dirPlot setXAxisLabel:@"Direction (theta)"];
	[[dirPlot scale] setAutoAdjustYMax:YES];
	[[dirPlot scale] setHeight:1];
	[dirPlot setPoints:numOfDir];
	[dirPlot setXMin:0.0 xMax:numOfDir-1];
	[histButton0 removeAllItems];
	[histButton0 addItemsWithTitles:labelArrayDir];
	[histButton0 selectItemAtIndex:histIndex0];
	
	spikeArraySpeed = [[[NSMutableArray alloc] init] autorelease];
	for (index = 0; index < kMaxPlots; index++){
		[spikeArraySpeed addObject:[[[JLNormDist alloc] init] autorelease]];
	}	
	[speedPlot setXAxisTickLabels:labelArraySpeed];
	[speedPlot addPlot:spikeArraySpeed plotColor:[LLStandardDataEvents eotColor:0]];
	[speedPlot setTitle:[NSString stringWithFormat:@"Speed Tuning"]];
	[speedPlot setYAxisLabel:@"Firing Rate (Hz)"];
	[speedPlot setXAxisLabel:@"Speed (deg/s)"];
	[[speedPlot scale] setAutoAdjustYMax:YES];
	[[speedPlot scale] setHeight:1];
	[speedPlot setPoints:numOfSpeeds];
	[speedPlot setXMin:0.0 xMax:numOfSpeeds - 1];
	[speedHistButton removeAllItems];
	[speedHistButton addItemsWithTitles:labelArraySpeed];
	[speedHistButton selectItemAtIndex:histSpeedIndex];
	
	spikeArrayTF = [[NSMutableArray alloc] init];
	for (index = 0; index < kMaxPlots; index++){
		[spikeArrayTF addObject:[[JLNormDist alloc] init]];
		[[spikeArrayTF objectAtIndex:index] release];
	}	
	[tfPlot setXAxisTickLabels:labelArrayTF];
	[tfPlot addPlot:spikeArrayTF plotColor:[LLStandardDataEvents eotColor:0]];
	[spikeArrayTF release];
	[tfPlot setTitle:[NSString stringWithFormat:@"Temporal Frequency Tuning"]];
	[tfPlot setYAxisLabel:@"Firing Rate (Hz)"];
	[tfPlot setXAxisLabel:@"Temporal Frequency (cyc/s)"];
	[[tfPlot scale] setAutoAdjustYMax:YES];
	[[tfPlot scale] setHeight:1];
	[tfPlot setPoints:numOfTF];
	[tfPlot setXMin:0.0 xMax:numOfTF-1];
	[histButton4 removeAllItems];
	[histButton4 addItemsWithTitles:labelArrayTF];
	[histButton4 selectItemAtIndex:histIndex4];
	
	spikeArraySF = [[NSMutableArray alloc] init];
	for (index = 0; index < kMaxPlots; index++){
		[spikeArraySF addObject:[[JLNormDist alloc] init]];
		[[spikeArraySF objectAtIndex:index] release];
	}	
	[sfPlot setXAxisTickLabels:labelArraySF];
	[sfPlot addPlot:spikeArraySF plotColor:[LLStandardDataEvents eotColor:0]];
	[spikeArraySF release];
	[sfPlot setTitle:[NSString stringWithFormat:@"Spatial Frequency Tuning"]];
	[sfPlot setYAxisLabel:@"Firing Rate (Hz)"];
	[sfPlot setXAxisLabel:@"Spatial Frequency (cyc/deg)"];
	[[sfPlot scale] setAutoAdjustYMax:YES];
	[[sfPlot scale] setHeight:1];
	[sfPlot setPoints:numOfSF];
	[sfPlot setXMin:0.0 xMax:numOfSF-1];
	[histButton2 removeAllItems];
	[histButton2 addItemsWithTitles:labelArraySF];
	[histButton2 selectItemAtIndex:histIndex2];

	for (h = 0; h < kMaxSRF; h++){
		spikeArraySRF[h] = [[NSMutableArray alloc] init];
		for (index = 0; index < kMaxSRF; index++){
			[spikeArraySRF[h] addObject:[[[JLNormDist alloc] init] autorelease]];
		}
	}
	[srfPlot0 setScale:plotScaling];	
	[srfPlot0 setXAxisTickLabels:labelArraySRF];
	[srfPlot0 addPlot:spikeArraySRF[0] plotColor:[LLStandardDataEvents eotColor:0]];
	[spikeArraySRF[0] release];
	[srfPlot0 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f)", radius]];
	[srfPlot0 setYAxisLabel:@"Firing Rate (Hz)"];
	[srfPlot0 setXAxisLabel:@"Spatial Location (theta)"];
	[[srfPlot0 scale] setAutoAdjustYMax:YES];
	[[srfPlot0 scale] setHeight:1];
	[srfPlot0 setPoints:numOfPresent];
	[srfPlot0 setXMin:0.0 xMax:numOfPresent-1];
	[histButton1 removeAllItems];
	[histButton1 addItemsWithTitles:labelArraySRF];
	[histButton1 selectItemAtIndex:histIndex1];
	
	[srfPlot1 setScale:plotScaling];	
	[srfPlot1 setXAxisTickLabels:labelArraySRF];
	[srfPlot1 addPlot:spikeArraySRF[1] plotColor:[LLStandardDataEvents eotColor:0]];
	[srfPlot1 addPlot:spikeArraySRF[2] plotColor:[LLStandardDataEvents eotColor:1]];	
	[spikeArraySRF[1] release];
	[spikeArraySRF[2] release];
	[srfPlot1 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - betRows, radius + betRows]];
	[srfPlot1 setYAxisLabel:@"Firing Rate (Hz)"];
	[srfPlot1 setXAxisLabel:@"Spatial Location (theta)"];
	[[srfPlot1 scale] setAutoAdjustYMax:YES];
	[[srfPlot1 scale] setHeight:1];
	[srfPlot1 setPoints:numOfPresent];
	[srfPlot1 setXMin:0.0 xMax:numOfPresent-1];
	[histButton3 removeAllItems];
	[histButton3 addItemsWithTitles:labelArraySRF];
	[histButton3 selectItemAtIndex:histIndex3];
	[hist0Button selectItemAtIndex:hist0Index];
	[hist1Button selectItemAtIndex:hist1Index];
	
	[srfPlot2 setScale:plotScaling];					
	[srfPlot2 setXAxisTickLabels:labelArraySRF];
	[srfPlot2 addPlot:spikeArraySRF[3] plotColor:[LLStandardDataEvents eotColor:0]];
	[srfPlot2 addPlot:spikeArraySRF[4] plotColor:[LLStandardDataEvents eotColor:1]];	
	[spikeArraySRF[3] release];
	[spikeArraySRF[4] release];
	[srfPlot2 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - 2*betRows, radius + 2*betRows]];
	[srfPlot2 setYAxisLabel:@"Firing Rate (Hz)"];
	[srfPlot2 setXAxisLabel:@"Spatial Location (theta)"];
	[[srfPlot2 scale] setAutoAdjustYMax:YES];
	[[srfPlot2 scale] setHeight:1];
	[srfPlot2 setPoints:numOfPresent];
	[srfPlot2 setXMin:0.0 xMax:numOfPresent-1];
	[histButton5 removeAllItems];
	[histButton5 addItemsWithTitles:labelArraySRF];
	[histButton5 selectItemAtIndex:histIndex5];
	
	histArray[0] = histView0;
	histArray[1] = histView1;
	histArray[2] = histView2;
	histArray[3] = histView3;
	histArray[4] = histView4;
	histArray[5] = histView5;
	histArray[6] = speedHistView;
	histPlotColor = [NSColor colorWithDeviceRed:0.0 green:0.0 blue:0.3 alpha:0.6];
	histLineColor = [NSColor colorWithDeviceRed:0.3 green:0.3 blue:0.3 alpha:1.0];
	
	for (i = 0; i < kMaxSRF; i++){
		for (j = 0; j < kMaxPlots; j++){
			for (k = 0; k < kMaxSpikeTime; k++){
				spikeHistSRF[i][j][k] = 0;
				spikeHistSpeed[j][k] = 0;
				spikeHistDir[j][k] = 0;
				spikeHistSF[j][k] = 0;
				spikeHistTF[j][k] = 0;
			}
			countHistDir[j]= 0;
			countHistSpeed[j]= 0;
			countHistSF[j] = 0;
			countHistTF[j] = 0;
			countHistSRF[i][j] = 0;
		}
	}
	
    histScaling = [[[LLViewScale alloc] init] autorelease]; 
	[histScaling setAutoAdjustYMin:NO];
	for (h = 0; h < kMaxHists; h++) {
		[histArray[h] setScale:histScaling];
		[histArray[h] setPlotBins:kPlotBinsDefault];
		[histArray[h] setAutoBinWidth:NO];
		[histArray[h] setSumWhenBinning:NO];
		[histArray[h] fillXFrom:-1.0 to:4.0 color:histLineColor];
		[histArray[h] setXAxisLabel:@"time (ms)"];
		if (h == 0) {
			[histArray[h] setYAxisLabel:@"response (spikes/s)"];
		}
		
	}
	[histArray[0] setTitle:[NSString stringWithFormat:@"DTuning"]];
	[histArray[0] setData:spikeHistDir[histIndex0] length:kMaxSpikeTime color:histPlotColor];
	[histArray[1] setTitle:[NSString stringWithFormat:@"RFMap"]];
	[histArray[1] setData:spikeHistSRF[0][histIndex1] length:kMaxSpikeTime color:histPlotColor];
	[histArray[2] setTitle:[NSString stringWithFormat:@"SFTuning"]];
	[histArray[2] setData:spikeHistSF[histIndex2] length:kMaxSpikeTime color:histPlotColor];
	[histArray[3] setTitle:[NSString stringWithFormat:@"RFMap"]];
	[histArray[3] setData:spikeHistSRF[hist0Index][histIndex3] length:kMaxSpikeTime color:histPlotColor];
	[histArray[4] setTitle:[NSString stringWithFormat:@"TFTuning"]];
	[histArray[4] setData:spikeHistTF[histIndex4] length:kMaxSpikeTime color:histPlotColor];
	[histArray[5] setTitle:[NSString stringWithFormat:@"RFMap"]];
	[histArray[5] setData:spikeHistSRF[hist1Index][histIndex5] length:kMaxSpikeTime color:histPlotColor];
	[histArray[6] setTitle:[NSString stringWithFormat:@"Speed"]];
	[histArray[6] setData:spikeHistSpeed[histSpeedIndex] length:kMaxSpikeTime color:histPlotColor];
	
	[self changeStimDurMS];
	

	if (numOfRows < 2){
		[srfPlot1 setHidden:(numOfRows < 1)];
		[histArray[3] setHidden:(numOfRows < 1)];
		[hist0Button setHidden:(numOfRows < 1)];
		[histButton3 setHidden:(numOfRows < 1)];
		
		[srfPlot2 setHidden:(numOfRows < 1)];
		[histArray[5] setHidden:(numOfRows < 1)];
		[hist1Button setHidden:(numOfRows < 1)];		
		[histButton5 setHidden:(numOfRows < 1)];
	}
	else{
		[srfPlot1 setHidden:NO];
		[histArray[3] setHidden:NO];
		[hist0Button setHidden:NO];
		[histButton3 setHidden:NO];
	
		[srfPlot2 setHidden:NO];
		[histArray[5] setHidden:NO];
		[hist1Button setHidden:NO];		
		[histButton5 setHidden:NO];
	}

//////////////////////////////////////////////////////////////////////////////////////////////////////////

    [labelArrayDir release];				// retained by plotViews and histViews
	[labelArraySpeed release];
    [labelArrayTF release];				// retained by plotViews and histViews
    [labelArraySF release];				// retained by plotViews and histViews
    [labelArraySRF release];				// retained by plotViews and histViews

    [[zoomButton cell] setBordered:NO];
    [[zoomButton cell] setBezeled:YES];
    [[zoomButton cell] setFont:[NSFont labelFontOfSize:10.0]];
    
// Work down from the default window max size to a default content max size, which 
// we will use as a reference for setting window max size when the view scaling is changed.

    maxScrollRect = [NSWindow contentRectForFrameRect:
        NSMakeRect(0, 0, [[self window] maxSize].width, [[self window] maxSize].height)
        styleMask:[[self window] styleMask]];
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
    hScroller = [scrollView horizontalScroller];
    vScroller = [scrollView verticalScroller];
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
            horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
            borderType:[scrollView borderType]
            controlSize:[hScroller controlSize] scrollerStyle:[hScroller scrollerStyle]];
#else
    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
             hasHorizontalScroller:YES hasVerticalScroller:YES borderType:[scrollView borderType]];
#endif
//    baseMaxContentSize = [NSScrollView contentSizeForFrameSize:maxScrollRect.size
//            hasHorizontalScroller:YES hasVerticalScroller:YES
//            borderType:[scrollView borderType]];
    
// Set to the default zoom.  This has to be done after setting baseMaxContentSize, 
// because setScaleFactor uses that

    defaultZoom = [[task defaults] integerForKey:SRFMSpikeWindowZoomKey];
    for (index = 0; index < [[zoomButton itemArray] count]; index++) {
        if ([[zoomButton itemAtIndex:index] tag] == defaultZoom) {
            [zoomButton selectItemAtIndex:index];
            [self setScaleFactor:defaultZoom / 100.0];
            break;
        }
    }

	[[self window] setFrameUsingName:SRFMSpikeAutosaveKey];			// Needed when opened a second time
    if ([[task defaults] boolForKey:SRFMSpikeWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }
    
    [self positionZoomButton];							// position zoom must be after visible
    [super windowDidLoad];
}


- (void) makeLabels {
	
	long index, numOfPresent, numOfDir, numOfTF, numOfSF, steps, i;
	double rangeDeg, minTF, minSF, minDir, maxTF, maxSF, maxDir, radius, azi, ele, theta, theta1, theta2, freq, value;
	double min, max, logSpeedStep;
	NSString *stringDir, *stringTF, *stringSF, *stringSRF;
	
	rangeDeg = [[task defaults] floatForKey:SRFMRangeDegKey];
	numOfPresent = [[task defaults] integerForKey:SRFMNumOfPresentPRowKey];
	numOfDir = [[task defaults] integerForKey:SRFMNumOfDirKey];
	numOfTF = [[task defaults] integerForKey:SRFMNumOfTempFreqKey];
	numOfSF = [[task defaults] integerForKey:SRFMNumOfSpatialFreqKey];
	minTF = [[task defaults] floatForKey:SRFMTempFreqMinKey];
	minSF = [[task defaults] floatForKey:SRFMSpatialFreqMinKey];
	minDir = [[task defaults] floatForKey:SRFMDirMinDegKey]; 
	maxTF = [[task defaults] floatForKey:SRFMTempFreqMaxKey];
	maxSF = [[task defaults] floatForKey:SRFMSpatialFreqMaxKey];
	maxDir = [[task defaults] floatForKey:SRFMDirMaxDegKey];
	azi = [[task defaults] floatForKey:SRFMAzimuthRFDegKey];
	ele = [[task defaults] floatForKey:SRFMElevationRFDegKey];
	radius = sqrt(azi*azi + ele*ele);
		
    [labelArrayDir removeAllObjects]; // Label for performance plot
	[labelArraySpeed removeAllObjects];
    [labelArrayTF removeAllObjects]; // Label for performance plot
    [labelArraySF removeAllObjects]; // Label for performance plot
    [labelArraySRF removeAllObjects]; // Label for performance plot
	
	theta = (maxDir - minDir)/(double)(numOfDir - 1);
	for (index = 0; index < numOfDir;index++){
		value = minDir + theta*(double)index;
		stringDir = [NSString stringWithFormat:@"%4.0f", value];
		[labelArrayDir addObject:stringDir];
	}
	
	steps = [[task defaults] integerForKey:SRFMNumOfSpeedsKey];
	min = [[task defaults] floatForKey:SRFMSpeedMinDPSKey]; 
	max = [[task defaults] floatForKey:SRFMSpeedMaxDPSKey]; 
	logSpeedStep = (log(max) - log(min)) / (steps - 1.0);
	for (index = 0; index < steps; index++){
		value = exp(log(min) + index * logSpeedStep);
		stringDir = [NSString stringWithFormat:@"%4.0f", value];
		[labelArraySpeed addObject:stringDir];
	}
	
	freq = (maxTF - minTF)/(double)(numOfTF - 1);
	for (index = 0;index < numOfTF ; index++){
		value = minTF + freq *(double)index;
		stringTF = [NSString stringWithFormat:@"%4.1f", value];
		[labelArrayTF addObject:stringTF];
	}
	
	freq = (maxSF - minSF)/(double)(numOfSF - 1);
	for (index = 0;index < numOfSF ; index++){
		value = minSF + freq *(double)index;
		stringSF = [NSString stringWithFormat:@"%4.1f", value];
		[labelArraySF addObject:stringSF];
	}

	theta	= rangeDeg;///radius;
	theta1	= acos(azi/radius);
	if (ele < 0){ 
		theta1 = 2*kPhi - theta1;
	}
	if (theta1 > 2*kPhi) theta1 = theta1 - 2*kPhi;
	theta1 = theta1*180.0/kPhi;
	theta2 = theta/(double)numOfPresent;
	
	if(numOfPresent%2 == 0){
		for(i = -numOfPresent/2; i < numOfPresent/2; i++){
			value = theta1 + (i+0.5)*theta2;
			stringSRF = [NSString stringWithFormat:@"%4.0f", value];
			[labelArraySRF addObject:stringSRF];
		}
	}
	else {
		for(i = -(numOfPresent-1)/2;i <= (numOfPresent-1)/2; i++){
			value  = theta1 + i*theta2;
			stringSRF = [NSString stringWithFormat:@"%4.0f", value];
			[labelArraySRF addObject:stringSRF];
		}
	}
	
}

// Change Stimulus Duration msec//////////////////////////////////////////////////////

- (void) changeStimDurMS{

    long h, index, base, labelSpacing;
    long factors[] = {1, 2, 5};
 
// Find the appropriate spacing for x axis labels

	index = 0;
	base = 1;
    while ((stimDurMS / kXTickSpacing) / (base * factors[index]) > 2) {
        index = (index + 1) % (sizeof(factors) / sizeof(long));
        if (index == 0) {
            base *= 10;
        }
    }
    labelSpacing = base * factors[index];

// Change the ticks and tick label spacing for each histogram

    for (h = 0; h < kMaxHists; h++) {
        [histArray[h] setDataLength:MIN(stimDurMS + 100, kMaxSpikeTime)];
        [histArray[h] setDisplayXMin:-50 xMax:MIN(stimDurMS + 50, kMaxSpikeTime - 50)];
        [histArray[h] setXAxisTickSpacing:kXTickSpacing];
        [histArray[h] setXAxisTickLabelSpacing:labelSpacing];
        [histArray[h] setNeedsDisplay:YES];
    }
}

- (void) dirParam:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long j, k, steps;
	
	steps = [[task defaults] integerForKey:SRFMNumOfDirKey];
//	index = [[task defaults] integerForKey:SRFMSpikeWindow0HistKey];
	
    [self makeLabels];
	
	[dirPlot setXAxisTickLabels:labelArrayDir];
	[[dirPlot scale] setAutoAdjustYMax:YES];
	[[dirPlot scale] setHeight:1];
	[dirPlot setPoints:steps];
	[dirPlot setXMin:0.0 xMax:steps-1];
	[histButton0 removeAllItems];
	[histButton0 addItemsWithTitles:labelArrayDir];
	[histButton0 selectItemAtIndex:histIndex0];
	
	for (j = 0; j < kMaxPlots; j++){
		for (k = 0; k < kMaxSpikeTime; k++){
			spikeHistDir[j][k] = 0;
		}
		countHistDir[j]= 0;
	}
	[histArray[0] setData:spikeHistDir[histIndex0] length:kMaxSpikeTime color:histPlotColor];
	[self changeStimDurMS];
	[histArray[0] setNeedsDisplay:YES];
	[spikeArrayDir makeObjectsPerformSelector:@selector(clear)];
	[dirPlot setNeedsDisplay:YES];
}

- (void) positionZoomButton {

    NSRect scrollerRect, buttonRect;

    scrollerRect = [[scrollView horizontalScroller] frame];
    scrollerRect.size.width = [scrollView frame].size.width - scrollerRect.size.height - 8;
    NSDivideRect(scrollerRect, &buttonRect, &scrollerRect, 60.0, NSMaxXEdge);
    [[scrollView horizontalScroller] setFrame:scrollerRect];
    
    buttonRect.origin.y = 1;
    [zoomButton setFrame:buttonRect];
}

- (void) setScaleFactor:(double)factor {

    NSSize maxContentSize;
    NSRect scrollFrameRect, windowFrameRect;
    NSScroller *hScroller, *vScroller;
    double delta;
    static double scaleFactor = 1.0;
  
    if (scaleFactor != factor) {
        delta = factor / scaleFactor;
        [[scrollView contentView] scaleUnitSquareToSize:NSMakeSize(delta, delta)];
        scaleFactor = factor;
        [self positionZoomButton];
        [scrollView display];

// Limit the maximum size of the window.  
  
        maxContentSize.width = baseMaxContentSize.width * factor;
        maxContentSize.height = baseMaxContentSize.height * factor;
        scrollFrameRect.origin = NSMakePoint(0, 0);
#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070
        hScroller = [scrollView horizontalScroller];
        vScroller = [scrollView verticalScroller];
        scrollFrameRect.size = [NSScrollView frameSizeForContentSize:maxContentSize
                horizontalScrollerClass:[hScroller class] verticalScrollerClass:[vScroller class]
                borderType:[scrollView borderType]
                controlSize:[hScroller controlSize] scrollerStyle:[hScroller scrollerStyle]];
#else
        scrollFrameRect.size = [NSScrollView frameSizeForContentSize:maxContentSize
                hasHorizontalScroller:YES hasVerticalScroller:YES borderType:[scrollView borderType]];
#endif	
//        scrollFrameRect.size = [NSScrollView frameSizeForContentSize:maxContentSize
//            hasHorizontalScroller:YES hasVerticalScroller:YES 
//            borderType:[scrollView borderType]];
        windowFrameRect = [NSWindow frameRectForContentRect:scrollFrameRect
                styleMask:[[self window] styleMask]];
        [[self window] setMaxSize:windowFrameRect.size];
   }
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification {

	[[task defaults] setObject:[NSNumber numberWithBool:YES] 
                forKey:SRFMSpikeWindowVisibleKey];
}


- (void) windowDidResize:(NSNotification *)aNotification {

	[self positionZoomButton];
}

- (BOOL) windowShouldClose:(NSNotification *)aNotification {

    [[self window] orderOut:self];
    [[task defaults] setObject:[NSNumber numberWithBool:NO] 
                forKey:SRFMSpikeWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

// Methods related to data events follow:


- (void)dotsOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[self doStimulusOffWithTime:[eventTime unsignedLongValue]];
}

- (void)gaborOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[self doStimulusOffWithTime:[eventTime unsignedLongValue]];
}

- (void) prestim:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
    validSpikes = YES;
	preStimTimeMS = [eventTime unsignedLongValue];
}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long i, j, k, h, steps, numOfTF, numOfSF, numOfPresent, numOfRows;
	double	azi, ele, radius, betRows;

	numOfTF = [[task defaults] integerForKey:SRFMNumOfTempFreqKey];
	numOfSF = [[task defaults] integerForKey:SRFMNumOfSpatialFreqKey];
	numOfPresent = [[task defaults] integerForKey:SRFMNumOfPresentPRowKey];
	azi = [[task defaults] floatForKey:SRFMAzimuthRFDegKey];
	ele = [[task defaults] floatForKey:SRFMElevationRFDegKey];
	radius = sqrt(azi*azi + ele*ele);
	betRows = [[task defaults] floatForKey:SRFMBetweenRowsKey];
	numOfRows = [[task defaults] integerForKey:SRFMNumOfRowsKey];

	stimDurMS = [[task defaults] integerForKey:SRFMStimDurMSKey];

	hist0Index = [[task defaults] integerForKey:SRFMSpikeWindowHist0Key];
	hist1Index = [[task defaults] integerForKey:SRFMSpikeWindowHist1Key];
	histIndex0 = [[task defaults] integerForKey:SRFMSpikeWindow0HistKey];
	histIndex1 = [[task defaults] integerForKey:SRFMSpikeWindow1HistKey];
	histIndex2 = [[task defaults] integerForKey:SRFMSpikeWindow2HistKey];
	histIndex3 = [[task defaults] integerForKey:SRFMSpikeWindow3HistKey];
	histIndex4 = [[task defaults] integerForKey:SRFMSpikeWindow4HistKey];
	histIndex5 = [[task defaults] integerForKey:SRFMSpikeWindow5HistKey];
	histSpeedIndex = [[task defaults] integerForKey:SRFMSpikeWindow6HistKey];
	
    [self makeLabels];

	steps = [[task defaults] integerForKey:SRFMNumOfDirKey];
	[dirPlot setXAxisTickLabels:labelArrayDir];
//	[[dirPlot scale] setAutoAdjustYMax:YES];
	[[dirPlot scale] setHeight:1];
	[dirPlot setPoints:steps];
	[dirPlot setXMin:0.0 xMax:steps - 1];
	[histButton0 removeAllItems];
	[histButton0 addItemsWithTitles:labelArrayDir];
	[histButton0 selectItemAtIndex:histIndex0];
	
	[speedPlot setXAxisTickLabels:labelArraySpeed];
//	[[speedPlot scale] setAutoAdjustYMax:YES];
	[[speedPlot scale] setHeight:1];
	steps = [[task defaults] integerForKey:SRFMNumOfSpeedsKey];
	[speedPlot setPoints:steps];
	[speedPlot setXMin:0.0 xMax:steps - 1];
	[speedHistButton removeAllItems]; 
	[speedHistButton addItemsWithTitles:labelArraySpeed];
	[speedHistButton selectItemAtIndex:histSpeedIndex];
	
	[tfPlot setXAxisTickLabels:labelArrayTF];
//	[[tfPlot scale] setAutoAdjustYMax:YES];
	[[tfPlot scale] setHeight:1];
	[tfPlot setPoints:numOfTF];
	[tfPlot setXMin:0.0 xMax:numOfTF-1];
	[histButton4 removeAllItems];
	[histButton4 addItemsWithTitles:labelArrayTF];
	[histButton4 selectItemAtIndex:histIndex4];
	
	[sfPlot setXAxisTickLabels:labelArraySF];
//	[[sfPlot scale] setAutoAdjustYMax:YES];
	[[sfPlot scale] setHeight:1];
	[sfPlot setPoints:numOfSF];
	[sfPlot setXMin:0.0 xMax:numOfSF-1];
	[histButton2 removeAllItems];
	[histButton2 addItemsWithTitles:labelArraySF];
	[histButton2 selectItemAtIndex:histIndex2];

	[srfPlot0 setXAxisTickLabels:labelArraySRF];
	[srfPlot0 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f)", radius]];	
//	[[srfPlot0 scale] setAutoAdjustYMax:YES];
	[[srfPlot0 scale] setHeight:1];
	[srfPlot0 setPoints:numOfPresent];
	[srfPlot0 setXMin:0.0 xMax:numOfPresent-1];
	[histButton1 removeAllItems];
	[histButton1 addItemsWithTitles:labelArraySRF];
	[histButton1 selectItemAtIndex:histIndex1];
	
	[srfPlot1 setXAxisTickLabels:labelArraySRF];
	[srfPlot1 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - betRows, radius + betRows]];	
//	[[srfPlot1 scale] setAutoAdjustYMax:YES];
	[[srfPlot1 scale] setHeight:1];
	[srfPlot1 setPoints:numOfPresent];
	[srfPlot1 setXMin:0.0 xMax:numOfPresent-1];
	[histButton3 removeAllItems];
	[histButton3 addItemsWithTitles:labelArraySRF];
	[histButton3 selectItemAtIndex:histIndex3];

	[hist0Button selectItemAtIndex:hist0Index];
	[hist1Button selectItemAtIndex:hist1Index];
	
	[srfPlot2 setXAxisTickLabels:labelArraySRF];
	[srfPlot2 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - 2*betRows, radius + 2*betRows]];
//	[[srfPlot2 scale] setAutoAdjustYMax:YES];
	[[srfPlot2 scale] setHeight:1];
	[srfPlot2 setPoints:numOfPresent];
	[srfPlot2 setXMin:0.0 xMax:numOfPresent-1];
	[histButton5 removeAllItems];
	[histButton5 addItemsWithTitles:labelArraySRF];
	[histButton5 selectItemAtIndex:histIndex5];

	for (i = 0; i < kMaxSRF; i++){
		for (j = 0; j < kMaxPlots; j++){
			for (k = 0; k < kMaxSpikeTime; k++){
				spikeHistSRF[i][j][k] = 0;
				spikeHistDir[j][k] = 0;
				spikeHistSpeed[j][k] = 0;
				spikeHistSF[j][k] = 0;
				spikeHistTF[j][k] = 0;
			}
			countHistDir[j]= 0;
			countHistSpeed[j]= 0;
			countHistSF[j] = 0;
			countHistTF[j] = 0;
			countHistSRF[i][j] = 0;
		}
		[spikeArraySRF[i] makeObjectsPerformSelector:@selector(clear)];
	}
	
	[histArray[0] setData:spikeHistDir[histIndex0] length:kMaxSpikeTime color:histPlotColor];
	[histArray[1] setData:spikeHistSRF[0][histIndex1] length:kMaxSpikeTime color:histPlotColor];
	[histArray[2] setData:spikeHistSF[histIndex2] length:kMaxSpikeTime color:histPlotColor];
	[histArray[3] setData:spikeHistSRF[hist0Index][histIndex3] length:kMaxSpikeTime color:histPlotColor];
	[histArray[4] setData:spikeHistTF[histIndex4] length:kMaxSpikeTime color:histPlotColor];
	[histArray[5] setData:spikeHistSRF[hist1Index][histIndex5] length:kMaxSpikeTime color:histPlotColor];
	[histArray[6] setData:spikeHistSpeed[histSpeedIndex] length:kMaxSpikeTime color:histPlotColor];
	
	[self changeStimDurMS];
	
	for (h = 0; h < kMaxHists; h++) {
		[histArray[h] setNeedsDisplay:YES];
	}
	
	[spikeArrayDir makeObjectsPerformSelector:@selector(clear)];
	[spikeArraySpeed makeObjectsPerformSelector:@selector(clear)];
	[spikeArraySF makeObjectsPerformSelector:@selector(clear)];
	[spikeArrayTF makeObjectsPerformSelector:@selector(clear)];
	
	[dirPlot setNeedsDisplay:YES];
	[speedPlot setNeedsDisplay:YES];
	[sfPlot setNeedsDisplay:YES];
	[tfPlot setNeedsDisplay:YES];
	[srfPlot0 setNeedsDisplay:YES];
	[srfPlot1 setNeedsDisplay:YES];
	[srfPlot2 setNeedsDisplay:YES];
	
	[srfPlot1 setHidden:(numOfRows < 1)];
	[srfPlot2 setHidden:(numOfRows < 1)];
	[histArray[3] setHidden:(numOfRows < 1)];
	[histArray[5] setHidden:(numOfRows < 1)];
	[hist0Button setHidden:(numOfRows < 1)];
	[hist1Button setHidden:(numOfRows < 1)];		
	[histButton3 setHidden:(numOfRows < 1)];	
	[histButton5 setHidden:(numOfRows < 1)];
}

- (void) speedParam:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long j, k, steps;
	
	steps = [[task defaults] integerForKey:SRFMNumOfSpeedsKey];
//	index = [[task defaults] integerForKey:SRFMSpikeWindow6HistKey];
	
    [self makeLabels];
	
	[speedPlot setXAxisTickLabels:labelArraySpeed];
	[[speedPlot scale] setAutoAdjustYMax:YES];
	[[speedPlot scale] setHeight:1];
	[speedPlot setPoints:steps];
	[speedPlot setXMin:0.0 xMax:steps-1];
	[speedHistButton removeAllItems];
	[speedHistButton addItemsWithTitles:labelArraySpeed];
	[speedHistButton selectItemAtIndex:histSpeedIndex];
	
	for (j = 0; j < kMaxPlots; j++) {
		for (k = 0; k < kMaxSpikeTime; k++) {
			spikeHistSpeed[j][k] = 0;
		}
		countHistSpeed[j]= 0;
	}
	[histArray[6] setData:spikeHistSpeed[histSpeedIndex] length:kMaxSpikeTime color:histPlotColor];
	[self changeStimDurMS];
	[histArray[6] setNeedsDisplay:YES];
	[spikeArraySpeed makeObjectsPerformSelector:@selector(clear)];
	[speedPlot setNeedsDisplay:YES];
}

- (void)spikeData:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long spike, spikes, bin;
	short *pSpikes;
    
	if (!validSpikes) {
        return;
    }
	pSpikes = (short *)[eventData bytes];
	spikes = [eventData length] / sizeof(short);
	for (spike = 0; spike < spikes; spike++) {
		bin = *pSpikes++ - (preStimTimeMS - trialStartTimeMS);
        if (bin >= 0 && bin < kMaxBins) {					// only spikes during stimulus presentation
            trialHist[bin]++;								// add to spike histogram
        }
		
	}
}

- (void) tfParam:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	long j, k, numOfTF;
	
	numOfTF = [[task defaults] integerForKey:SRFMNumOfTempFreqKey];
	histIndex4 = [[task defaults] integerForKey:SRFMSpikeWindow4HistKey];
 
	[self makeLabels];

	[tfPlot setXAxisTickLabels:labelArrayTF];
	[[tfPlot scale] setAutoAdjustYMax:YES];
	[[tfPlot scale] setHeight:1];
	[tfPlot setPoints:numOfTF];
	[tfPlot setXMin:0.0 xMax:numOfTF-1];

	[histButton4 removeAllItems];
	[histButton4 addItemsWithTitles:labelArrayTF];
	[histButton4 selectItemAtIndex:histIndex4];

	for (j = 0; j < kMaxPlots; j++){
		for (k = 0; k < kMaxSpikeTime; k++){
			spikeHistTF[j][k] = 0;
		}
			countHistTF[j] = 0;
	}
	
	[histArray[4] setData:spikeHistTF[histIndex4] length:kMaxSpikeTime color:histPlotColor];
	
	[self changeStimDurMS];

	[histArray[4] setNeedsDisplay:YES];
	
	[spikeArrayTF makeObjectsPerformSelector:@selector(clear)];
	[tfPlot setNeedsDisplay:YES];

}

- (void) sfParam:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long j, k, numOfSF;

	numOfSF = [[task defaults] integerForKey:SRFMNumOfSpatialFreqKey];
	histIndex2 = [[task defaults] integerForKey:SRFMSpikeWindow2HistKey];

    [self makeLabels];

	[sfPlot setXAxisTickLabels:labelArraySF];
	[[sfPlot scale] setAutoAdjustYMax:YES];
	[[sfPlot scale] setHeight:1];
	[sfPlot setPoints:numOfSF];
	[sfPlot setXMin:0.0 xMax:numOfSF-1];

	[histButton2 removeAllItems];
	[histButton2 addItemsWithTitles:labelArraySF];
	[histButton2 selectItemAtIndex:histIndex2];

	for (j = 0; j < kMaxPlots; j++){
		for (k = 0; k < kMaxSpikeTime; k++){
			spikeHistSF[j][k] = 0;
		}
		countHistSF[j] = 0;
	}
	
	[histArray[2] setData:spikeHistSF[histIndex2] length:kMaxSpikeTime color:histPlotColor];

	[self changeStimDurMS];
		
	[histArray[2] setNeedsDisplay:YES];
	
	[spikeArraySF makeObjectsPerformSelector:@selector(clear)];
	[sfPlot setNeedsDisplay:YES];

}

- (void) srfParam:(NSData *)eventData eventTime:(NSNumber *)eventTime {
  
	long i, j, k, numOfPresent, numOfRows;
	double	azi, ele, radius, betRows;

	numOfPresent = [[task defaults] integerForKey:SRFMNumOfPresentPRowKey];
	azi = [[task defaults] floatForKey:SRFMAzimuthRFDegKey];
	ele = [[task defaults] floatForKey:SRFMElevationRFDegKey];
	radius = sqrt(azi*azi + ele*ele);
	betRows = [[task defaults] floatForKey:SRFMBetweenRowsKey];
	numOfRows = [[task defaults] integerForKey:SRFMNumOfRowsKey];
	stimDurMS = [[task defaults] integerForKey:SRFMStimDurMSKey];

	hist0Index = [[task defaults] integerForKey:SRFMSpikeWindowHist0Key];
	hist1Index = [[task defaults] integerForKey:SRFMSpikeWindowHist1Key];
	histIndex1 = [[task defaults] integerForKey:SRFMSpikeWindow1HistKey];
	histIndex3 = [[task defaults] integerForKey:SRFMSpikeWindow3HistKey];
	histIndex5 = [[task defaults] integerForKey:SRFMSpikeWindow5HistKey];
	histSpeedIndex = [[task defaults] integerForKey:SRFMSpikeWindow6HistKey];

    [self makeLabels];

	[hist0Button selectItemAtIndex:hist0Index];
	[hist1Button selectItemAtIndex:hist1Index];
	
	[srfPlot0 setXAxisTickLabels:labelArraySRF];
	[srfPlot0 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f)", radius]];	
	[[srfPlot0 scale] setAutoAdjustYMax:YES];
	[[srfPlot0 scale] setHeight:1];
	[srfPlot0 setPoints:numOfPresent];
	[srfPlot0 setXMin:0.0 xMax:numOfPresent-1];
	
	[histButton1 removeAllItems];
	[histButton1 addItemsWithTitles:labelArraySRF];
	[histButton1 selectItemAtIndex:histIndex1];
	
	[srfPlot1 setXAxisTickLabels:labelArraySRF];
	[srfPlot1 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - betRows, radius + betRows]];	
	[[srfPlot1 scale] setAutoAdjustYMax:YES];
	[[srfPlot1 scale] setHeight:1];
	[srfPlot1 setPoints:numOfPresent];
	[srfPlot1 setXMin:0.0 xMax:numOfPresent-1];

	[histButton3 removeAllItems];
	[histButton3 addItemsWithTitles:labelArraySRF];
	[histButton3 selectItemAtIndex:histIndex3];
	
	[srfPlot2 setXAxisTickLabels:labelArraySRF];
	[srfPlot2 setTitle:[NSString stringWithFormat:@"RF Mapping (r = %2.1f, %2.1f)", radius - 2*betRows, radius + 2*betRows]];
	[[srfPlot2 scale] setAutoAdjustYMax:YES];
	[[srfPlot2 scale] setHeight:1];
	[srfPlot2 setPoints:numOfPresent];
	[srfPlot2 setXMin:0.0 xMax:numOfPresent-1];

	[speedHistButton removeAllItems];
	[speedHistButton addItemsWithTitles:labelArraySRF];
	[speedHistButton selectItemAtIndex:histIndex5];

	for (i = 0; i < kMaxSRF; i++){
		for (j = 0; j < kMaxPlots; j++){
			for (k = 0; k < kMaxSpikeTime; k++){
				spikeHistSRF[i][j][k] = 0;
			}
			countHistSRF[i][j] = 0;
		}
		[spikeArraySRF[i] makeObjectsPerformSelector:@selector(clear)];
	}
	
	[histArray[1] setData:spikeHistSRF[0][histIndex1] length:kMaxSpikeTime color:histPlotColor];
	[histArray[3] setData:spikeHistSRF[hist0Index][histIndex3] length:kMaxSpikeTime color:histPlotColor];
	[histArray[5] setData:spikeHistSRF[hist1Index][histIndex5] length:kMaxSpikeTime color:histPlotColor];
	
	[self changeStimDurMS];

	[histArray[1] setNeedsDisplay:YES];
	[histArray[3] setNeedsDisplay:YES];
	[histArray[5] setNeedsDisplay:YES];
	
	[srfPlot0 setNeedsDisplay:YES];
	[srfPlot1 setNeedsDisplay:YES];
	[srfPlot2 setNeedsDisplay:YES];
	
	if (numOfRows < 2){
		if (numOfRows < 1){
			[srfPlot1 setHidden:YES];
			[histArray[3] setHidden:YES];
			[hist0Button setHidden:YES];
			[histButton3 setHidden:YES];
			
			[srfPlot2 setHidden:YES];
			[histArray[5] setHidden:YES];
			[hist1Button setHidden:YES];		
			[speedHistButton setHidden:YES];
		}
		else{
			[srfPlot1 setHidden:NO];
			[histArray[3] setHidden:NO];
			[hist0Button setHidden:NO];
			[histButton3 setHidden:NO];

			[srfPlot2 setHidden:YES];
			[histArray[5] setHidden:YES];
			[hist1Button setHidden:YES];		
			[speedHistButton setHidden:YES];
		}
	}
	else{
		[srfPlot1 setHidden:NO];
		[histArray[3] setHidden:NO];
		[hist0Button setHidden:NO];
		[histButton3 setHidden:NO];
	
		[srfPlot2 setHidden:NO];
		[histArray[5] setHidden:NO];
		[hist1Button setHidden:NO];		
		[speedHistButton setHidden:NO];
	}

}

- (void) stimDur:(NSData *)eventData eventTime:(NSNumber *)eventTime {
    
	long newStimDurMS;
    
    [eventData getBytes:&newStimDurMS length:sizeof(long)];
    if (stimDurMS != newStimDurMS) {
        stimDurMS = newStimDurMS;
        [self changeStimDurMS];
    }
}

- (void)taskType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [eventData getBytes:&taskType length:sizeof(long)];
}


- (void) trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	long eotCode, steps, numOfSF, numOfPresent, numOfRows, i, j;
	
//	numOfTF = [[task defaults] integerForKey:SRFMNumOfTempFreqKey];
	numOfSF = [[task defaults] integerForKey:SRFMNumOfSpatialFreqKey];
	numOfPresent = [[task defaults] integerForKey:SRFMNumOfPresentPRowKey];
	numOfRows = [[task defaults] integerForKey:SRFMNumOfRowsKey];
	[eventData getBytes:&eotCode length:sizeof(long)];
	if (eotCode == kEOTCorrect) {
		switch (taskType) {
			case kDirectionTask:
				steps = [[task defaults] integerForKey:SRFMNumOfDirKey];
				for (i = 0; i < steps; i++){
					if (firingRateDir[i] >= 0) {
						[[spikeArrayDir objectAtIndex:i] addValue:firingRateDir[i] Ss:firingRateDirSS[i]
															Count:countDir[i]];
					}
				}
				[histArray[0] setData:spikeHistDir[histIndex0] length:MIN(stimDurMS+100, kMaxSpikeTime)
				 color:histPlotColor];
				[histArray[0] setYUnit:1000.0 / countHistDir[histIndex0]];				
				[histArray[0] setNeedsDisplay:YES];
				[dirPlot setNeedsDisplay:YES];
				break;
			case kSpeedTask:
				steps = [[task defaults] integerForKey:SRFMNumOfSpeedsKey];
				for (i = 0; i < steps; i++){
					if (firingRateSpeed[i] >= 0) {
						[[spikeArraySpeed objectAtIndex:i] addValue:firingRateSpeed[i] Ss:firingRateSpeedSS[i]
															  Count:countSpeed[i]];
					}
				}
				[histArray[6] setData:spikeHistSpeed[histSpeedIndex] length:MIN(stimDurMS+100, kMaxSpikeTime)
				 color:histPlotColor];
				[histArray[6] setYUnit:1000.0 / countHistSpeed[histSpeedIndex]];				
				[histArray[6] setNeedsDisplay:YES];
				[speedPlot setNeedsDisplay:YES];
				break;
			case kSpatialFreqTask:
				for (i = 0; i < numOfSF; i++){
					if(firingRateSF[i] >= 0){
						[[spikeArraySF objectAtIndex:i] addValue:firingRateSF[i] Ss:firingRateSFSS[i]
														   Count:countSF[i]];
					}
				}
				[histArray[2] setData:spikeHistSF[histIndex2] length:MIN(stimDurMS+100, kMaxSpikeTime)
				 color:histPlotColor];
				[histArray[2] setYUnit:1000.0 / countHistSF[histIndex2]];
				[histArray[2] setNeedsDisplay:YES];
				[sfPlot setNeedsDisplay:YES];
				break;
			case kTemporalFreqTask:			
				for (i = 0; i < numOfSF; i++){
					if(firingRateTF[i] >= 0){
						[[spikeArrayTF objectAtIndex:i] addValue:firingRateTF[i] Ss:firingRateTFSS[i]
														   Count:countTF[i]];
					}
				}
				[histArray[4] setData:spikeHistTF[histIndex4] length:MIN(stimDurMS+100, kMaxSpikeTime)
				 color:histPlotColor];
				[histArray[4] setYUnit:1000.0 / countHistTF[histIndex4]];
				[histArray[4] setNeedsDisplay:YES];
				[tfPlot setNeedsDisplay:YES];
				break;
			case kSpatialRFTask:
				switch(numOfRows){
					case 0:
						for (i = 0; i < numOfPresent; i++){
							if (firingRateSRF[0][i] >= 0){
								[[spikeArraySRF[0] objectAtIndex:i] addValue:firingRateSRF[0][i] Ss:firingRateSRFSS[0][i]
																	   Count:countSRF[0][i]];
							}
						}
						[histArray[1] setData:spikeHistSRF[0][histIndex1] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[1] setYUnit:1000.0 / countHistSRF[0][histIndex1]];
						[histArray[1] setNeedsDisplay:YES];
						[srfPlot0 setNeedsDisplay:YES];
						
						break;
					case 1:
						for (j = 0; j < 3; j++){
							for (i = 0; i < numOfPresent; i++){
								if (firingRateSRF[j][i] >= 0){
									[[spikeArraySRF[j] objectAtIndex:i] addValue:firingRateSRF[j][i] Ss:firingRateSRFSS[j][i]
																		   Count:countSRF[j][i]];
								}
							}
						}
						[histArray[1] setData:spikeHistSRF[0][histIndex1] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[1] setYUnit:1000.0 / countHistSRF[0][histIndex1]];
						[histArray[1] setNeedsDisplay:YES];
						
						[histArray[3] setData:spikeHistSRF[hist0Index][histIndex3] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[3] setYUnit:1000.0 / countHistSRF[hist0Index][histIndex3]];
						[histArray[3] setNeedsDisplay:YES];
						[srfPlot0 setNeedsDisplay:YES];
						[srfPlot1 setNeedsDisplay:YES];
						break;
					case 2:
						for (j = 0; j < kMaxSRF; j++){
							for (i = 0; i < numOfPresent; i++){
								if (firingRateSRF[j][i] >= 0){
									[[spikeArraySRF[j] objectAtIndex:i] addValue:firingRateSRF[j][i] Ss:firingRateSRFSS[j][i]
																		   Count:countSRF[j][i]];
								}
							}
						}
						[histArray[1] setData:spikeHistSRF[0][histIndex1] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[1] setYUnit:1000.0 / countHistSRF[0][histIndex1]];
						[histArray[1] setNeedsDisplay:YES];
						
						[histArray[3] setData:spikeHistSRF[hist0Index][histIndex3] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[3] setYUnit:1000.0 / countHistSRF[hist0Index][histIndex3]];
						[histArray[3] setNeedsDisplay:YES];
						
						[histArray[5] setData:spikeHistSRF[hist1Index][histIndex5] length:MIN(stimDurMS+100, kMaxSpikeTime)
						 color:histPlotColor];
						[histArray[5] setYUnit:1000.0 / countHistSRF[hist1Index][histIndex5]];
						[histArray[5] setNeedsDisplay:YES];
						
						[srfPlot0 setNeedsDisplay:YES];
						[srfPlot1 setNeedsDisplay:YES];
						[srfPlot2 setNeedsDisplay:YES];
						break;
				}
				break;
		}
    }
    validSpikes = NO;
}

- (void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long bin, i, j;
	
	trialStartTimeMS = [eventTime unsignedLongValue];
	
	for (bin = 0; bin < kMaxBins; bin++) {
        trialHist[bin] = 0;
    }
	
	for (i = 0; i < kMaxSRF; i++) {		
		for (j = 0; j < kMaxPlots; j++) {
			countSRF[i][j] = 0;
			countDir[j] = countSpeed[j] = countSF[j] = countTF[j] = 0;
			firingRateSRF[i][j] = -1;
			firingRateDir[j] = firingRateSpeed[j] = firingRateSF[j] = firingRateTF[j] = -1;
			firingRateSRFSS[i][j] = -1;
			firingRateDirSS[j] = firingRateSFSS[j] = firingRateTFSS[j] = firingRateSpeedSS[j] = -1;
		}
	}
}

- (void) visualStimOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{	
	stimOnTimeMS = [eventTime unsignedLongValue];	
	[eventData getBytes:&stimParams length:sizeof(SRFMStimParams)];
}

@end
