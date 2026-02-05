//
// LLXTStimPlot.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLXTPlot.h>

@interface LLXTStimPlot : NSObject <LLXTPlot> {

@protected
    float			durationS;
}

@property (retain) NSMutableArray *colors;
@property (retain) NSMutableArray *times;
@property (retain) LLViewScale *scale;
@property (retain) NSLock *stimLock;

- (void)addStim:(NSColor *)name time:(NSNumber *)time;
- (void)clear;
- (void)draw;

@end
