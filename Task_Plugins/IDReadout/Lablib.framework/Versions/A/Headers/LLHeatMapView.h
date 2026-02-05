//
//  LLHeatMapView.h
//  Lablib
//
//  Created by John Maunsell September 15, 2012.
//  Copyright 2012-2023. All rights reserved.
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
#define leftMarginPix        (kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)
#define kRightMarginPix        (kShadowPix + kHighlightPix + kLLMarginPix + kLabelExtraPix)
#define bottomMarginPix        (kShadowPix + kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)

typedef struct {
    float    minValue;
    float    maxValue;
//    NSColor *color;
} HMRange;

@interface LLHeatMapView : NSView {
    
@protected
    long            dataPoints;                    // length of data array
    LLPlotColors    *defaultColors;
    BOOL            highlightPlot;                // draw a box around the entire plot
    float           maxBin;                        // value of largest plotting bin
    NSMutableArray  *plotColors;
    NSMutableArray  *plotValues;
    long            plotXPoints;
    long            plotYPoints;
    NSString        *title;
    float           textLineHeightPix;
    HMRange         xHighlightRange;
    float           xMaxValue;                  // Values written on the axes
    float           xMinValue;
    HMRange         yHighlightRange;
    float           yMaxValue;
    float           yMinValue;
}

@property (retain) NSArray *plotValues;
@property (nonatomic, assign) long plotXPoints;
@property (nonatomic, assign) long plotYPoints;
@property (nonatomic, retain) LLViewScale *scale;
@property (retain) NSString *title;
@property (retain) NSString *xAxisLabel;
@property (retain) NSColor *xHighlightColor;
@property (nonatomic, assign) float xMaxValue;
@property (nonatomic, assign) float xMinValue;
@property (retain) NSArray *xTickLabels;
@property float xTickSpacing;
@property (retain) NSString *yAxisLabel;
@property (retain) NSColor *yHighlightColor;
@property (nonatomic, assign) float yMaxValue;
@property (nonatomic, assign) float yMinValue;
@property (retain) NSArray *yTickLabels;
@property float yTickSpacing;

- (void)handleScaleChange:(NSNotification *)note;
- (void)initializeWithScale:(LLViewScale *)plotScale;
- (instancetype) initWithFrame:(NSRect)frame; 
- (instancetype) initWithFrame:(NSRect)frame scaling:(LLViewScale *)histScale;
- (void)setHighlightPlot:(BOOL)state;
- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue;
- (void)setTitle:(NSString *)string;

@end
