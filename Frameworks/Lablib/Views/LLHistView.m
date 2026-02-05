//
// LLHistView.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLHistView.h>
#import <Lablib/LLPlotAxes.h>
#import <Lablib/LLViewUtilities.h>
#import <Lablib/LLSystemUtil.h>

@interface LLHistView()

@property (retain) NSMutableArray   *marks;
@property (retain) NSMutableArray   *marksColors;

@end

@implementation LLHistView
{
}

- (void)clearAllFills;
{
    [_marks removeAllObjects];
    [_marksColors removeAllObjects];
}

- (void) dealloc;
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)drawRect:(NSRect)rect;
{
    if (hidden) {                 // do nothing if the histogram is not on scren
        return;
    }
    float xAxisMin = (useXDisplayValues) ? xMinDisplayValue : 0;
    float xAxisMax = (useXDisplayValues) ? xMaxDisplayValue : self.dataLength;
    float yAxisMin = (useYDisplayValues) ? yMinDisplayValue : 0;
    float yAxisMax = (useYDisplayValues) ? yMaxDisplayValue : [scale yMax];
    if (xAxisMax == xAxisMin) {
        xAxisMax = xAxisMin + 0.001;
    }
    if (yAxisMax == yAxisMin) {
        yAxisMax = yAxisMin + 0.001;
    }
    
    // Clear and highlight the bounds
    NSRect b = self.bounds;
    [[NSColor whiteColor] set];
    [NSBezierPath fillRect:b];
    if (highlight) {
        NSRect b1 = NSInsetRect(b, 2, 2);
        [[NSColor blackColor] set];
        [NSBezierPath strokeRect:b1];
        [NSBezierPath strokeLineFromPoint:NSMakePoint(b.size.width - 2, b.size.height - 2)
                                  toPoint:NSMakePoint(b.size.width - 2, 2)];
        [NSBezierPath strokeLineFromPoint:NSMakePoint(b.size.width - 2, 2) toPoint:NSMakePoint(2, 2)];
    }
    // Draw any marked regions
    [scale setXOrigin:xAxisMin width:xAxisMax - xAxisMin];
    for (long index = 0; index < _marks.count; index++) {
        XHistAxisMark mark;
        [_marks[index] getValue:&mark];
        float yOriginPix = [scale scaledY:0] + ((mark.yPix < 0) ? mark.yPix : 0);
        [((NSColor *)_marksColors[index]) set];
        [NSBezierPath fillRect:NSMakeRect([scale scaledX:MAX(mark.xMin, xAxisMin)], yOriginPix,
                                          [scale scaledXInc:MIN((mark.xMax - mark.xMin), xAxisMax)], labs(mark.yPix))];
    }
    // Draw the histogram(s)
    [scale setXOrigin:0 width:self.plotBins];
    NSBezierPath *dataPath = [[NSBezierPath alloc] init];
    long maxCount = 0;
    long count = 0;
    maxBin = 0;
    for (long hist = 0; hist < dataArray.count; hist++) {
        [dataPath moveToPoint:[scale scaledPoint:NSMakePoint(0, 0)]];
        long bin = 0;
        float binSum = 0.0;
        double *pData = [dataArray[hist] pointerValue];
        double yUnit = [yUnitArray[hist] doubleValue];
        for (long index = 0; index < self.dataLength; index++, pData++) {
            binSum += *pData;
            if (index + 1 == (bin + 1) * self.dataLength / self.plotBins) {      // finished a bin?
                count += binSum;
                // The bins plotted can be either the sum or the average of the values falling into them.
                binSum = binSum * yUnit / (self.sumWhenBinning ? 1.0 : (self.dataLength / self.plotBins));
                [dataPath lineToPoint:[scale scaledPoint:NSMakePoint(bin, binSum)]];
                [dataPath lineToPoint:[scale scaledPoint:NSMakePoint(++bin, binSum)]];
                maxBin = MAX(maxBin, binSum);
                binSum = 0.0;
            }
        }
        maxCount = MAX(maxCount, count);
        [dataPath lineToPoint:[scale scaledPoint:NSMakePoint(bin, 0)]];
        [dataPath closePath];
        [(NSColor *)colorArray[hist] set];
        if ([enableArray[hist] boolValue]) {            // do the rest for maxBin
            [NSBezierPath clipRect:b];                  // clip so we don't overflow the bounding rect
            [dataPath fill];
        }
        [dataPath removeAllPoints];
    }
    // Draw the axes
    [[NSColor blackColor] set];
    [scale setXOrigin:xAxisMin width:xAxisMax - xAxisMin];
    if (self.drawXAxis) {
        [LLPlotAxes drawXAxisWithScale:scale from:xAxisMin to:xAxisMax atY:yAxisMin tickSpacing:self.xTickSpacing
                      tickLabelSpacing:self.xTickLabelSpacing tickLabels:self.xTickLabels label:self.xAxisLabel];
    }
    if (self.drawYAxis) {
        [LLPlotAxes drawYAxisWithScale:scale from:yAxisMin to:yAxisMax atX:xAxisMin tickSpacing:yAxisMax
                      tickLabelSpacing:1 tickLabels:nil label:self.yAxisLabel];
    }
    // Draw the title
    [LLViewUtilities drawString:self.title
         centerAndBottomAtPoint:NSMakePoint([scale scaledX:(xAxisMin + xAxisMax) / 2.0],
                            self.bounds.size.height - textLineHeightPix - 3) rotation:0.0 withAttributes:nil];
    // Announce our maximum value.
    BOOL mustRedraw = NO;
    if (self.autoBinWidth && (maxCount / self.plotBins > kBinRescaleLimit) && (self.plotBins <= self.dataLength / 10)) {
        self.plotBins *= 2;
        mustRedraw = YES;
    }
    if ([scale autoAdjustYMin:0.0 yMax:maxBin object:self]) {
        mustRedraw = YES;
    }
    if (mustRedraw) {                       // changed our bin width or the y scaling changed.
        [self drawRect:rect];
    }
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"LLHistView (%lx) hidden: %d dataLength: %ld origin (%f,%f) width %f height %f",
                (unsigned long)&self, hidden, self.dataLength, self.frame.origin.x, self.frame.origin.y,
                self.frame.size.width, self.frame.size.height];
}

