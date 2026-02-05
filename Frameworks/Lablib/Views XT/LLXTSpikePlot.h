//
// LLXTSpikePlot.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLXTPlot.h>

@interface LLXTSpikePlot : NSObject <LLXTPlot> {

@protected
    float			durationS;
    LLViewScale		*scale;
	NSLock			*spikeLock;
    NSMutableArray	*spikeTimes;
}

- (void)addSpike:(NSNumber *)time;
- (void)clear;
- (void)draw;

@end
