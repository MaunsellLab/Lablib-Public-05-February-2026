//
// LLViewScale.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLViewScale.h>

#define kDefaultUserHeight  1.0
#define kDefaultUserWidth   1.0
#define kInsideFactor       0.75
#define kClearanceFraction  0.15            // Desired full scale relative to closest plot value
#define kOutsideFactor      0.90

@implementation LLViewScale

// Automatically adjust the maximum or minimum scaled y value to keep plots in a good viewing range.
// Because each LLViewScale may be used by multiple views, we keep an array of views that
// call this method, and keep track of the maximum across all those views.  

- (BOOL)autoAdjustYMin:(float)yMin yMax:(float)yMax object:(id)obj;
{
    if (isinf(yMin) || isinf(yMax)) {
        return NO;
    }
    // Update the yMax and yMin values regardless of the state of autoAdjustYMax and autoAdjustYMin,
    // in case autoAdjust is selected later
    long objectIndex = [yMaxMinViewArray indexOfObject:obj];    // get the index of this view
    if (objectIndex != NSNotFound) {                            // if it exists, replace it in the lists
        [yMaxMinViewArray removeObjectAtIndex:objectIndex];
        [yMaxs removeObjectAtIndex:objectIndex];
        [yMins removeObjectAtIndex:objectIndex];
    }
    [yMaxMinViewArray addObject:obj];                           // update the view id and yMax
    [yMaxs addObject:(self.autoAdjustYMax) ? @(yMax) : @(self.yMax)];
    [yMins addObject:(self.autoAdjustYMin) ? @(yMin) : @(self.yMin)];

    if (!self.autoAdjustYMax && !self.autoAdjustYMin) {
        return NO;
    }

    // Find the the extreme yMax and yMin across all views that use this scale
    float grandMax = -FLT_MAX;
    for (NSNumber *number in yMaxs) {
        grandMax = MAX(grandMax, [number floatValue]);
    }
    float grandMin = FLT_MAX;
    for (NSNumber *number in yMins) {
        grandMin = MIN(grandMin, [number floatValue]);
    }

    // Adjust the maximum and minimum if needed
    float scaledYMax;
    float scaledYMin;
    float newYMax = scaledYMax = NSMaxY(self.scaleRect);
    float newYMin = scaledYMin = self.scaleRect.origin.y;
    float scaledHeight = self.scaleRect.size.height;
    if ((scaledHeight == 0) || (grandMin == grandMax)) {          // not worth messing with
        return NO;
    }
    if (!self.autoAdjustYMin && (grandMax < scaledYMin)) {        // can't adjust max to be < min
        return NO;
    }
    if (!self.autoAdjustYMax && (grandMin > scaledYMax)) {        // can't adjust min to be > max
        return NO;
    }

    // If we are adjusting just one limit, we must force the other to its current value,
    // and change the grandMax/grandMin so that the tests and computations will not lead
    // to an infinite recursion, which can happen if the rescaling is computed based on the
    // range between the yMax and yMin, rather than the yMax or yMin and the fixed value
    if (!self.autoAdjustYMin) {                                    // adjust minimum?
        grandMin = scaledYMin;
    }
    if (!self.autoAdjustYMax) {                                    // adjust maximum?
        grandMax = scaledYMax;
    }
    
    // If we are changing both limits, we change them both whenever either exceeds the
    // accepted range.  If we change only one, we can get into infinite recursion, because
    // changing one can move the other second of range, then changing the second can move
    // the first out, etc.
    BOOL newScale = NO;
    if (self.autoAdjustYMin) {
        if((grandMin > scaledYMax - kInsideFactor * scaledHeight) ||
                    (grandMin < scaledYMax - kOutsideFactor * scaledHeight)) {
            newYMin = grandMin - (grandMax - grandMin) * kClearanceFraction;
            if (self.autoAdjustYMax) {
                newYMax = grandMax + (grandMax - grandMin) * kClearanceFraction;
            }
            newScale = YES;
        }
    }
    if (self.autoAdjustYMax && !newScale) {                        // adjust maximum?
        if ((grandMax < scaledYMin + kInsideFactor * scaledHeight) ||
                    (grandMax > scaledYMin + kOutsideFactor * scaledHeight)) {
            newYMax = grandMax + (grandMax - grandMin) * kClearanceFraction;
            if (self.autoAdjustYMin) {
                newYMin = grandMin - (grandMax - grandMin) * kClearanceFraction;
            }
            newScale = YES;
        }
    }
    if (newScale) {
        _scaleRect.origin.y = newYMin;
        _scaleRect.size.height = newYMax - newYMin;
        [[NSNotificationCenter defaultCenter] postNotificationName:@"LLYScaleChanged" object:self];
    }
    return newScale;
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"LLViewScale (%lx): x origin %f y origin %f width %f height %f",
            (unsigned long)&self, self.scaleRect.origin.x, self.scaleRect.origin.y, self.scaleRect.size.width,
            self.scaleRect.size.height];
}
 
