//
//  HAPlotView.h
//
//  Created by Ping Sun on Thue Feb 8 2006.
//  Copyright (c) 2003. All rights reserved.
//


#import <Lablib/LLPlotColors.h>
#import <Lablib/LLViewScale.h>

#define kMaxPlotLines		16
#define kHighlightPix		1
#define kLLMarginPix		2
#define kLabelExtraPix		15						// Extra margin for x tick labels
#define kShadowPix			1
#define kXAxisExtraSpace	0.5

#define topMarginPix		(kHighlightPix + kLLMarginPix + textLineHeightPix)
#define leftMarginPix		(kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)
#define kRightMarginPix		(kShadowPix + kHighlightPix + kLLMarginPix + kLabelExtraPix)
#define bottomMarginPix		(kShadowPix + kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)

/*typedef struct {
    float	minValue;
    float	maxValue;
    NSColor *color;
} AxisHighlight;*/

@interface HAPlotView : NSView {
@protected
    long				dataPoints;					// length of data array
    LLPlotColors		*defaultColors;
    NSMutableArray		*enable;
    BOOL				highlightPlot;				// draw a box around the entire plot
    float				maxBin;						// value of largest plotting bin
    NSMutableArray		*plotColors;
    NSMutableArray		*plotValues;
    long 				plotPoints;					// number of points to plot
    LLViewScale			*scale;						// Leave the scaling accessible
    NSString			*title;
    float				textLineHeightPix;
    BOOL				useXDisplayValues;
    BOOL				useYDisplayValues;
    NSString			*xAxisLabel;
    AxisHighlight 		xHighlight;
    float				xMaxDisplayValue;			// Values written on the axes
    float				xMinDisplayValue;
    NSArray				*xTickLabels;
    float				xTickSpacing;
    NSString			*yAxisLabel;						
    AxisHighlight 		yHighlight;
    float				yMaxDisplayValue;						
    float				yMinDisplayValue;						
    NSArray				*yTickLabels;
    float				yTickSpacing;
	BOOL				hidden;
	BOOL				linePlotted[kMaxPlotLines];
}

- (void)addPlot:(NSArray *)values plotColor:(NSColor *)color;
- (void)disableAll;
- (void)enableAll;
- (void)handleScaleChange:(NSNotification *)note;
- (void)initializeWithScale:(LLViewScale *)plotScale;
- (id) initWithFrame:(NSRect)frame; 
- (id) initWithFrame:(NSRect)frame scaling:(LLViewScale *)histScale; 
- (LLViewScale *)scale;
- (void)setHighlightPlot:(BOOL)state;
- (void)setHighlightXRangeColor:(NSColor *)color; 
- (void)setHighlightXRangeFrom:(float)minValue to:(float)maxValue;
- (void)setHighlightYRangeColor:(NSColor *)color; 
- (void)setHighlightYRangeFrom:(float)minValue to:(float)maxValue;
- (void)setPoints:(long)binsToPlot;
- (void)setScale:(LLViewScale *)newScale;
- (void)setTitle:(NSString *)string;
- (void)setXAxisLabel:(NSString *)label;
- (void)setXAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setXAxisTickSpacing:(float)spacing;
- (void)setXMin:(float)xMin xMax:(float)xMax;
- (void)setYAxisLabel:(NSString *)label;
- (void)setYAxisTickLabels:(NSArray *)tickLabelArray;
- (void)setYAxisTickSpacing:(float)spacing;
- (void)setYMin:(float)yMin yMax:(float)yMax;
- (void)hide:(BOOL)state;
- (void)linePlot:(short)lineIndex state:(BOOL)state;

@end
