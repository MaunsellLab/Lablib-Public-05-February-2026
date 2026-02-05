//
// LLViewUtilities.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLViewUtilities.h>

@implementation LLViewUtilities

+ (NSDictionary *)defaultAttributes;
{
    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
    para.alignment = NSTextAlignmentRight;
    para.tailIndent = -12;
    return [NSDictionary dictionaryWithObjectsAndKeys:para, NSParagraphStyleAttributeName,
            [NSFont systemFontOfSize:[NSFont smallSystemFontSize]], NSFontAttributeName, nil];
}

+ (void)drawString:(NSString *)string centerAndBottomAtPoint:(NSPoint)point rotation:(float)rotateDeg
    withAttributes:(NSDictionary *)attr;
{
    float xOffset;
    NSAffineTransform *transform;
 
    if (attr == nil) {
        attr = [LLViewUtilities defaultAttributes];
    }
    xOffset = -[string sizeWithAttributes:attr].width / 2.0;
    if (rotateDeg == 0) {
        point.x += xOffset; 
        [string drawAtPoint:point withAttributes:attr];
    }
    else {
        transform = [NSAffineTransform transform];
        [transform translateXBy:point.x yBy:point.y];
        [transform rotateByDegrees:rotateDeg];
        [transform concat];
        [string drawAtPoint:NSMakePoint(xOffset, 0) withAttributes:attr];
        [transform invert];
        [transform concat];
    }
}

+ (void) drawString:(NSString *)string rightAndBottomAtPoint:(NSPoint)point rotation:(float)rotateDeg
     withAttributes:(NSDictionary *)attr;
{
    NSAffineTransform *transform;
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];

    if (attr == nil) {
        attr = [LLViewUtilities defaultAttributes];
    }
    float xOffset = -[string sizeWithAttributes:attr].width;
    float yOffset = -[layoutManager defaultLineHeightForFont:[NSFont userFontOfSize:0]];
    if (rotateDeg == 0.0) {
        point.x += xOffset; 
        point.y += yOffset;
        [string drawAtPoint:point withAttributes:attr];
    }
    else {
        transform = [NSAffineTransform transform];
        [transform translateXBy:point.x  yBy:point.y];
        [transform rotateByDegrees:rotateDeg];
        [transform concat];
        [string drawAtPoint:NSMakePoint(xOffset, yOffset) withAttributes:attr];
        [transform invert];
        [transform concat];
    }
}

+ (void) drawString:(NSString *)string rightAndCenterAtPoint:(NSPoint)point rotation:(float)rotateDeg
     withAttributes:(NSDictionary *)attr;
{
    NSLayoutManager *layoutManager = [[NSLayoutManager alloc] init];

    if (attr == nil) {
        attr = [LLViewUtilities defaultAttributes];
    }
    float xOffset = -[string sizeWithAttributes:attr].width;
    float yOffset = -[layoutManager defaultLineHeightForFont:[NSFont userFontOfSize:0]] / 2.0;
    if (rotateDeg == 0.0) {
        point.x += xOffset; 
        point.y += yOffset;
        [string drawAtPoint:point withAttributes:attr];
    }
    else {
        NSAffineTransform *transform = [NSAffineTransform transform];
        [transform translateXBy:point.x  yBy:point.y];
        [transform rotateByDegrees:rotateDeg];
        [transform concat];
        [string drawAtPoint:NSMakePoint(xOffset, yOffset) withAttributes:attr];
        [transform invert];
        [transform concat];
    }
}

+ (void) fillCircleAtScaledX:(float)scaledX scaledY:(float)scaledY withScale:(LLViewScale *)scale 
                   radiusPix:(long)radiusPix;
{
    NSPoint pixPoint = [scale scaledPoint:NSMakePoint(scaledX, scaledY)];
    [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(pixPoint.x - radiusPix, pixPoint.y - radiusPix,
                    radiusPix * 2, radiusPix * 2)] fill];
}

+ (void)recursivelySetNeedsDisplay:(NSView *)view;
{
    [view setNeedsDisplay:YES];
    for (NSView *subview in view.subviews) {
        [self recursivelySetNeedsDisplay:subview];
    }
}

+ (void)markAllViewsInWindowForDisplay:(NSWindow *)window;
{
    NSView *contentView = window.contentView;
    [self recursivelySetNeedsDisplay:contentView];
}

@end
