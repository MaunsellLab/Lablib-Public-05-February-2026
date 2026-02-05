//
// LLPlotView.m
// Lablib
//
// Copyright 2011-2026. All rights reserved.
//

#import <Lablib/LLPlotView.h>
#import <Lablib/LLPlotAxes.h>
#import <Lablib/LLDistribution.h>
#import <Lablib/LLViewUtilities.h>

#define kDefaultLineWidth 1.1
#define kHighlightPix       1
#define kLLMarginPix        2
#define kLabelExtraPix      15                        // Extra margin for x tick labels
#define kShadowPix          1
#define kXAxisExtraSpace    0.5
#define kExtraSpaceFraction 0.05

#define topMarginPix        (kHighlightPix + kLLMarginPix + textLineHeightPix)
#define leftMarginPix       (kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)
#define rightMarginPix     (kShadowPix + kHighlightPix + kLLMarginPix + kLabelExtraPix)
#define bottomMarginPix     (kShadowPix + kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)

@interface LLPlotView()
{
    NSMutableArray<NSColor *> *plotColors;
    NSMutableArray *plotValues;
    NSMutableArray<NSNumber *> *plotWidths;
    long tag;
}

@end

@implementation LLPlotView

- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color;
{
    [self addPlot:values plotColor:color plotWidth:kDefaultLineWidth];
}

- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color plotWidth:(float)lineWidth;
{
    if (color == nil) {
        color = [defaultColors nextColor];
    }
    [plotValues addObject:values];
    [plotColors addObject:color];
    [plotWidths addObject:[NSNumber numberWithFloat:lineWidth]];
    [enable addObject:@YES];
    self.numPoints = MAX(self.numPoints, [values count]);
}

- (void)addXHighlightXMin:(float)xMin xMax:(float)xMax;
{
    AxisHighlight theHighlight;
    
    theHighlight.minValue = xMin;
    theHighlight.maxValue = xMax;
    [self.xHighlights addObject:[NSValue valueWithBytes:&theHighlight objCType:@encode(AxisHighlight)]];
}

- (void)addYHighlightYMin:(float)yMin yMax:(float)yMax;
{
    AxisHighlight theHighlight;
    
    theHighlight.minValue = yMin;
    theHighlight.maxValue = yMax;
    [self.yHighlights addObject:[NSValue valueWithBytes:&theHighlight objCType:@encode(AxisHighlight)]];
}

