//
//  LLPlotView.h
//  Lablib
//
//  Created by John Maunsell on Sun May 04 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import <Lablib/LLPlotColors.h>
#import <Lablib/LLViewScale.h>

#define kHighlightPix       1
#define kLLMarginPix        2
#define kLabelExtraPix      15                        // Extra margin for x tick labels
#define kShadowPix          1
#define kXAxisExtraSpace    0.5
#define kExtraSpaceFraction 0.05

#define topMarginPix        (kHighlightPix + kLLMarginPix + textLineHeightPix)
#define leftMarginPix       (kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)
#define kRightMarginPix     (kShadowPix + kHighlightPix + kLLMarginPix + kLabelExtraPix)
#define bottomMarginPix     (kShadowPix + kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)

typedef struct {
    float    minValue;
    float    maxValue;
} AxisHighlight;

@interface LLPlotView : NSView {
@protected
    long            dataPoints;         // length of data array
    LLPlotColors    *defaultColors;
    NSMutableArray  *enable;
    BOOL            highlightPlot;      // draw a box around the entire plot
    float           maxBin;             // value of largest plotting bin
    NSMutableArray  *plotColors;
    NSMutableArray  *plotValues;
    float           textLineHeightPix;
    BOOL            useXDisplayValues;
    BOOL            useYDisplayValues;
    AxisHighlight   xHighlight;
    float           xMaxDisplayValue;   // Values written on the axes
    float           xMinDisplayValue;
    NSArray         *xTickLabels;
    AxisHighlight   yHighlight;
    float           yMaxDisplayValue;
    float           yMinDisplayValue;
    NSArray         *yTickLabels;
}

@property BOOL noLines;
@property long plotPoints;
@property (retain, nonatomic) LLViewScale *scale;
@property (retain) NSString *title;
@property (retain) NSString *xAxisLabel;
@property float xAxisTickSpacing;
@property (retain) NSColor *xHighlightColor;
@property (retain) NSMutableArray *xHighlights;                // array of x highlight regions
@property (readonly) float xMaxDisplayValue;
@property (readonly) float xMinDisplayValue;
@property (retain) NSString *yAxisLabel;
@property float yAxisTickSpacing;
@property (retain) NSColor *yHighlightColor;

- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color;
- (void)addXHighlightXMin:(float)xMin xMax:(float)xMax;
- (void)disableAll;
- (void)enableAll;
- (void)handleScaleChange:(NSNotification *)note;
- (void)initializeWithScale:(LLViewScale *)plotScale;
- (instancetype) initWithFrame:(NSRect)frame; 
- (instancetype) initWithFrame:(NSRect)frame scaling:(LLViewScale *)histScale;
- (void)removeAllPlots;
- (void)setColor:(NSColor *)newColor forPlot:(long)plotIndex;
- (void)setHighlightPlot:(BOOL)state;
- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue;
- (void)setNeedsDisplayOnMainThread:(BOOL)state;
- (void)setTitle:(NSString *)string;
- (void)setXAxisLabel:(NSString *)label;
- (void)setXAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setXMin:(float)xMin xMax:(float)xMax;
- (void)setYAxisLabel:(NSString *)label;
- (void)setYAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setYMin:(float)yMin yMax:(float)yMax;

@end