- (void)disableAll;
{
    long index;
    
    for (index = 0; index < enableArray.count; index++) {
        enableArray[index] = @NO;
    }
    [self setNeedsDisplay:YES];
}

- (void)enableAll;
{
    long index;
    
    for (index = 0; index < enableArray.count; index++) {
        enableArray[index] = @YES;
    }
    [self setNeedsDisplay:YES];
}

- (void)fillXAxisFrom:(float)xMin to:(float)xMax heightPix:(long)heightPix color:(NSColor *)color;
{
    XHistAxisMark mark;

    mark.xMin = xMin;
    mark.xMax = xMax;
    mark.yPix = -heightPix;
    [_marks addObject:[NSValue value:&mark withObjCType:@encode(XHistAxisMark)]];
    [_marksColors addObject:color];
}

- (void)fillXFrom:(float)xMin to:(float)xMax color:(NSColor *)color;
{
        XHistAxisMark mark;

        mark.xMin = xMin;
        mark.xMax = xMax;
        mark.yPix = self.bounds.size.height - bottomMarginPix - topMarginPix;
        [_marks addObject:[NSValue value:&mark withObjCType:@encode(XHistAxisMark)]];
        [_marksColors addObject:color];
}

- (void)handleScaleChange:(NSNotification *)note;
{
    if (!hidden) {
        [self setNeedsDisplay:!hidden];
    }
}

- (void) hide:(BOOL)state;
{
    hidden = state;
}

- (instancetype)initWithFrame:(NSRect)frame;
{
    return [self initWithFrame:frame scaling:nil];
}

- (instancetype)initWithFrame:(NSRect)frame scaling:(LLViewScale *)plotScale;
{
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];

    if ((self = [super initWithFrame:frame]) != nil) {
        // setScale: requires that textLineHeightPix be set before it is called
        textLineHeightPix = [layoutManager defaultLineHeightForFont:[NSFont userFontOfSize:0]];
        [self setScale:(plotScale != nil) ? plotScale : [[LLViewScale alloc] init]];
        colorArray = [[NSMutableArray alloc] init];
        dataArray = [[NSMutableArray alloc] init];
        enableArray = [[NSMutableArray alloc] init];
        _marks = [[NSMutableArray alloc] init];
        _marksColors = [[NSMutableArray alloc] init];
        yUnitArray = [[NSMutableArray alloc] init];
        [self setPlotBins:kDefaultBins];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(handleScaleChange:)
                                                     name:@"LLYScaleChanged" object:scale];
        _autoBinWidth = _sumWhenBinning = _drawXAxis = _drawYAxis = YES;
        _xTickSpacing = [scale xMax];
        _xTickLabelSpacing = _yScaleFactor = 1.0;
    }
    return self;
}