- (void) dealloc;
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)drawRect:(NSRect)rect;
{
    if (self.hidden) {
        return;
    }
    
    // Clear and highlight the bounds
    NSRect b = self.bounds;
    [[NSColor whiteColor] set];
    [NSBezierPath fillRect:b];
    if (highlightPlot) {
        NSRect b1 = NSInsetRect(b, 0.5, 0.5);
        b1.origin.x = 0;
        b1.origin.y = 1;
        [[NSColor blackColor] set];
        [NSBezierPath strokeRect:b1];
        [NSBezierPath strokeLineFromPoint:NSMakePoint(b.size.width, b.size.height - 1)
                toPoint:NSMakePoint(b.size.width, 0)];
        [NSBezierPath strokeLineFromPoint:NSMakePoint(b.size.width, 0)
                toPoint:NSMakePoint(1, 0)];
    }
    
    // Set up the scaling for the plot. We plot within a region of the view that leaves a fraction of the plotting
    // space (kExtraSpaceFraction) empty on either side. For drawing the plots, we need to set up a scaling that
    // will put all the points (_plotPoints) in that space
    float xAxisMin = (useXDisplayValues) ? self.xMinDisplayValue : 0;
    float xAxisMax = (useXDisplayValues) ? self.xMaxDisplayValue : MAX(self.numPoints - 1, 0);
    float yAxisMin = (useYDisplayValues) ? self.yMinDisplayValue : [self.scale yMin];
    float yAxisMax = (useYDisplayValues) ? self.yMaxDisplayValue : [self.scale yMax];
    float plotWidth = xAxisMax - xAxisMin;
    [self.scale setXOrigin:-kXAxisExtraSpace width:self.numPoints - 1 + 2 * kXAxisExtraSpace];
    if (self.numPoints <= 1) {
        [self.scale setXOrigin:(xAxisMin - 0.5) width:1.0];
    }
    else {
        [self.scale setXOrigin:-(self.numPoints - 1) * kExtraSpaceFraction
            width:((self.numPoints - 1) * (1 + 2 * kExtraSpaceFraction))];
    }
    
    // Draw any highlighted regions on the x or y axes
    if (self.numPoints > 1) {
        for (NSValue *value in self.xHighlights) {
            AxisHighlight hLight;
            [value getValue:&hLight];
            [self highlightXMin:[self.scale scaledX:hLight.minValue] yMin:[self.scale scaledY:yAxisMin]
                           xInc:[self.scale scaledXInc:hLight.maxValue - hLight.minValue]
                           yInc:self.bounds.size.height - bottomMarginPix - topMarginPix];
        }
        for (NSValue *value in self.yHighlights) {
            AxisHighlight hLight;
            [value getValue:&hLight];
            float xDrawMin = (xAxisMin < xAxisMax) ? xAxisMin : [self.scale xMin] + 0.25 * [self.scale width];
            float xDrawMax = (xAxisMin < xAxisMax) ? self.numPoints - 1 : [self.scale xMax] - 0.25 * [self.scale width];
            [self highlightYMin:[self.scale scaledY:MAX(hLight.minValue, [self.scale yMin])]
                    xMin:[self.scale scaledX:xDrawMin]
                    xInc:[self.scale scaledXInc:(xDrawMax - xDrawMin)]
                    yInc:[self.scale scaledYInc:MIN((hLight.maxValue - hLight.minValue), self.scale.height)]];
        }
    }
    
    // Draw the individual highlight region
    if ((xHighlight.minValue != xHighlight.maxValue) && (self.numPoints > 1)) {
        if (self.xHighlightColor != nil) {
            [self.xHighlightColor set];
        }
        else {
            [[NSColor lightGrayColor] set];
        }
        [NSBezierPath fillRect:NSMakeRect([self.scale scaledX:xHighlight.minValue],
            [self.scale scaledY:yAxisMin],
            [self.scale scaledXInc:(xHighlight.maxValue - xHighlight.minValue)],
            self.bounds.size.height - bottomMarginPix - topMarginPix)];
    }
    if (yHighlight.minValue != yHighlight.maxValue) {
        if (self.yHighlightColor != nil) {
            [self.yHighlightColor set];
        }
        else {
            [[NSColor lightGrayColor] set];
        }
        float xDrawMin = (xAxisMin < xAxisMax) ? xAxisMin : [self.scale xMin] + 0.25 * [self.scale width];
        float xDrawMax = (xAxisMin < xAxisMax) ? self.numPoints - 1 : [self.scale xMax] - 0.25 * [self.scale width];
        [NSBezierPath fillRect:NSMakeRect([self.scale scaledX:xDrawMin],
                [self.scale scaledY:MAX(yHighlight.minValue, [self.scale yMin])],
                [self.scale scaledXInc:(xDrawMax - xDrawMin)],
                [self.scale scaledYInc:MIN((yHighlight.maxValue - yHighlight.minValue), self.scale.height)])];
    }
    
    // Plot the lines and the error bars
    float maxY = -FLT_MAX;
    float minY = FLT_MAX;
    NSBezierPath *dataPath = [[NSBezierPath alloc] init];
    // With OS 15 or so, plot lines starting randomly appearing as too thin. Setting the lineWidth to incrementally
    // greater than 1.0 seemed to stabilize the width at a good value.
    dataPath.lineWidth = 1.1;
    for (long plot = 0; plot < plotValues.count; plot++) {        // For each of the lines to plot
        dataPath.lineWidth = [plotWidths[plot] floatValue];
    
//        NSLog(@"LLPlotView:drawRect: %@, plot %ld, plotValues.count %ld, plotWidth: %.1f",
//          self.name, plot, plotValues.count, [plotWidths[plot] floatValue]);

        BOOL enabled = [enable[plot] boolValue];
        NSArray *values = plotValues[plot];
        [plotColors[plot] set];
        BOOL noPointsPlotted = YES;
        for (long index = 0; index < self.numPoints && index < values.count; index++) {
            id<LLDistribution>dataPoint = values[index];
            if ([dataPoint n] == 0) {
                continue;
            }
            double mean = [dataPoint mean];
            if (isinf(mean) || isnan(mean)) {
                continue;
            }
            minY = MIN(minY, mean);
            maxY = MAX(maxY, mean);
            if (noPointsPlotted || self.noLines) {
                [dataPath moveToPoint:[self.scale scaledPoint:NSMakePoint(index, mean)]];
                noPointsPlotted = NO;
            }
            else {
                [dataPath lineToPoint:[self.scale scaledPoint:NSMakePoint(index, mean)]];
            }
            if (!self.noErrorBars) {
                double upperError = [dataPoint upperError];
                double lowerError = [dataPoint lowerError];
                if (isfinite(upperError)) {
                    [dataPath moveToPoint:[self.scale scaledPoint:NSMakePoint(index, upperError)]];
                    maxY = MAX(maxY, upperError);
                }
                if (isfinite(lowerError)) {
                    [dataPath lineToPoint:[self.scale scaledPoint:NSMakePoint(index, lowerError)]];
                    minY = MIN(minY, lowerError);
                }
                [dataPath moveToPoint:[self.scale scaledPoint:NSMakePoint(index, mean)]];
            }
            if (enabled && !self.noMarkers) {
                [LLViewUtilities fillCircleAtScaledX:index scaledY:mean withScale:self.scale radiusPix:3];
            }
        }
        if (!noPointsPlotted) {
            if (enabled) {            // do the rest for maxBin
                [dataPath stroke];
            }
            [dataPath removeAllPoints];
        }
    }
    
    // Draw the axes
    float xOriginForPlot;
    [[NSColor blackColor] set];
    if (plotWidth == 0) {
        xOriginForPlot = xAxisMin - 0.5;
        [self.scale setXOrigin:xOriginForPlot width:1.0];
    }
    else {
        xOriginForPlot = xAxisMin - plotWidth * kExtraSpaceFraction;
        [self.scale setXOrigin:xOriginForPlot
            width:(plotWidth * (1 + 2 * kExtraSpaceFraction))];
    }
    [LLPlotAxes drawXAxisWithScale:self.scale from:xAxisMin to:xAxisMax atY:yAxisMin tickSpacing:self.xAxisTickSpacing
                  tickLabelSpacing:1 tickLabels:xTickLabels label:self.xAxisLabel];
    [LLPlotAxes drawYAxisWithScale:self.scale from:yAxisMin to:yAxisMax
        atX:xOriginForPlot tickSpacing:kMaxMinTicks tickLabelSpacing:2  
        tickLabels:yTickLabels label:self.yAxisLabel];
        
    // Draw the title
    [LLViewUtilities drawString:self.title 
        centerAndBottomAtPoint:NSMakePoint([self.scale scaledX:(xAxisMin + xAxisMax) / 2.0],
        self.bounds.size.height - textLineHeightPix) rotation:0.0 withAttributes:nil];

    // Announce our maximum value.
    if (((minY != FLT_MAX) || (maxY != -FLT_MAX)) && (isfinite(minY) && isfinite(maxY))) {
        if ([self.scale autoAdjustYMin:minY yMax:maxY object:self]) {
            self.needsDisplay = YES;
        }
    }
}

