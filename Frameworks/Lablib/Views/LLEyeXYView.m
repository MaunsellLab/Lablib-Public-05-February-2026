//
// LLEyeXYView.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//
// Display eye positions in an XY plot.  Binocular plots are supported.  If no eye is specified, the left eye 
// channel is used by default.
//

#import <Lablib/LLBehaveMonitor.h>
#import <Lablib/LLEyeXYView.h>
#import <Lablib/LLPlotAxes.h>
#import <Lablib/LLViewUtilities.h>
#import <Lablib/LLSystemUtil.h>

#define kMaxDeg         90.0
#define kTickHeightDeg  0.1

@interface LLEyeXYView()

@property EyeSelection eyeToDisplay;

@end

@implementation LLEyeXYView

- (void)addDrawable:(id <LLDrawable>)drawable;
{
    [drawables addObject:drawable];
}

// We aren't allowed to call setNeedsDisplay or setNeedsDisplayInRect except from the main thread. It is ignored
// if we do.  We have made our own methods that can be run from the main thread using performSelectorOnMainThread.
- (void)addSample:(NSPoint)samplePointDeg forEye:(long)eyeIndex;
{
    NSRect rectDeg;
    float refreshRateHz = 10;
    static double lastRefreshS = -1;

    rectDeg = NSMakeRect(samplePointDeg.x - self.dotSizeDeg / 2.0, samplePointDeg.y - self.dotSizeDeg / 2.0,
                         self.dotSizeDeg, self.dotSizeDeg);
    [sampleLock lock];
    [sampleRectsDeg[eyeIndex] addObject:[NSValue valueWithRect:rectDeg]];    
    [sampleLock unlock];
    if (!((sampleCount[eyeIndex]++) % self.oneInN)) {
        double timeNowS = [LLSystemUtil getTimeS];
        if ((timeNowS - lastRefreshS) > 1.0 / refreshRateHz) {
            [self setNeedsDisplay:YES];
            lastRefreshS = timeNowS;
        }
    }
}

- (void)addSample:(NSPoint)samplePointDeg;
{
    [self addSample:samplePointDeg forEye:kLeftEye];
}

- (void)centerDisplay;
{
    if (self.visibleRect.size.width < 1e+100) {
        [self scrollPoint:NSMakePoint((self.bounds.size.width - self.visibleRect.size.width) / 2,
                                      (self.bounds.size.height - self.visibleRect.size.height) / 2)];
    }
}

- (void)clearSamples;
{
    [sampleLock lock];
    [sampleRectsDeg[kLeftEye] removeAllObjects];
    [sampleRectsDeg[kRightEye] removeAllObjects];
    [sampleLock unlock];
}

