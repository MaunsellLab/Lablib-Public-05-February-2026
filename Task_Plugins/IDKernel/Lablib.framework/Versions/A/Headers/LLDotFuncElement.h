//
//  LLDotFuncElement.h
//  Lablib
//
//  Created by John Maunsell on 8/18/23.
//  Copyright 2004-2023 All rights reserved.
//

@import AppKit;

@interface LLDotFuncElement : NSObject {

}

@property long timeMS;              // time of change relative to movie start
@property float coherence;          // fractional coherence [0:1]
@property float speedDPS;           // dot speed deg/s

+ (instancetype)elementWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS;
- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence;
- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS;

@end
