//
//  OCEyeLinkXYController.h
//  OrientationChange
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStateSystem.h"

#define k16BitTo180Deg       0.00137329

@interface OCEyeLinkXYController : NSWindowController <LLDrawable> {

	NSBezierPath			*calBezierPath[kEyes];
    LLBinocCalibrator       *calibrator;
	NSPoint					currentEyeDeg[kEyes];
	short                   currentPupil[kEyes];
 	NSAffineTransform		*degToUnits[kEyes];
	NSMutableData			*eyeXSamples[kEyes];
	NSMutableData			*eyeYSamples[kEyes];
	NSRect					eyeWindowRectDeg;
	NSColor					*fixWindowColor;
	BOOL					inTrial;
	NSColor					*respWindowColor;
	long					respWindowIndex;
	NSRect					respWindowRectDeg;
	NSLock					*sampleLock;
	TrialDesc				trial;
 	NSRect					wrongWindowRectDeg;
  
    IBOutlet LLEyeXYView 	*eyePlot;
    IBOutlet NSScrollView 	*scrollView;
    IBOutlet NSSlider		*slider;
    IBOutlet NSPanel		*optionsSheet;
}

- (IBAction)centerDisplay:(id)sender;
- (IBAction)changeZoom:(id)sender;
- (IBAction)doOptions:(id)sender;
- (IBAction)endOptionSheet:(id)sender;

- (void)deactivate;
- (long)nextCalibrationPosition:(long)newIndex;
- (void)processEyeSamplePairs;
- (void)setEyePlotValues;
- (void)setScaleFactor:(NSNumber *)number;
- (void)updateCalibration;

@end
