//
//  LPlotColors.h
//  Lablib
//
//  Created by John Maunsell on Tue May 06 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;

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
