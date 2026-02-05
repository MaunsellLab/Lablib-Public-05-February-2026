//
//  HAChannelDataController.h
//  HumanAdaptation
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "HA.h"
#include "HAStateSystem.h"
#include "HAPlotView.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxPlotPoints		1000
#define kChannels			16
#define kMaxPlots			kMaxImageStims * (kMaxImageStims + 1)

@interface HAChannelDataController:NSWindowController {

@protected
    NSSize			baseMaxContentSize;
	NSView			*documentView;
	NSColor 		*highlightColor;
	HAPlotView		*sampleChannelPlot[kMaxPlots];
	LLViewScale		*plotScaling;
    NSMutableArray	*sampleChannelData[kChannels][kMaxPlots];						// an array of LLNormDist
	double			scaleFactor;
	NSMutableArray	*imageStimOnMSOneTrial;
    NSMutableArray	*indexImgOneTrial;
	NSMutableArray	*channelPointsOneTrial[kChannels];
	StimParams		stimParams;
	StimParams		lastStimParams;
	long			contentWidthPix;
	long			contentHeightPix;
	long			plotPointsLength;
	long			lastPlotPointsLength;
	long			highlightPoints;
	long			lastHighlightPoints;
	BOOL			channelRecorded[kChannels];
	BOOL			windowResize;
	long			trialStartMS;
	float			imageStimRate;
	long			imageStimOnDuty;
	DataParam		dataParam;
	float			sampleTiming;
	NSMutableArray	*xAxisLabelArray;
	NSMutableArray	*colors;
	BOOL			drawOn[kChannels];
	long			plotHighlightIndex;
	long			lastStimType;
	long			stimType;
	NSString		*stimNames;
	short			imageNameChange;
	short			lastImageNameChange;
	float			lastScale;
	
    IBOutlet		NSScrollView *scrollView;
    IBOutlet		NSPopUpButton *zoomButton;
	IBOutlet		NSPanel	*optionsSheet;
}

- (IBAction)doOptions:(id)sender;
- (IBAction)doRMSSelectivity:(id)sender;
- (IBAction)endOptionSheet:(id)sender;
- (IBAction)changeZoom:(id)sender;
- (IBAction)refreshSelectivity:(id)sender;
- (void)checkParams;
- (void)initColors;
- (void)makeDurations;
- (void)makeLabels;
- (void)positionPlots;
- (void)positionZoomButton;
- (void)setScaleFactor:(double)factor;
- (void)setWindowMaxSize;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (void)selectAllChannels;
- (void)setChannelPlotValues;
- (void)setDrawPlot;
- (void)setHightlightRange;

@end
