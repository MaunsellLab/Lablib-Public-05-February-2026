//
// LLPlotView.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLPlotColors.h>
#import <Lablib/LLViewScale.h>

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
    float           textLineHeightPix;
    BOOL            useXDisplayValues;
    BOOL            useYDisplayValues;
    AxisHighlight   xHighlight;
    NSArray         *xTickLabels;
    AxisHighlight   yHighlight;
    NSArray         *yTickLabels;
}

@property (strong) NSString *name;                              // for debugging
@property BOOL noErrorBars;
@property BOOL noLines;
@property BOOL noMarkers;
@property long numPoints;
@property (strong, nonatomic) LLViewScale *scale;
@property (strong) NSString *title;
@property (strong) NSString *xAxisLabel;
@property float xAxisTickSpacing;
@property (strong) NSColor *xHighlightColor;
@property (strong) NSMutableArray *xHighlights;                // array of x highlight regions
@property (readonly) float xMaxDisplayValue;
@property (readonly) float xMinDisplayValue;
@property (strong) NSString *yAxisLabel;
@property float yAxisTickSpacing;
@property (strong) NSColor *yHighlightColor;
@property (strong) NSMutableArray *yHighlights;                // array of y highlight regions
@property (readonly) float yMaxDisplayValue;
@property (readonly) float yMinDisplayValue;

- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color;
- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color plotWidth:(float)lineWidth;
- (void)addXHighlightXMin:(float)xMin xMax:(float)xMax;
- (void)addYHighlightYMin:(float)yMin yMax:(float)yMax;
- (void)disableAll;
- (void)enableAll;
- (void)handleScaleChange:(NSNotification *)note;
- (void)initializeWithScale:(LLViewScale *)plotScale;
- (instancetype) initWithFrame:(NSRect)frame; 
- (instancetype) initWithFrame:(NSRect)frame scaling:(LLViewScale *)plotScale;
- (void)removeAllPlots;
- (void)setColor:(NSColor *)newColor forPlot:(long)plotIndex;
- (void)setHighlightPlot:(BOOL)state;
- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue;
- (void)setNeedsDisplayOnMainThread:(BOOL)state;
- (void)setTag:(long) newTag;
- (void)setTitle:(NSString *)string;
- (void)setXAxisLabel:(NSString *)label;
- (void)setXAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setXMin:(float)xMin xMax:(float)xMax;
- (void)setYAxisLabel:(NSString *)label;
- (void)setYAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setYMin:(float)yMin yMax:(float)yMax;

@end
