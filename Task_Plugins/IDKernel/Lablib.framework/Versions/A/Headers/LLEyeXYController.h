//
//  LLEyeXYController.h
//  Lablib
//
//  Copyright 2006-2023 All rights reserved.
//

#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLDrawable.h>
#import <Lablib/LLEyeXYView.h>
#import <Lablib/LLTaskPlugIn.h>

@interface LLEyeXYController : NSWindowController <LLDrawable> {

}

- (void)addEyeWindow:(LLEyeWindow *)newWindow;
- (void)deactivate;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
- (void)processEyeSamplePairs:(long)eyeIndex;
- (void)setEyePlotValues;
- (void)setScaleFactor:(double)factor;
- (void)updateEyeCalibration:(long)eyeIndex eventData:(NSData *)eventData;

- (IBAction)centerDisplay:(id)sender;
- (IBAction)changeZoom:(id)sender;
- (IBAction)doOptions:(id)sender;
- (IBAction)endOptionSheet:(id)sender;

@end
