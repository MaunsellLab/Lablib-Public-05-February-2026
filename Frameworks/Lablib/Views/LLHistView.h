//
// LLHistView.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLViewScale.h>

#define kDefaultBins		50
#define kHighlightPix		1
#define kBinRescaleLimit    30                      // Average counts per bin before an automatic rescale
#define kLLMarginPix		2
#define kLabelExtraPix		15						// Extra margin for x tick labels
#define kShadowPix			1

#define topMarginPix		(kHighlightPix + kLLMarginPix + textLineHeightPix)
#define leftMarginPix		(kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)
#define kRightMarginPix		(kShadowPix + kHighlightPix + kLLMarginPix + kLabelExtraPix)
#define bottomMarginPix		(kShadowPix + kHighlightPix + kLLMarginPix + 2 * textLineHeightPix + kTickHeightPix)

typedef struct {
    float	xMin;
    float	xMax;
    long 	yPix;
} XHistAxisMark;
    
@interface LLHistView : NSView {
	NSMutableArray		*colorArray;
    double				*data;						// pointer to data array
	NSMutableArray		*dataArray;
	NSMutableArray		*enableArray;
    BOOL				highlight;					// whether the histogram view is highlighted
    BOOL				hidden;
    NSColor				*histColor;
    float				maxBin;						// value of largest plotting bin
    LLViewScale			*scale;
    float				textLineHeightPix;
    BOOL				useXDisplayValues;
    BOOL				useYDisplayValues;
    float				xMaxDisplayValue;			// Values written on the axes
    float				xMinDisplayValue;
    float				yMaxDisplayValue;
    float				yMinDisplayValue;
    NSMutableArray		*yUnitArray;					
}

@property BOOL                      autoBinWidth;       // auto adjust binwidth
@property long                      dataLength;         // length of data to plot
@property BOOL                      drawXAxis;
@property BOOL                      drawYAxis;
@property (retain) NSString         *name;
@property long                      plotBins;           // number of bins to plot
@property BOOL                      sumWhenBinning;     // don't divide down rate when binning
@property (retain) NSString         *title;
@property (retain) NSString         *xAxisLabel;
@property (retain) NSArray          *xTickLabels;
@property float                     xTickLabelSpacing;
@property float                     xTickSpacing;
@property (retain) NSString         *yAxisLabel;
@property float                     yScaleFactor;       // scaling factor for y-axis displayed value

- (void)clearAllFills;
- (void)disableAll;
- (void)enableAll;
- (void)fillXAxisFrom:(float)xMin to:(float)xMax heightPix:(long)heightPix color:(NSColor *)color; 
- (void)fillXFrom:(float)xMin to:(float)xMax color:(NSColor *)color; 
- (void)handleScaleChange:(NSNotification *)note;
- (void)hide:(BOOL)state;
- (instancetype)initWithFrame:(NSRect)frame scaling:(LLViewScale *)histScale; 
- (void)replaceColorIndex:(long)index withColor:(NSColor *)color;
- (void)setData:(double *)histData length:(long)histLength color:(NSColor *)color;
- (void)setDisplayXMin:(float)xMin xMax:(float)xMax;
- (void)setDisplayYMin:(float)yMin yMax:(float)yMax;
- (void)setHighlightHist:(BOOL)state;
- (void)setScale:(LLViewScale *)newScaling;
- (void)setYUnit:(double)unitValue;
- (void)setYUnit:(double)unitValue index:(long)index;

@end
