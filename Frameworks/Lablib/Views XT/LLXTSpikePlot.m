//
// LLXTSpikePlot.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLXTSpikePlot.h>
#import <Lablib/LLViewUtilities.h>

@implementation LLXTSpikePlot

- (void)addSpike:(NSNumber *)time;
{
    [spikeLock lock];
    [spikeTimes addObject:time];
    [spikeLock unlock];
}

- (void)draw;
{
    long time;
    unsigned long index, limitTimeMS;
    
    [[NSColor blueColor] set];
    [spikeLock lock];
    
// Remove any expired spikes

    limitTimeMS = [spikeTimes.lastObject longValue] - durationS * 1000.0;
    for (index = 0; index < spikeTimes.count; index++) {
        if ([spikeTimes[index] longValue] >= limitTimeMS) {
            break;
        }
    }
    if (index > 0) {
        [spikeTimes removeObjectsInRange:NSMakeRange(0, index)];
    }

// Draw the spikes

    for (index = 0; index < spikeTimes.count; index++) {
        time = [scale scaledY:[spikeTimes[index] longValue]];
        [NSBezierPath strokeLineFromPoint:NSMakePoint([scale scaledX:0.0], time)
                toPoint:NSMakePoint([scale scaledX:1.0], time)];
   }
   [spikeLock unlock];
}

- (void)clear {

    [spikeLock lock];
    [spikeTimes removeAllObjects];
    [spikeLock unlock];
}

- (instancetype)init {

    if ((self = [super init]) != nil) {
        spikeTimes = [[NSMutableArray alloc] init];
        spikeLock = [[NSLock alloc] init];
    }
    return self;
}

- (void)setDurationS:(NSNumber *)durS {

    durationS = durS.floatValue;
}

- (void)setScale:(LLViewScale *)scaling {

    scale = scaling;
}

@end
