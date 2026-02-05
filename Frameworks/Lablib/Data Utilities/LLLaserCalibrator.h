//
// LLLaserCalibrator.h
// Lablib
//
// Copyright 2008-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLLaserCalibrator : NSWindowController <NSWindowDelegate> {

    IBOutlet NSArrayController    *arrayController;
    IBOutlet NSTableView        *calibrationTable;
    NSArray                        *sortArray;
    NSUserDefaults                *taskDefaults;
}

@property (readonly) float maximumMW;
@property (readonly) float minimumMW;

- (float)calibratedValueFor:(float)inputMW;
- (void)doDialog;
- (void)getValuesForCalibrationIndex:(long)index voltagePtr:(float *)pV mWPtr:(float *)pMW;
- (IBAction)insertRow:(id)sender;
- (IBAction)ok:(id)sender;
- (void)setDefaults:(NSUserDefaults *)newDefaults;

@end
