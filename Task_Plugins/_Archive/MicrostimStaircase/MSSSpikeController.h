//
//  MSSSpikeController.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "MSS.h"

#define kMaxBins			1000
#define kPlotBinsDefault	20
#define kPoststimMS			250
#define	kXTickSpacing		100

#define	bins				(MIN(kMaxBins, prestimMS + intervalMS + kPoststimMS))

extern 	NSString 	*spikeWindowVisibleKey;
extern 	NSString 	*spikeWindowZoomKey;

@interface MSSSpikeController:NSWindowController {

	NSSize			baseMaxContentSize;
	float			baseContentViewWidthPix;				// original width of view frame (and bounds)
    long			contrasts;
    long 			contrastIndex;
    LLHistView		*hist[kMaxHists];
    LLViewScale		*histScaling;
    NSColor 		*highlightColor;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
    long			prestimMS;
    unsigned long	prestimOnTimeMS;
    NSMutableArray	*responses;	
    double			spikeCount;
    double			spikeHists[kMaxHists][kMaxBins];
    double			spikeHistsN[kMaxHists];
    long			intervalMS;
    NSSize			staticWindowFrame;
    unsigned long	stimOnTimeMS;
	long			stimType;
	StimParams		stimParams[kStimTypes];
    unsigned long	trialStartTimeMS;
    long			trialHist[kMaxBins];
    BOOL			validSpikes;
    
    IBOutlet		LLHistView *histView0;
    IBOutlet		LLHistView *histView1;
    IBOutlet		LLHistView *histView2;
    IBOutlet		LLHistView *histView3;
    IBOutlet		LLHistView *histView4;
    IBOutlet		LLHistView *histView5;
    IBOutlet		LLHistView *histView6;
    IBOutlet		LLHistView *histView7;
    IBOutlet		LLPlotView *responsePlot;
    IBOutlet		NSScrollView *scrollView;
    IBOutlet		NSPopUpButton *zoomButton;
}

- (IBAction) changeZoom:(id)sender;
- (void) makeContrastLabels;
- (void) positionZoomButton;
- (void)setScaleFactor:(float)newFactor;

@end
