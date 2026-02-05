//
//  LLPhotodiodeTest.h
//  Lablib
//
//  Created by John Maunsell on 9/2/21.
//

@import AppKit;

#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLSockets.h>
#import <Lablib/LLVisualStimController.h>

NS_ASSUME_NONNULL_BEGIN

@interface LLPhotodiodeTest : NSWindowController {
    
}

@property IBOutlet NSButton     *closeButton;
@property IBOutlet NSTextField  *framerateTextField;
@property IBOutlet NSButton     *runStopButton;

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithSocket:(LLSockets *)socket  dataController:(LLDataDeviceController *)data visualStimController:(LLVisualStimController *)stim;
- (BOOL)oneShotTest;
- (void)doTests;

@end

NS_ASSUME_NONNULL_END
