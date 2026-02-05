//
//  LLProgressIndicator.h
//  Lablib
//
//  Created by John Maunsell on 3/28/06.
//  Copyright 2006-2023 All rights reserved.
//

@import AppKit;

@interface LLProgressIndicator : NSWindowController {

}

@property (readonly) BOOL cancelled;
@property (retain) IBOutlet NSTextField *message;
@property (readonly) BOOL needsUpdate;
@property (retain) IBOutlet NSProgressIndicator *indicator;

- (IBAction)cancel:(id)sender;
- (void)close;
- (void)setDoubleValue:(double)doubleValue;
- (void)setMaxValue:(double)newMaxValue;
- (void)setMinValue:(double)newMinValue;
- (void)setText:(NSString *)string;
- (void)setTitle:(NSString *)string;

@end
