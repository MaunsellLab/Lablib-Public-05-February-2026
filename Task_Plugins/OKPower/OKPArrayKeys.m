//
// OKPArrayKeys.m
// OKPower
//
// Copyright 2018-2026 All rights reserved.
//

#import "OKP.h"
#import "OKPArrayKeys.h"

@implementation OKPArrayKeys

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        _arrayKey = kOKPGaborArrayKey;
        _countKey = kOKPContrastsKey;
        _maxKey = kOKPMaxContrastPCKey;
        _minKey = kOKPMinContrastPCKey;
        _scaleKey = kOKPContrastScaleKey;
    }
    return self;
}

@end