- (void)drawRect:(NSRect)rect;
{
    long index, ticks, grids;
    NSPoint pixPoint;
    NSRect b, pixRect;
    NSAffineTransform *transform;
    
    [[NSColor whiteColor] set];
    [NSBezierPath fillRect:rect];

    // Concatenate a transform to convert from degrees to coordinates in the view
    transform = [NSAffineTransform transform];
    b = self.bounds;
    [transform translateXBy:b.size.width / 2.0 yBy:b.size.height / 2.0];
    [transform scaleXBy:b.size.width / kMaxDeg yBy:b.size.height / kMaxDeg];
    [transform concat];
    [NSBezierPath setDefaultLineWidth:kMaxDeg / b.size.width];

    // Plot grid lines and tick marks
    [gridColor set];
    grids = (self.doGrid && self.gridDeg > 0) ? (long)(kMaxDeg / self.gridDeg) : 1;
    index = (self.doGrid && self.gridDeg > 0) ? -grids : 0;
    for ( ; index < grids; index++) {
        pixPoint = [self pixPointFromDegPoint:NSMakePoint(index * self.gridDeg, index * self.gridDeg)];
        if (NSPointInRect(NSMakePoint(rect.origin.x, pixPoint.y), rect)) {
            [NSBezierPath strokeLineFromPoint:NSMakePoint(-kMaxDeg, index * self.gridDeg)
                                      toPoint:NSMakePoint(kMaxDeg, index * self.gridDeg)];
        }
        if (NSPointInRect(NSMakePoint(pixPoint.x, rect.origin.y), rect)) {
            [NSBezierPath strokeLineFromPoint:NSMakePoint(index * self.gridDeg, -kMaxDeg)
                        toPoint:NSMakePoint(index * self.gridDeg, kMaxDeg)];
        }
    }
    if (self.doTicks && self.tickDeg > 0) {
        ticks = (long)(kMaxDeg / self.tickDeg);
        for (index = -ticks; index < ticks; index++) {
            pixRect = [self pixRectFromDegRect:NSMakeRect(index * self.tickDeg, -kTickHeightDeg, 1, 2 * kTickHeightDeg)];
            if (NSIntersectsRect(pixRect, rect)) {
                [NSBezierPath strokeLineFromPoint:NSMakePoint(index * self.tickDeg, -kTickHeightDeg)
                    toPoint:NSMakePoint(index * self.tickDeg, kTickHeightDeg)];
            }
            pixRect = [self pixRectFromDegRect:NSMakeRect(-kTickHeightDeg, index * self.tickDeg, 2 * kTickHeightDeg, 1)];
            if (NSIntersectsRect(pixRect, rect)) {
                [NSBezierPath strokeLineFromPoint:NSMakePoint(-kTickHeightDeg, index * self.tickDeg)
                    toPoint:NSMakePoint(kTickHeightDeg, index * self.tickDeg)];
            }
        }
    }
    
    // Draw the drawables.  Note that drawables will not have any effect on regions outside the
    // dirtyRectPix.  Drawables need to enable drawing by calling the LLEyeXYView method
    // setNeedsDisplayInRect before they draw.
    [drawables makeObjectsPerformSelector:@selector(draw)];
    
    // Plot eye positions.  The MIN() on the index for plotColors is essential, because the array data
    // may change size (larger or smaller) while we are in the loop.  That might make us go beyond the
    // end of the plotColors array.
    [self drawPointsInRect:rect forEye:kLeftEye];
    [self drawPointsInRect:rect forEye:kRightEye];

    [NSBezierPath setDefaultLineWidth:1.0];
    [[NSColor blackColor] set];
}

- (void)drawPointsInRect:(NSRect)rect forEye:(long)eyeIndex;
{
    long numPoints = sampleRectsDeg[eyeIndex].count;
    if (numPoints > 0 && [sampleLock tryLock]) {
        if (numPoints > samplesToSave) {            // clear overflow points first
            long numToDelete = (sampleRectsDeg[eyeIndex].count - samplesToSave + 1) / self.oneInN * self.oneInN;
            [sampleRectsDeg[eyeIndex] removeObjectsInRange:NSMakeRange(0, numToDelete)];
            numPoints -= numToDelete;
        }
        if (_eyeToDisplay == kUseBothEyes || _eyeToDisplay == eyeIndex) {
            long numRects = MIN(samplesToSave / self.oneInN, kMaxSamplesDisplay);
            long rectCount = 0;
            long colorIndex = 0;
            NSRect pointRectsDeg[kMaxSamplesDisplay];
            NSColor *theColors[kMaxSamplesDisplay];
            for (long p = 0; p < numPoints && rectCount < numRects; p += self.oneInN) {
                NSRect theRectDeg = [sampleRectsDeg[eyeIndex][p] rectValue];
                if (NSIntersectsRect(rect, [self pixRectFromDegRect:theRectDeg])) {
                    pointRectsDeg[rectCount] = theRectDeg;
                    if (self.doDotFade) {
                        theColors[rectCount] = pointColors[eyeIndex][colorIndex];
                    }
                    rectCount++;
                }
                colorIndex += self.oneInN;
            }
            [sampleLock unlock];
            [eyeColor[eyeIndex] set];
            for (long r = 0; r < rectCount; r++) {
                if (self.doDotFade) {
                    [theColors[r] set];
                }
                NSRectFill(pointRectsDeg[r]);
            }
        }
        else {
            [sampleLock unlock];
        }
    }
}

