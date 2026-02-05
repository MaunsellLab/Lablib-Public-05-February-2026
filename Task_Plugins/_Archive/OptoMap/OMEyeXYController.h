//
//  OMEyeXYController.h
//  OptoMap Task
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright 2003-2022. All rights reserved.
//

@import AppKit;
#import <Lablib/LLDrawable.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLEyeXYView.h>

@interface OMEyeXYController : NSWindowController <LLDrawable> {

@private
	NSBezierPath			*calBezierPath[kEyes];
	NSPoint					currentEyeDeg[kEyes];
 	NSAffineTransform		*degToUnits[kEyes];
	NSMutableData			*eyeXSamples[kEyes];
	NSMutableData			*eyeYSamples[kEyes];
	NSRect					eyeWindowRectDeg;
	NSColor					*fixWindowColor;
	BOOL					inWindow;
 	NSLock					*sampleLock;
	NSAffineTransform		*unitsToDeg[kEyes];
   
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
- (void)setEyePlotValues;
- (void)setScaleFactor:(double)factor;

@end
