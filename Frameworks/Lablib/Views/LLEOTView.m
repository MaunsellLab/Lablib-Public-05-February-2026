//
// LLEOTView.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLEOTView.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLPlotColors.h>

@implementation LLEOTView

- (instancetype)initWithFrame:(NSRect)frame {

    if ((self = [super initWithFrame:frame]) != nil) {
        _eotTypes = kEOTTypes;
        _colorOrder = [LLStandardDataEvents standardEOTColorOrder];
    }
    return self;
}

- (void)drawRect:(NSRect)rect;
{
    CGFloat subtotal, numEOTs;

    NSRect r = self.bounds;
    NSEraseRect(r);
    if (_eotData == NULL) {
        return;
    }
    for (long index = numEOTs = 0; index < _eotTypes; index++) {
        numEOTs += _eotData[index];
    }
    if (numEOTs > 0) {
        for (long index = subtotal = 0; index < _eotTypes; index++) {
            [self.colorOrder[index] set];
            [NSBezierPath fillRect:NSMakeRect(r.origin.x, r.origin.y + r.size.height * (subtotal / numEOTs),
                r.size.width, r.size.height * _eotData[index] / numEOTs)];
            subtotal += _eotData[index];
        }
        [[NSColor blackColor] set];
        [NSBezierPath setDefaultLineWidth:0.25];
        [NSBezierPath strokeRect:r];
    }
}

@end