- (NSColor *)eyeColor;
{
    return eyeColor[kLeftEye];
}

- (NSColor *)eyeLColor;
{
    return eyeColor[kLeftEye];
}

- (NSColor *)eyeRColor;
{
    return eyeColor[kRightEye];
}

- (instancetype)initWithFrame:(NSRect)frame;
{
    if ((self = [super initWithFrame:frame]) != nil) {
        [self setEyeColor:[NSColor blueColor]];
        drawables = [[NSMutableArray alloc] init];        
        eyeColor[kLeftEye] = [NSColor blueColor];
        eyeColor[kRightEye] = [NSColor redColor];
        _tickDeg = 1.0;
        _doTicks = _doGrid = YES;
        _gridDeg = 5.0;
        gridColor = [NSColor blueColor];
        sampleLock = [[NSLock alloc] init];
        sampleRectsDeg[kLeftEye] = [[NSMutableArray alloc] init];
        sampleRectsDeg[kRightEye] = [[NSMutableArray alloc] init];
        [self centerDisplay];
    }
    return self;
}

// Convert an NSPoint in degrees to an NSPoint within the view's bounds

- (NSPoint)pixPointFromDegPoint:(NSPoint)eyePointDeg;
{
    NSRect b = self.bounds;

    return NSMakePoint(eyePointDeg.x * (b.size.width / kMaxDeg) + b.size.width / 2.0,
                        eyePointDeg.y * (b.size.height / kMaxDeg) + b.size.height / 2.0); 
}

// Convert an NSRect in degrees to an NSRect within the view's bounds

- (NSRect)pixRectFromDegRect:(NSRect)eyeRectDeg;
{
    NSRect b = self.bounds;
    return NSMakeRect(eyeRectDeg.origin.x * (b.size.width / kMaxDeg) + b.size.width / 2.0,
                        eyeRectDeg.origin.y * (b.size.height / kMaxDeg) + b.size.height / 2.0,
                        eyeRectDeg.size.width * (b.size.width / kMaxDeg),
                        eyeRectDeg.size.height * (b.size.height / kMaxDeg));
}

- (void)removeAllDrawables;
{
    [drawables removeAllObjects];
}

- (void)removeDrawable:(id <LLDrawable>)drawable;
{
    [drawables removeObject:drawable];
}

- (void)setEyeColor:(NSColor *)newColor;
{
    [self setEyeColor:newColor forEye:kLeftEye];
}

- (void)setEyeColor:(NSColor *)newColor forEye:(long)eyeIndex;
{
    eyeColor[eyeIndex] = newColor;
    [self updatePointColors];
}

- (void)setSamplesToSave:(long)samples;
{
    samplesToSave = samples;
    for (long eye = kLeftEye; eye < kEyes; eye++) {
        if (sampleRectsDeg[eye].count > samplesToSave) {
            [sampleLock lock];
            long numToDelete = (sampleRectsDeg[eye].count - samplesToSave + 1) / self.oneInN * self.oneInN;
            [sampleRectsDeg[eye] removeObjectsInRange:NSMakeRange(0, numToDelete)];
            [sampleLock unlock];
        }
    }
    [self updatePointColors];
}

- (void)updatePointColors;
{
    long limit = MIN(samplesToSave, kMaxSamplesDisplay);
    for (long eye = kLeftEye; eye < kEyes; eye++) {
        for (long a = 0; a < limit; a++) {
            pointColors[eye][a] = [eyeColor[eye] blendedColorWithFraction:(1.0 - (CGFloat)a / limit)
                                                                   ofColor:[NSColor whiteColor]];
        }
    }
}
@end