// For a double click, enable all plots.  Otherwise, if more than one plot is active, make
// only the first plot active.  If only one is active, make the next active.

- (void)mouseDown:(NSEvent *)theEvent;
{
    long index, numEnabled, firstIndex;
    
    if (enableArray.count < 2) {
        return;
    }
    if (theEvent.clickCount > 1) {
        [self enableAll];
    }
    else {
        for (index = numEnabled = 0, firstIndex = -1; index < enableArray.count; index++) {
            if ([enableArray[index] boolValue]) {
                firstIndex = (firstIndex < 0) ? index : firstIndex;
                if (++numEnabled > 1) {
                    break;
                }
            }
        }
        [self disableAll];
        if (numEnabled > 1) {
            enableArray[0] = @YES;
        }
        else {
            enableArray[((firstIndex + 1) % enableArray.count)] = @YES;
        }
    }
    [self setNeedsDisplay:YES];
}

- (void)replaceColorIndex:(long)index withColor:(NSColor *)color;
{
    if (colorArray.count < index + 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLHistView: replaceColorIndex error" informativeText:
                    [NSString stringWithFormat:@"Request to replace color at index %ld, but %ld colors are known",
                    index, colorArray.count]];
        return;
    }
    if (color != nil) {
        [colorArray replaceObjectAtIndex:index withObject:color];
    }
    else {
        [colorArray replaceObjectAtIndex:index withObject:
                    [NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.8]];
    }
}


- (void)setData:(double *)histData length:(long)histLength color:(NSColor *)color {

    [dataArray addObject:[NSValue valueWithPointer:histData]];
    [yUnitArray addObject:[NSNumber numberWithDouble:[scale yMax]]];
    [enableArray addObject:@YES];
    [self setDataLength:histLength];
    if (color != nil) {
        [colorArray addObject:color];
    }
    else {
        [colorArray addObject:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.8]];
    }
}

- (void)setData:(double *)histData length:(long)histLength color:(NSColor *)color yUnit:(double)histUnit
{
    [dataArray addObject:[NSValue valueWithPointer:histData]];
    [yUnitArray addObject:@(histUnit)];
    [enableArray addObject:@YES];
    [self setDataLength:histLength];
    if (color != nil) {
        [colorArray addObject:color];
    }
    else {
        [colorArray addObject:[NSColor colorWithDeviceRed:0.0 green:0.0 blue:1.0 alpha:0.8]];
    }
}

// Define the values that will be put onto the tick labels
 
- (void) setDisplayXMin:(float)xMin xMax:(float)xMax;
{
    xMaxDisplayValue = xMax;
    xMinDisplayValue = xMin;
    useXDisplayValues = YES;                        
}

- (void)setDisplayYMin:(float)yMin yMax:(float)yMax
{
    yMaxDisplayValue = yMax;
    yMinDisplayValue = yMin;
    useYDisplayValues = YES;                        
}

- (void)setScale:(LLViewScale *)newScale;
{
    float plotHeightPix, plotWidthPix;
    NSRect b;
    
    scale = newScale;
    b = self.bounds;
    plotWidthPix = b.size.width - leftMarginPix - kRightMarginPix;
    plotHeightPix = b.size.height - bottomMarginPix - topMarginPix;
    [scale setViewRectForScale:NSMakeRect(leftMarginPix, bottomMarginPix, plotWidthPix, plotHeightPix)];
}

- (void) setHighlightHist:(BOOL)state;
{
    if (highlight != state) {
        highlight = state;
        [self setNeedsDisplay:YES];
    }
}

// Specify the value that will be assigned to each unit in a bin.  For example, in a 1 ms histogram,
// each unit might correspond to 1000 s/s.
- (void) setYUnit:(double)unitValue;
{
    long index;
    NSNumber *yUnit = @(unitValue);
    
    for (index = 0; index < yUnitArray.count; index++) {
        yUnitArray[index] = yUnit;
    }
}

- (void) setYUnit:(double)unitValue index:(long)index;
{
    yUnitArray[index] = @(unitValue);
}

@end