- (float)height {

    return self.scaleRect.size.height;
}
   
- (instancetype) init;
{
    if ((self = [super init]) != nil) {
        _scaleRect = NSMakeRect(0.0, 0.0, kDefaultUserWidth, kDefaultUserHeight);
        yMaxMinViewArray = [[NSMutableArray alloc] init];
        yMaxs = [[NSMutableArray alloc] init];
        yMins = [[NSMutableArray alloc] init];
        _autoAdjustYMax = _autoAdjustYMin = YES;
    }
    return self;
}

- (long)pixYInc:(float)yScaledInc {

    return self.scaleRect.size.height * yScaledInc / self.viewRect.size.height;
}

- (NSPoint)scaledPoint:(NSPoint)userPoint {

    return NSMakePoint(self.viewRect.origin.x + (((userPoint.x - self.scaleRect.origin.x) *
            self.viewRect.size.width) / self.scaleRect.size.width),
            self.viewRect.origin.y + (((userPoint.y - self.scaleRect.origin.y) *
            self.viewRect.size.height) / self.scaleRect.size.height));
}

- (NSRect)scaledRect:(NSRect)userRect {

    return NSMakeRect(
        self.viewRect.origin.x + (((userRect.origin.x - self.scaleRect.origin.x) *
                              self.viewRect.size.width) / self.scaleRect.size.width),
        self.viewRect.origin.y + (((userRect.origin.y - self.scaleRect.origin.y) *
                              self.viewRect.size.height) / self.scaleRect.size.height),
        self.viewRect.size.width * userRect.size.width / self.scaleRect.size.width,
        self.viewRect.size.height * userRect.size.height / self.scaleRect.size.height);
}

- (float)scaledX:(float)x {

    return self.viewRect.origin.x + (((x - self.scaleRect.origin.x) * self.viewRect.size.width) /
                                     self.scaleRect.size.width);
}

- (float)scaledXInc:(float)xScaledInc {

    return self.viewRect.size.width * xScaledInc / self.scaleRect.size.width;
}

- (float)scaledY:(float)y;
{
    return self.viewRect.origin.y + (((y - self.scaleRect.origin.y) *
            self.viewRect.size.height) / self.scaleRect.size.height);
}

- (float)scaledYInc:(float)yScaledInc {

    return self.viewRect.size.height * yScaledInc / self.scaleRect.size.height;
}

- (void)setHeight:(float)height {

    _scaleRect.size.height = height;
}

- (void)setWidth:(float)width {

    _scaleRect.size.width = width;
}

- (void)setXOrigin:(float)xOrigin {

    _scaleRect.origin.x = xOrigin;
}

- (void)setXOrigin:(float)xOrigin width:(float)width {

    _scaleRect.origin.x = xOrigin;
    _scaleRect.size.width = width;
}

- (void)setYOrigin:(float)yOrigin {

    _scaleRect.origin.y = yOrigin;
}

- (void)setYOrigin:(float)yOrigin height:(float)height {

    _scaleRect.size.height = height;
    _scaleRect.origin.y = yOrigin;
}

- (void)setViewRectForScale:(NSRect)rectPix;
{
    self.viewRect = rectPix;
}

- (float)width {

    return self.scaleRect.size.width;
}

- (float)xMax {

    return self.scaleRect.origin.x + self.scaleRect.size.width;
}

- (float)xMin {

    return self.scaleRect.origin.x;
}

- (float)yMax {

    return self.scaleRect.origin.y + self.scaleRect.size.height;
}

- (float)yMin {

    return self.scaleRect.origin.y;
}

- (float)xOrigin {

    return self.scaleRect.origin.x;
}

- (float)yOrigin {

    return self.scaleRect.origin.y;
}

@end
