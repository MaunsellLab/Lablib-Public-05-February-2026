//
//  SRFMSpikeController.h
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 9/28/05.
//  Copyright 2005 John Maunsell Lab. All rights reserved.
//

#define kMaxBins			10000
#define	kMaxPlots			16
#define kMaxSpikeTime		1000
#define kPlotBinsDefault	10
#define	kXTickSpacing		100
#define kMaxSRF				5
#define kPadTimeMS			50

extern NSString 	*SRFMSpikeWindowVisibleKey;	
extern NSString 	*SRFMSpikeWindowZoomKey;

extern NSString	*SRFMSpikeWindowHist0Key;
extern NSString	*SRFMSpikeWindowHist1Key;
extern NSString	*SRFMSpikeWindow0HistKey;
extern NSString	*SRFMSpikeWindow1HistKey;
extern NSString	*SRFMSpikeWindow2HistKey;
extern NSString	*SRFMSpikeWindow3HistKey;
extern NSString	*SRFMSpikeWindow4HistKey;
extern NSString	*SRFMSpikeWindow5HistKey;
extern NSString	*SRFMSpikeWindow6HistKey;

@interface SRFMSpikeController:NSWindowController {

@private

	NSColor 		*highlightColor;
	NSColor			*histLineColor;
	NSColor			*histPlotColor;
	NSSize			baseMaxContentSize;

	long			hist0Index;
	long			hist1Index;
	long			histIndex0;
	long			histIndex1;
	long			histIndex2;
	long			histIndex3;
	long			histIndex4;
	long			histIndex5;
	long			histSpeedIndex;
	
	long			stimDurMS;
	unsigned long	trialStartTimeMS;
//	unsigned long	visualStimOnMS;
	unsigned long	preStimTimeMS;
	unsigned long	stimOnTimeMS;
	
	long			trialHist[kMaxBins];	
	double			spikeHistDir[kMaxPlots][kMaxSpikeTime];
	double			spikeHistSpeed[kMaxPlots][kMaxSpikeTime];
	double			spikeHistSF[kMaxPlots][kMaxSpikeTime];
	double			spikeHistTF[kMaxPlots][kMaxSpikeTime];
	double			spikeHistSRF[kMaxSRF][kMaxPlots][kMaxSpikeTime];

	long			countDir[kMaxPlots];
	long			countSpeed[kMaxPlots];
	long			countSF[kMaxPlots];
	long			countTF[kMaxPlots];
	long			countSRF[kMaxSRF][kMaxPlots];
	
	long			countHistDir[kMaxPlots];
	long			countHistSpeed[kMaxPlots];
	long			countHistSF[kMaxPlots];
	long			countHistTF[kMaxPlots];
	long			countHistSRF[kMaxSRF][kMaxPlots];

	double			firingRateDir[kMaxPlots];
	double			firingRateSpeed[kMaxPlots];
	double			firingRateSF[kMaxPlots];
	double			firingRateTF[kMaxPlots];
	double			firingRateSRF[kMaxSRF][kMaxPlots];
	
	double			firingRateDirSS[kMaxPlots];
	double			firingRateSpeedSS[kMaxPlots];
	double			firingRateSFSS[kMaxPlots];
	double			firingRateTFSS[kMaxPlots];
	double			firingRateSRFSS[kMaxSRF][kMaxPlots];
	
	SRFMStimParams	stimParams;
	long			taskType;	
	BOOL			validSpikes;


	NSMutableArray	*labelArrayDir;
	NSMutableArray	*labelArraySpeed;
	NSMutableArray	*labelArrayTF;
	NSMutableArray	*labelArraySF;
	NSMutableArray	*labelArraySRF;

	NSMutableArray	*spikeArrayDir;
	NSMutableArray	*spikeArraySpeed;
	NSMutableArray	*spikeArrayTF;
	NSMutableArray	*spikeArraySF;
	NSMutableArray	*spikeArraySRF[kMaxSRF];

    LLViewScale		*histScaling;
	LLViewScale		*plotScaling;
    LLHistView		*histArray[kMaxHists];

    IBOutlet		LLPlotView *dirPlot;
	IBOutlet		LLPlotView *speedPlot;
	IBOutlet		LLPlotView *tfPlot;
    IBOutlet		LLPlotView *sfPlot;
    IBOutlet		LLPlotView *srfPlot0;
    IBOutlet		LLPlotView *srfPlot1;
    IBOutlet		LLPlotView *srfPlot2;
	
	IBOutlet		LLHistView *histView0;
	IBOutlet		LLHistView *histView1;
	IBOutlet		LLHistView *histView2;
	IBOutlet		LLHistView *histView3;
	IBOutlet		LLHistView *histView4;
	IBOutlet		LLHistView *histView5;
	IBOutlet		LLHistView *speedHistView;

    IBOutlet		NSScrollView *scrollView;
    IBOutlet		NSPopUpButton *zoomButton;
	IBOutlet		NSPopUpButton *hist0Button;
	IBOutlet		NSPopUpButton *hist1Button;
	IBOutlet		NSPopUpButton *histButton0;
	IBOutlet		NSPopUpButton *histButton1;
	IBOutlet		NSPopUpButton *histButton2;
	IBOutlet		NSPopUpButton *histButton3;
	IBOutlet		NSPopUpButton *histButton4;
	IBOutlet		NSPopUpButton *histButton5;
	IBOutlet		NSPopUpButton *speedHistButton;	
}

- (IBAction) changeZoom:(id)sender;
- (IBAction) changeHist0:(id)sender;
- (IBAction) changeHist1:(id)sender;
- (IBAction) selectHist0:(id)sender;
- (IBAction) selectHist1:(id)sender;
- (IBAction) selectHist2:(id)sender;
- (IBAction) selectHist3:(id)sender;
- (IBAction) selectHist4:(id)sender;
- (IBAction) selectHist5:(id)sender;
- (IBAction) selectHist6:(id)sender;

- (void)changeStimDurMS;
- (void)doStimulusOffWithTime:(long)stimOffTimeMS;
- (void)positionZoomButton;
- (void)setScaleFactor:(double)factor;
- (void)makeLabels;

@end
