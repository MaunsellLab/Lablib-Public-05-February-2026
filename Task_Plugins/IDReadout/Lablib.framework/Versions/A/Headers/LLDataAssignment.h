//
//  LLDataAssignment.h
//  Lablib
//
//  Created by John Maunsell on 12/22/05.
//  Copyright 2005-2023 All rights reserved.
//

@import AppKit;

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
