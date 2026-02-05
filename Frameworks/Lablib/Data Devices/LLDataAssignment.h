//
// LLDataAssignment.h
// Lablib
//
// Copyright 2005-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLDataAssignment : NSObject {
}

@property long channel;
@property long device;
@property long groupIndex;
@property (retain) NSString *name;
@property long type;

- (instancetype)initWithName:(NSString *)theName channel:(long)theChannel device:(long)theDevice
            type:(long)theType groupIndex:(long)index;

@end
