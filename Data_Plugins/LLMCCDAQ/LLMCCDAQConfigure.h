//
// LLMCCDAQConfigure.h
// Lablib
//
// Copyright 2021-2026 All rights reserved.
//

#import <Lablib/LLDataDevice.h>

@interface LLMCCDAQConfigure : NSObject {

}

@property IBOutlet NSWindow *settingsWindow;
//
- (void)configure;
- (id)init NS_UNAVAILABLE;
- (instancetype)init:(LLDataDevice *)MCCDataDevice;

@end
