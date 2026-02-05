//
// LLPowerCalibrator.h
// Lablib
//
// Copyright 2008-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLPowerCalibrator : NSWindowController <NSWindowDelegate> {

    IBOutlet NSArrayController  *arrayController;
    NSString                    *calibrationFolder;
    long                        entries;
    float                       *mWatts;
    float                       *volts;
}

@property (readonly) BOOL calibrated;
@property (readonly) float maximumMW;
@property (readonly) float maximumV;
@property (readonly) float minimumMW;
@property (readonly) float minimumV;

- (instancetype)initFromFile:(NSURL *)fileURL;
- (float)voltageForMW:(float)targetMW;

@end
