//
// LLUserDefaults.h
// Lablib
//
// Copyright 2005-2025 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLUserDefaults : NSUserDefaults {

	NSLock *defaultsLock;
}

@end
