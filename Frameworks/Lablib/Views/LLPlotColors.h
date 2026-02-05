//
// LPlotColors.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>

#define kGuns            3

@interface LLPlotColors : NSObject {

@protected
    NSMutableArray  *colors;
    long            nextColorIndex;
}

-(NSColor *)colorWithIndex:(long)index;
-(instancetype) initWithAlpha:(float)alpha;
-(void) initColorsWithAlpha:(float)alpha;
-(NSColor *)nextColor;
-(void) setNextColorIndex:(long)index;

@end
