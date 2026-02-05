//
// LLHeatMapView.m
// Lablib
//
// Copyright 2012-2026. All rights reserved.
//

#import <Lablib/LLHeatMapView.h>
#import <Lablib/LLPlotAxes.h>
#import <Lablib/LLDistribution.h>
#import <Lablib/LLNormDist.h>
#import <Lablib/LLViewUtilities.h>

@implementation LLHeatMapView

- (void)dealloc {

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)drawRect:(NSRect)rect;
{
    long aziIndex, eleIndex, minN;
    float xAxisMin, xAxisMax, yAxisMin, yAxisMax, xOriginForPlot, yOriginForPlot, minValue, maxValue;
    float fraction, meanValue, redColor, greenColor, blueColor;
    NSRect b, cellRect;
    NSArray *elevationValues;
    LLNormDist *dist;
    
    if (self.plotXPoints == 0 && self.plotYPoints == 0) {     // uninitialized, don't do anything
        return;
    }

    // Clear and highlight the bounds

    b = self.bounds;
    [[NSColor whiteColor] set];
    [NSBezierPath fillRect:b];
    
// Set up the scaling for the plot.  We plot within a region of the view that leaves a fraction of the plotting
// space (kExtraSpaceFraction) empty on either side.  For drawing the plots, we need to set up a scaling that
// will put all the points (self.plotXPoints and self.plotYPoints) in that space
    
    xAxisMin = (self.xMinValue != self.xMaxValue) ? self.xMinValue : 0;
    xAxisMax = (self.xMinValue != self.xMaxValue) ? self.xMaxValue : MAX(self.plotXPoints - 1, 0);
    yAxisMin = (self.yMinValue != self.yMaxValue) ? self.yMinValue : [self.scale yMin];
    yAxisMax = (self.yMinValue != self.yMaxValue) ? self.yMaxValue : [self.scale yMax];
    [self.scale setXOrigin:-(self.plotXPoints) * kExtraSpaceFraction
                width:((self.plotXPoints) * (1 + 2 * kExtraSpaceFraction))];
        [self.scale setYOrigin:-(self.plotYPoints) * kExtraSpaceFraction
                    height:((self.plotYPoints) * (1 + 2 * kExtraSpaceFraction))];

// Plot heat map

    minN = LONG_MAX;
    minValue = FLT_MAX;
    maxValue = FLT_MIN;
    for (aziIndex = 0; aziIndex < self.plotXPoints; aziIndex++) {        // go through to find min and max
        elevationValues = self.plotValues[aziIndex];
        for (eleIndex = 0; eleIndex < self.plotYPoints; eleIndex++) {
            dist = elevationValues[eleIndex];
            minN = MIN(minN, [dist n]);
            if ([dist n] == 0) {
                continue;
            }
            meanValue = [dist mean];
            maxValue = MAX(maxValue, meanValue);
            minValue = MIN(minValue, meanValue);
        }
    }
    [[NSColor blackColor] set];
    cellRect = NSMakeRect(1.0, 1.0, [self.scale scaledXInc:1.025], [self.self.scale scaledYInc:1.025]);
    for (aziIndex = 0; aziIndex < self.plotXPoints; aziIndex++) {
        cellRect.origin.x = [self.scale scaledX:aziIndex] - 0.5;
        elevationValues = self.plotValues[aziIndex];
        for (eleIndex = 0; eleIndex < self.plotYPoints; eleIndex++) {
            cellRect.origin.y = [self.scale scaledY:eleIndex] - 0.5;
            dist = elevationValues[eleIndex];
            if ([dist n] == 0) {        // empty cells get marked with an X
                [[NSColor colorWithCalibratedRed:0.80 green:0.80 blue:0.80 alpha:1.0] set];
                [NSBezierPath strokeLineFromPoint:NSMakePoint(cellRect.origin.x, cellRect.origin.y)
                                        toPoint:NSMakePoint(cellRect.origin.x + cellRect.size.width,
                                        cellRect.origin.y + cellRect.size.height)];
                [NSBezierPath strokeLineFromPoint:NSMakePoint(cellRect.origin.x,
                                        cellRect.origin.y + cellRect.size.height)
                                        toPoint:NSMakePoint(cellRect.origin.x + cellRect.size.width,
                                        cellRect.origin.y)];
                continue;
            }
            meanValue = [dist mean];
            fraction = (maxValue == minValue) ? 0.5 : (meanValue - minValue) / (maxValue - minValue);
            redColor = (fraction > 0.4) ? 1.0 : fraction / 0.4;
            blueColor = (fraction < 0.8) ? 0.0 : ((fraction - 0.8) / 0.2);            
            greenColor = (fraction > 0.8) ? 1.0 : ((fraction < 0.4) ? 0.0 : (fraction - 0.4) / 0.4);
            [[NSColor colorWithCalibratedRed:redColor green:greenColor blue:blueColor alpha:1.0] set];
            [NSBezierPath fillRect:cellRect];
        }
    }

// Draw the axes

    [[NSColor blackColor] set];
    xOriginForPlot = -(self.plotXPoints) * kExtraSpaceFraction - 0.5;
    [self.scale setXOrigin:xOriginForPlot width:((self.plotXPoints) * (1 + 2 * kExtraSpaceFraction))];
    yOriginForPlot = -(self.plotYPoints) * kExtraSpaceFraction - 0.5;
    [self.scale setYOrigin:yOriginForPlot height:((self.plotYPoints) * (1 + 2 * kExtraSpaceFraction))];
    [LLPlotAxes drawXAxisWithScale:self.scale from:xAxisMin to:xAxisMax atY:yOriginForPlot tickSpacing:self.xTickSpacing
                  tickLabelSpacing:1 tickLabels:self.xTickLabels label:self.xAxisLabel];
    [LLPlotAxes drawYAxisWithScale:self.scale from:yAxisMin to:yAxisMax atX:xOriginForPlot tickSpacing:self.yTickSpacing
                  tickLabelSpacing:1 tickLabels:self.yTickLabels label:self.yAxisLabel];
        
// Draw the title

    [LLViewUtilities drawString:self.title 
        centerAndBottomAtPoint:NSMakePoint([self.scale scaledX:(xAxisMin + xAxisMax) / 2.0],
        self.bounds.size.height - textLineHeightPix) rotation:0.0 withAttributes:nil];
}