- (void)disableAll;
{
    for (long index = 0; index < enable.count; index++) {
        enable[index] = @NO;
    }
    [self setNeedsDisplayOnMainThread:YES];
}

- (void)enableAll;
{
    for (long index = 0; index < enable.count; index++) {
        enable[index] = @YES;
    }
    [self setNeedsDisplayOnMainThread:YES];
}

// Handler for change in y max or min on scaling. We should only receive notifications from our LLViewScale, and
// only of type LLYScaleChanged
- (void)handleScaleChange:(NSNotification *)note;
{
    if (note.object == self.scale) {
        [self setNeedsDisplayOnMainThread:YES];
    }
}

- (void)highlightXMin:(float)xMin yMin:(float)yMin xInc:(float)xInc yInc:(float)yInc;
{
    if (self.xHighlightColor != nil) {
        [self.xHighlightColor set];
    }
    else {
        [[NSColor lightGrayColor] set];
    }
    [NSBezierPath fillRect:NSMakeRect(xMin, yMin, xInc, yInc)];
}

- (void)highlightYMin:(float)yMin xMin:(float)xMin xInc:(float)xInc yInc:(float)yInc;
{
    if (self.yHighlightColor != nil) {
        [self.yHighlightColor set];
    }
    else {
        [[NSColor lightGrayColor] set];
    }
    [NSBezierPath fillRect:NSMakeRect(xMin, yMin, xInc, yInc)];
}

- (instancetype)initWithFrame:(NSRect)frame;
{
    if (self = [super initWithFrame:frame]) {
        [self initializeWithScale:nil];
    }
    return self;
}

- (instancetype)initWithFrame:(NSRect)frame scaling:(LLViewScale *)plotScale;
{    
    if (self = [super initWithFrame:frame]) {
        [self initializeWithScale:plotScale];
    }
    return self;
}

