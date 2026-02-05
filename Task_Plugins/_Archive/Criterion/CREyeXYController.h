//
//  CREyeXYController.h
//  Criterion
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CRStateSystem.h"

enum {kFixWindow, kRespWindow, kWrongWindow, kEyeWindows};
                                                   
@interface CREyeXYController : NSWindowController <LLDrawable> {

	NSBezierPath			*calBezierPath[kEyes];
	NSPoint					currentEyeDeg[kEyes];
 	NSAffineTransform		*degToUnits[kEyes];
    NSRect                  eyeWindowDegRects[kEyeWindows];
	NSMutableData			*eyeXSamples[kEyes];
	NSMutableData			*eyeYSamples[kEyes];
	NSColor					*fixWindowColor;
	BOOL					inTrial;
	BOOL					inWindow[kEyeWindows];
	NSColor					*respWindowColor;
	long					respWindowIndex;
	NSLock					*sampleLock;
    BOOL                    targetOn;
	TrialDesc				trial;
 	NSAffineTransform		*unitsToDeg[kEyes];
 	NSRect					wrongWindowRectDeg;
   
    IBOutlet LLEyeXYView 	*eyePlot;
    IBOutlet NSNumberFormatter *filterFormatter;
    IBOutlet NSScrollView 	*scrollView;
    IBOutlet NSSlider		*slider;
    IBOutlet NSPanel		*optionsSheet;
}

- (IBAction)centerDisplay:(id)sender;
- (IBAction)changeZoom:(id)sender;
- (IBAction)doOptions:(id)sender;
- (IBAction)endOptionSheet:(id)sender;

- (void)deactivate;
- (void)processEyeSamplePairs:(long)eyeIndex;
- (void)setEyePlotValues;
- (void)setScaleFactor:(double)factor;
- (void)updateEyeCalibration:(long)eyeIndex eventData:(NSData *)eventData;

@end