// Handler for change in y max or min on scaling

- (void) handleScaleChange:(NSNotification *)note {

    [self setNeedsDisplay:YES];
}

- (instancetype) initWithFrame:(NSRect)frame;
{
    if ( self = [super initWithFrame:frame]) {
        [self initializeWithScale:nil];
    }
    return self;
}

- (instancetype) initWithFrame:(NSRect)frame scaling:(LLViewScale *)plotScale;
{    
    if (self = [super initWithFrame:frame]) {
        [self initializeWithScale:plotScale];
    }
    return self;
}

- (void) initializeWithScale:(LLViewScale *)plotScale;
{
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];
        
    textLineHeightPix = [layoutManager defaultLineHeightForFont:[NSFont userFontOfSize:0]];
    if (plotScale == nil) {
        plotScale = [[LLViewScale alloc] init];
    }
    [self setScale:plotScale];
    defaultColors = [[LLPlotColors alloc] init];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handleScaleChange:)
            name:@"LLYScaleChanged" object:self.scale];
    self.xTickSpacing = self.yTickSpacing = 1.0;
    [self.scale setAutoAdjustYMin:NO];
    plotColors = [[NSMutableArray alloc] init];
    self.plotValues = [[NSMutableArray alloc] init];
    NSColor *highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    _xHighlightColor = _yHighlightColor = highlightColor;
}

// For a double click, enable all plots.  Otherwise, if more than one plot is active, make
// only the first plot active.  If only one is active, make the next active.

- (void)mouseDown:(NSEvent *)theEvent;
{
    // ??? Eventually we'll want this to toggle between min-max and zero-max plotting
    [self setNeedsDisplay:YES];
}

- (void)setScale:(LLViewScale *)newScale;
{
    float plotHeightPix, plotWidthPix;
    NSRect b;
    
    _scale = newScale;
    b = self.bounds;
    plotWidthPix = b.size.width - leftMarginPix - kRightMarginPix;
    plotHeightPix = b.size.height - bottomMarginPix - topMarginPix;
    [_scale setViewRectForScale:NSMakeRect(leftMarginPix, bottomMarginPix, plotWidthPix, plotHeightPix)];
}

- (void)setHighlightPlot:(BOOL)state {

    if (highlightPlot != state) {
        highlightPlot = state;
        [self setNeedsDisplay:YES];
    }
}

- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
{
    xHighlightRange.minValue = minValue;
    xHighlightRange.maxValue = maxValue;
    [self setNeedsDisplay:YES];
}

- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue;
{
    yHighlightRange.minValue = minValue;
    yHighlightRange.maxValue = maxValue;
    [self setNeedsDisplay:YES];
}

@end
