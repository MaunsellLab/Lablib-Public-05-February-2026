//
//  LLUserDefaults.h
//  Lablib
//
//  Created by John Maunsell on 1/4/05.
//  Copyright 2005-2023 All rights reserved.
//

@import AppKit;

@interface LLUserDefaults : NSUserDefaults {

	NSLock *defaultsLock;
}

@end
