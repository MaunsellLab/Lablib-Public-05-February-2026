//
// LPlotLColors.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLPlotColors.h>

static float colorValues[][kGuns] = {
    {0.0, 0.0, 1.0},        // blue
    {0.0, 0.7, 0.0},        // green
    {0.9, 0.0, 0.0},        // red
    {0.7, 0.0, 0.7},        // purple
    {0.6, 0.4, 0.2},        // brown
    {0.0, 0.0, 0.0},        // black
    {0.5, 0.5, 0.5},        // gray
    {1.0, 0.5, 0.0},        // orange
};

@implementation LLPlotColors

-(NSColor *)colorWithIndex:(long)index;
{
    return colors[index];
}

-(instancetype) init {

    if ((self = [super init]) != nil) {
        [self initColorsWithAlpha:1.0];
    }
    return self;
}

-(instancetype)initWithAlpha:(float)alpha {

    if ((self = [super init]) != nil) {
        [self initColorsWithAlpha:alpha];
    }
    return self;
}

-(void)initColorsWithAlpha:(float)alpha {

    long c;
    NSColor *theColor;

    colors = [[NSMutableArray alloc] init];
    for (c = 0; c < sizeof(colorValues) / (sizeof(float) * kGuns); c++) {
        theColor = [NSColor colorWithDeviceRed:colorValues[c][0] green:colorValues[c][1] 
                        blue:colorValues[c][2] alpha:alpha];
        [colors addObject:theColor];
    }
    [self setNextColorIndex:0];
}

-(NSColor *)nextColor;
{
    NSColor *theColor = colors[nextColorIndex];
    nextColorIndex = (nextColorIndex + 1) % colors.count;
    return theColor;
}

-(void) setNextColorIndex:(long)index {

    nextColorIndex = index;
}

@end
