//
// LLNIDAQConfigure.h
// Lablib
//
// Copyright 2020-2025 All rights reserved.
//

#import <Lablib/LLDataDevice.h>

@interface LLNIDAQConfigure : NSObject {

}

@property IBOutlet NSWindow *settingsWindow;

- (void)configure;
- (id)init NS_UNAVAILABLE;
- (instancetype)init:(LLDataDevice *)nidaqDataDevice;

@end
