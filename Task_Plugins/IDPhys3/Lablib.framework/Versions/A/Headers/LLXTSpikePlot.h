//
//  LLXTSpikePlot.h
//  Lablib
//
//  Created by John Maunsell on Thu May 22 2003.
//  Copyright 2003-2023. All rights reserved.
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
