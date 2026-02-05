//
//  MTNBehaviorController.h
//  MTNAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTN.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxRT				1000
#define kNumDPrimes         1

@interface MTNBehaviorController : LLScrollZoomWindow {

@private
    NSMutableArray  *c;                                     // an array of LLPointDist
    long            crCount;                                // count of correct rejections
	NSView			*documentView;
    LLPlotView      *dPrimePlot;
    NSMutableArray  *dPrimes;                               // an array of LLPointDist
    NSMutableArray  *faByLoc;                               // an array of LLBinomDist
    long            faCount;                                // count of false alarms
    long            hitCount;                               // count of hits
//    LLHistView		*hist[kStimPerLocation];
//    LLViewScale		*histScaling;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			maxTargetTimeMS;
	long			minTargetTimeMS;
    long            missCount;                              // count of misses
    long            numReact;
    NSMutableArray  *perfByLoc;                             // an array of LLBinomDist
    NSMutableArray	*performanceByTime[kNumEOTDisplayed];   // an array of LLBinomDist
    LLPlotView      *perfPlot;
    LLPlotView      *perfTimePlot;
    LLPlotView		*reactPlot;
    NSMutableArray	*reactTimes;						    // an array of LLNormDist
	long			reactTimeMS;
    long			responseTimeMS;
    double			rtDist[kMaxRT];
    LLHistView      *rtHist;
    StimDesc        stimDesc;
	long            stimStartTimeMS;
	long            targetOnTimeMS;
    NSMutableArray	*timeLabelArray;
    NSMutableArray	*xAxisLabelArray;
}

- (void)changeResponseTimeMS;
- (void)checkTimeParams;
- (void)makeTimeLabels;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
