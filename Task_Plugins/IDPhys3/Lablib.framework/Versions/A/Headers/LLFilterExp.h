//
//  LLFilterExp.h
//  Lablib
//
//  Created by John Maunsell on 10/21/08.
//  Copyright 2008-2023 JHRM. All rights reserved.
//

@import AppKit;

@interface LLFilterExp : NSObject {
    
    long    dataBytes;
    double    filterValue;
    double    stepWeight;

}

- (NSData *)filteredValues:(NSData *)inData;
- (void)reset;
- (void)setDataBytes:(long)newDataBytes;
@property double stepWeight;

@end
