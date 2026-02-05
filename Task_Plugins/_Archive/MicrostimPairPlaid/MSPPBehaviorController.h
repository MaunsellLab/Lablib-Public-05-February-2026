//
//  MSPPBehaviorView.h
//  MicrostimPair
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#include "MSPP.h"
#include "MSPPStateSystem.h"

#define kEOTs				(kEOTIgnored + 1)				// Plot EOT types up to ignored
#define kMaxRT				1000

@interface MSPPBehaviorController : LLScrollZoomWindow {

	NSView			*documentView;
    LLPlotView		*intervalCorrectPlot;
	NSMutableArray  *intervalOneCorrect;				// an array of LLBinomDist
	NSMutableArray  *intervalOnePC;						// an array of LLBinomDist
	NSMutableArray  *intervalTwoCorrect;				// an array of LLBinomDist
    NSColor 		*highlightColor;
	StimParams		lastStimParams[kStimTypes][kMaxStim];
	long			lastStimType;
    NSMutableArray	*performance[kEOTs];				// an array of LLBinomDist
	NSMutableArray	*pointPlotAxisLabels[kMaxLevels * kMaxLevels];
  	NSMutableArray	*point0Performance[kMaxLevels * kMaxLevels];
  	NSMutableArray	*point1Performance[kMaxLevels * kMaxLevels];
  	NSMutableArray	*pointPairPerformance[kMaxLevels * kMaxLevels];
  	NSMutableArray	*pointProbPredict[kMaxLevels * kMaxLevels];
	LLPlotView		*pointPlots[kMaxLevels * kMaxLevels];
    NSColor 		*stim0Color;
	NSTextField		*stim0Label;
	NSMutableArray	*stim0Performance;
    NSMutableArray	*stim0XAxisArray;
    LLPlotView		*stim0Plot;
    NSColor 		*stim1Color;
	NSTextField		*stim1Label;
	NSMutableArray	*stim1Performance;
    NSMutableArray	*stim1XAxisArray;
    LLPlotView		*stim1Plot;
    NSColor 		*stimPairedColor;
	NSMutableArray	*stimPairedPerformance;
    LLPlotView		*stimPairedPlot;
    NSMutableArray	*stimPairedLabelArray;
    NSMutableArray	*stimPairedXAxisArray;
	StimParams		stimParams[kStimTypes][kMaxStim];
	long			stimType;
    double			targetsOnTimeMS;
	TrialDesc		trial;
}

- (void)checkParams;
- (LLPlotView *)initPlotInPosition:(long)index dataArray:(NSMutableArray **)dataArray forAllEOTs:(BOOL)allEOTs;
- (LLPlotView *)initPointPlot:(long)index;
- (void)makeLabels;
- (void)makeLabels:(StimParams)params axisArray:(NSMutableArray *)axisLabels;
//- (void)makeLabels:(StimParams)stimParams array:(NSMutableArray *)labelArray axisArray:(NSMutableArray *)axisLabels;
- (NSTextField *)makeTextLabel:(NSString *)contents;
- (void)positionPlots;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
- (NSString *)stringForStim:(long)stimIndex level:(long)levelIndex;
- (void)targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
