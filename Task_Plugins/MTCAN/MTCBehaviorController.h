//
//  MTCBehaviorController.h
//  MTCAN
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTC.h"
#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxRT				1000
#define kNumDPrimes          (kNumLocations + 1)
typedef NS_ENUM (unsigned short, ValidTypes) {kValid = 0, kInValid, kValidTypes};

@interface MTCBehaviorController : LLScrollZoomWindow {

@private
    NSMutableArray  *c[kValidTypes];                        // an array of LLPointDist
    long            crCount[kValidTypes][kNumDPrimes];      // count of correct rejections
	NSView			*documentView;
    LLPlotView      *dPrimePlot;
    NSMutableArray  *dPrimes[kValidTypes];                  // an array of LLPointDist
    NSMutableArray  *faByLoc[kValidTypes];                  // an array of LLBinomDist
    long            faCount[kValidTypes][kNumDPrimes];      // count of false alarms
    long            hitCount[kValidTypes][kNumDPrimes];     // count of hits
    LLHistView		*hist[kStimPerLocation];
    LLViewScale		*histScaling;
    long			histHighlightIndex;
    NSMutableArray	*labelArray;
//	BlockStatus		lastBlockStatus;
	long			lastMaxTargetTimeMS;
	long			lastMinTargetTimeMS;
	long			maxTargetTimeMS;
	long			minTargetTimeMS;
    long            missCount[kValidTypes][kNumDPrimes];    // count of misses
    long            numReact;
    NSMutableArray  *perfByLoc[kValidTypes];                // an array of LLBinomDist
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
