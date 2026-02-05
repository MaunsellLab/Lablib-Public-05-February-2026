//
// LLXTStimPlot.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//
// Creates the panel showing stimuli in the XT trial plot
//

#import <Lablib/LLXTStimPlot.h>
#import <Lablib/LLViewUtilities.h>

@implementation LLXTStimPlot

- (void)addStim:(NSColor *)theColor time:(NSNumber *)theTime;
{
    [self.stimLock lock];
    [self.colors addObject:theColor];
    [self.times addObject:theTime];
    [self.stimLock unlock];
}

- (void)clear {
    [self.stimLock lock];
    [self.colors removeAllObjects];
    [self.times removeAllObjects];
    [self.stimLock unlock];
}

- (void)draw {

    long index, limitTimeMS;
    float lastYPix, yHeightPix;
    NSRect r;
    NSColor *theColor;
    
    [self.stimLock lock];

// Clear out expired times, but always leave two expired values,
// to give the color to start with at the time limit.

    limitTimeMS = [self.times.lastObject longValue] - (durationS + 1) * 1000.0;
    for (index = 0; index < self.times.count; index++) {
        if ([self.times[index] longValue] >= limitTimeMS) {
            break;
        }
    }
    if (index > 2) {
        [self.colors removeObjectsInRange:NSMakeRange(0, index - 1)];
        [self.times removeObjectsInRange:NSMakeRange(0, index - 1)];
    }

// Draw the stimuli

    r = [self.scale viewRect];
    if (self.times.count > 0) {
        theColor = self.colors[0];
        [theColor set];
        lastYPix = MAX(r.origin.y, [self.scale scaledY:[self.times[0] longValue]]);
        for (index = 1; index < self.times.count; index++) {
            yHeightPix = [self.scale scaledY:[self.times[index] longValue]] - lastYPix;
            [NSBezierPath fillRect:NSMakeRect(r.origin.x, lastYPix, r.size.width, yHeightPix)];
            lastYPix = lastYPix + yHeightPix;
            theColor = self.colors[index];
            [theColor set];
        }
        [NSBezierPath fillRect:NSMakeRect(r.origin.x, lastYPix, r.size.width, r.origin.y + r.size.height - lastYPix)];
    }
    [[NSColor lightGrayColor] set];
    [NSBezierPath strokeLineFromPoint:NSMakePoint(r.origin.x, r.origin.y)
            toPoint:NSMakePoint(r.origin.x, r.origin.y + r.size.height)];
    [NSBezierPath strokeLineFromPoint:NSMakePoint(r.origin.x + r.size.width, r.origin.y)
            toPoint:NSMakePoint(r.origin.x + r.size.width, r.origin.y + r.size.height)];
    [self.stimLock unlock];
}

- (instancetype)init  {

    if ((self = [super init]) != nil) {
        _colors = [[NSMutableArray alloc] init];
        _times = [[NSMutableArray alloc] init];
        _stimLock = [[NSLock alloc] init];
    }
    return self;
}

- (void)setDurationS:(NSNumber *)durS {

    durationS = durS.floatValue;
}

@end
