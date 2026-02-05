//
//  LLPowerCalibrator.h
//  Lablib
//
//  Created by John Maunsell on 10/29/08.
//  Copyright 2008-2023 All rights reserved.
//

@import AppKit;

@interface LLPowerCalibrator : NSWindowController <NSWindowDelegate> {

    IBOutlet NSArrayController  *arrayController;
    NSString                    *calibrationFolder;
    long                        entries;
    float                       *mWatts;
    float                       *volts;
}

@property (readonly) BOOL calibrated;

- (instancetype)initFromFile:(NSURL *)fileURL;
//- (instancetype)initWithCalibrationFile:(NSString *)fileName;
@property (readonly) float maximumMW;
@property (readonly) float maximumV;
@property (readonly) float minimumMW;
@property (readonly) float minimumV;
- (float)voltageForMW:(float)targetMW;

@end
