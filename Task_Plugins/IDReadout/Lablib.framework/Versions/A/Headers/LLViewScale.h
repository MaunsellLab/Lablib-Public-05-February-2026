//
//  LLViewScale.h
//  Lablib
//
//  Created by John Maunsell on Fri May 02 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;

@interface LLViewScale : NSObject {

@protected
    NSMutableArray  *yMaxs;
    NSMutableArray  *yMaxMinViewArray;
    NSMutableArray  *yMins;
}

@property BOOL autoAdjustYMax;
@property BOOL autoAdjustYMin;
@property float height;
@property NSRect scaleRect;
@property NSRect viewRect;
@property float width;
@property (readonly) float xMax;
@property (readonly) float xMin;
@property (readonly) float yMax;
@property (readonly) float yMin;
@property float xOrigin;
@property float yOrigin;

- (BOOL)autoAdjustYMin:(float)yMin yMax:(float)yMax object:(id)obj;
- (long)pixYInc:(float)yScaledInc;
- (NSPoint) scaledPoint:(NSPoint)point;
- (long)scaledX:(float)x;
- (long)scaledXInc:(float)xScaledInc;
- (long)scaledY:(float)y;
- (long)scaledYInc:(float)yScaledInc;
- (NSRect)scaledRect:(NSRect)userRect;
- (void)setXOrigin:(float)xOrigin width:(float)width;
- (void)setYOrigin:(float)xOrigin height:(float)height;
- (void)setViewRectForScale:(NSRect)rectPix;

@end