- (void)initializeWithScale:(LLViewScale *)plotScale;
{
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];
        
    textLineHeightPix = [layoutManager defaultLineHeightForFont:[NSFont userFontOfSize:0]];
    if (plotScale == nil) {
        plotScale = [[LLViewScale alloc] init];
    }
    [self setScale:plotScale];
    defaultColors = [[LLPlotColors alloc] init];
    _xAxisTickSpacing = 1.0;
    [self.scale setAutoAdjustYMin:NO];
    _yAxisTickSpacing = kMaxMinTicks;
    plotColors = [[NSMutableArray alloc] init];
    plotValues = [[NSMutableArray alloc] init];
    plotWidths = [[NSMutableArray alloc] init];
    enable = [[NSMutableArray alloc] init];
    NSColor *highlightColor = [NSColor colorWithDeviceRed:0.85 green:0.85 blue:0.85 alpha:1.0];
    _name = nil;
    _xHighlightColor = _yHighlightColor = highlightColor;
    _xHighlights = [[NSMutableArray alloc] init];
    _yHighlights = [[NSMutableArray alloc] init];
}

// For a double click, enable all plots.  Otherwise, if more than one plot is active, make
// only the first plot active.  If only one is active, make the next active.

- (void)mouseDown:(NSEvent *)theEvent;
{
    long index, numEnabled, firstIndex;
    
    if (enable.count < 2) {
        return;
    }
    if (theEvent.clickCount > 1) {
        [self enableAll];
    }
    else {
        for (index = numEnabled = 0, firstIndex = -1; index < enable.count; index++) {
            if ([enable[index] boolValue]) {
                firstIndex = (firstIndex < 0) ? index : firstIndex;
                if (++numEnabled > 1) {
                    break;
                }
            }
        }
        [self disableAll];
        if (numEnabled > 1) {
            enable[0] = @YES;
        }
        else {
            enable[((firstIndex + 1) % enable.count)] = @YES;
        }
    }
    [self setNeedsDisplayOnMainThread:YES];
}

// Remove all plots from the current LLPlotView to allow new ones to replace them
- (void)removeAllPlots;
{
    [plotValues removeAllObjects];
    [plotColors removeAllObjects];
    [plotWidths removeAllObjects];
    [enable removeAllObjects];
}

- (void)setColor:(NSColor *)newColor forPlot:(long)plotIndex;
{
    if (plotIndex < plotColors.count) {
        plotColors[plotIndex] = newColor;
    }
}
    
- (void)setScale:(LLViewScale *)newScale;
{
    _scale = newScale;
    NSRect b = self.bounds;
    float plotWidthPix = b.size.width - leftMarginPix - rightMarginPix;
    float plotHeightPix = b.size.height - bottomMarginPix - topMarginPix;
    [_scale setViewRectForScale:NSMakeRect(leftMarginPix, bottomMarginPix,
                    plotWidthPix, plotHeightPix)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handleScaleChange:)
                                                 name:@"LLYScaleChanged" object:_scale];
}

- (void)setHighlightPlot:(BOOL)state {

    if (highlightPlot != state) {
        highlightPlot = state;
        [self setNeedsDisplayOnMainThread:YES];
    }
}

- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
{
    xHighlight.minValue = minValue;
    xHighlight.maxValue = maxValue;
    [self setNeedsDisplayOnMainThread:YES];
}

- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue {

    yHighlight.minValue = minValue;
    yHighlight.maxValue = maxValue;
    [self setNeedsDisplayOnMainThread:YES];
}

- (void)setNeedsDisplayOnMainThread:(BOOL)state;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        self.needsDisplay = state;
    });
}

- (void)setTag:(long)newTag;
{
    tag = newTag;
}

- (void) setXAxisTickLabels:(NSArray *)newArray;
{
    xTickLabels = newArray;
}

// Define the values that will be put onto the axis tick marks. The plot will always be plotted over its full range,
// this affects only what appears as labels on the axis.
- (void)setXMin:(float)xMin xMax:(float)xMax;
{
    _xMaxDisplayValue = xMax;
    _xMinDisplayValue = xMin;
    useXDisplayValues = YES;
}

- (void)setYAxisTickLabels:(NSArray *)newArray;
{
    yTickLabels = newArray;
}

- (void) setYMin:(float)yMin yMax:(float)yMax;
{
    _yMaxDisplayValue = yMax;
    _yMinDisplayValue = yMin;
    useYDisplayValues = YES;
}

@end
