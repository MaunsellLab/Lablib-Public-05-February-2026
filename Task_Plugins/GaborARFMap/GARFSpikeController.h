//
// GARFSpikeController.h
// GaborARFMap
//
// Copyright 2006-2012. All rights reserved.
//

#import "GARF.h"
#import <Lablib/LLScrollZoomWindow.h>

#define kMaxSpikeMS				10000
#define	kLocations				3
#define kNumSpikeChannels       2

enum PlotTypes {kDirectionPlot = 0, kContrastPlot, kTFPlot, kSFPlot, kSigmaPlot,kToneIntensityPlot, kNumPlots};

@interface GARFSpikeController : LLScrollZoomWindow {

}

- (void)checkParams;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@property (retain) IBOutlet NSPopUpButton *spike0StimButton;
@property (retain) IBOutlet NSPopUpButton *spike1StimButton;
@property (retain) IBOutlet NSTextField *spike0Label;
@property (retain) IBOutlet NSTextField *spike1Label;

@end

