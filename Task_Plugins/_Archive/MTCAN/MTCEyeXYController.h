//
//  MTCEyeXYController.h
//  MTCAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCStateSystem.h"
#import <Lablib/LLDrawable.h>
#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLEyeXYView.h>

@interface MTCEyeXYController : NSWindowController <LLDrawable> {

@private
    NSBezierPath            *calBezierPath[kEyes];
    NSColor                 *calColor;
    NSPoint                 currentEyeDeg[kEyes];
     NSAffineTransform      *degToUnits[kEyes];
    NSMutableData           *eyeXSamples[kEyes];
    NSMutableData           *eyeYSamples[kEyes];
    NSRect                  eyeWindowRectDeg;
    NSColor                 *fixWindowColor;
    BOOL                    inTrial;
    NSAffineTransform       *unitsToDeg[kEyes];
  
    IBOutlet LLEyeXYView    *eyePlot;
    IBOutlet NSScrollView   *scrollView;
    IBOutlet NSSlider       *slider;
    IBOutlet NSPanel        *optionsSheet;
    TrialDesc               trial;
    EyeWindowData           responseWindowData[kNumLocations];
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
