//
// LLViewScale.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLViewScale : NSObject {

@protected
    NSMutableArray  *yMaxs;
    NSMutableArray  *yMaxMinViewArray;
    NSMutableArray  *yMins;
}

@property BOOL autoAdjustYMax;
@property BOOL autoAdjustYMin;
@property float height;
@property NSRect scaleRect;                 // drawing rect in user coordinates
@property NSRect viewRect;                  // drawing rect in frame coordinates (pixels)
@property float width;
@property (readonly) float xMax;
@property (readonly) float xMin;
@property (readonly) float yMax;
@property (readonly) float yMin;
@property float xOrigin;
@property float yOrigin;

- (BOOL)autoAdjustYMin:(float)yMin yMax:(float)yMax object:(id)obj;
- (long)pixYInc:(float)yScaledInc;
- (NSPoint)scaledPoint:(NSPoint)point;
- (float)scaledX:(float)x;
- (float)scaledXInc:(float)xScaledInc;
- (float)scaledY:(float)y;
- (float)scaledYInc:(float)yScaledInc;
- (NSRect)scaledRect:(NSRect)userRect;
- (void)setXOrigin:(float)xOrigin width:(float)width;
- (void)setYOrigin:(float)xOrigin height:(float)height;
- (void)setViewRectForScale:(NSRect)rectPix;

@end
