//
// LLViewUtilities.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLViewScale.h>

@interface LLViewUtilities : NSObject {

}

+ (void) drawString:(NSString *)string centerAndBottomAtPoint:(NSPoint)point rotation:(float)rotateDeg
            withAttributes:(NSDictionary *)attr;
+ (void) drawString:(NSString *)string rightAndBottomAtPoint:(NSPoint)point rotation:(float)rotateDeg
                withAttributes:(NSDictionary *)attr;
+ (void) drawString:(NSString *)string rightAndCenterAtPoint:(NSPoint)point rotation:(float)rotateDeg
            withAttributes:(NSDictionary *)attr;
+ (void) fillCircleAtScaledX:(float)scaledX scaledY:(float)scaledY withScale:(LLViewScale *)scale 
                radiusPix:(long)radiusPix;
+ (void)markAllViewsInWindowForDisplay:(NSWindow *)window;

@end
