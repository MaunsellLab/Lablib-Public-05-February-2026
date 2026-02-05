//
//  GRFSpikeController.h
//  GaborRFMap
//
//  Copyright (c) 2006-2012. All rights reserved.
//

#import "GRF.h"
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxSpikeMS				10000
#define	kLocations				3
#define kNumSpikeChannels       2

enum PlotTypes {kDirectionPlot = 0, kContrastPlot, kTFPlot, kSFPlot, kSigmaPlot, kNumPlots};

@interface GRFSpikeController : LLScrollZoomWindow {

}

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end

