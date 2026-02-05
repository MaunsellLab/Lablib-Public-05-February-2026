//
// LLFilterExp.h
// Lablib
//
// Copyright 2008-2026 JHRM. All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLFilterExp : NSObject {
    
    long    dataBytes;
    double    filterValue;
    double    stepWeight;

}

@property double stepWeight;

- (NSData *)filteredValues:(NSData *)inData;
- (void)reset;
- (void)setDataBytes:(long)newDataBytes;

@end
