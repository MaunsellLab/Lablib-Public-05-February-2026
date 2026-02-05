//
// LLEOTHistoryView.m
//
// Copyright 2004-2026. All rights reserved.
//

#import <Lablib/LLEOTHistoryView.h>

@interface LLEOTHistoryView()

@property long numEOTs;

@end

@implementation LLEOTHistoryView

- (void)addEOT:(short)eotCode;
{
    eotCode = MAX(0, MIN(kLLMaxEOTColors, eotCode));
    if (_numEOTs < _bins) {
        EOTHistory[_numEOTs++] = eotCode;
    }
    else {
        for (long index = 0; index < _bins - 1; index++) {
            EOTHistory[index] = EOTHistory[index + 1];
        }
        EOTHistory[_bins - 1] = eotCode;
    }
    self.needsDisplay = YES;
}

- (void)drawRect:(NSRect)rect {

    NSRect r = self.bounds;
    NSEraseRect(r);
    if (_numEOTs > 0) {
        CGFloat binWidth = r.size.width / _bins;
        CGFloat binOffset = r.origin.x + (_bins - _numEOTs) * binWidth;
        for (long index = 0; index < _numEOTs; index++) {
            [_colorOrder[EOTHistory[index]] set];
            [NSBezierPath fillRect:NSMakeRect(binOffset, r.origin.y, binWidth * 1.05, r.size.height)];
            binOffset += binWidth;
        }
        [[NSColor blackColor] set];
        [NSBezierPath setDefaultLineWidth:0.25];
        [NSBezierPath strokeRect:r];
    }
}

- (instancetype)initWithFrame:(NSRect)frame;
{
    if ((self = [super initWithFrame:frame]) != nil) {
        [self setBins:50];
        _colorOrder = [LLStandardDataEvents standardEOTColorOrder];
   }
    return self;
}

- (void)reset;
{
    _numEOTs = 0;
}

- (void)setBins:(long)newBins;
{
    _bins = MIN(newBins, kLLEOTHistMaxBins);
    _numEOTs = MIN(_bins, _numEOTs);
}

@end

