//
// OKArrayKeys.m
// OKernel
//
// Copyright 2018-2026 All rights reserved.
//

#import "OK.h"
#import "OKArrayKeys.h"

@implementation OKArrayKeys

- (instancetype)initWithType:(StimType)stimType;
{
    if ((self = [super init]) != nil) {
        switch (stimType) {
            case kGaborType:
            default:
                _arrayKey = kOKGaborArrayKey;
                _countKey = kOKContrastsKey;
                _maxKey = kOKMaxContrastPCKey;
                _minKey = kOKMinContrastPCKey;
                _scaleKey = kOKContrastScaleKey;
                break;
            case kLEDType:
                _arrayKey = kOKLEDArrayKey;
                _countKey = kOKPowersKey;
                _maxKey = kOKMaxPowerMWKey;
                _minKey = kOKMinPowerMWKey;
                _scaleKey = kOKPowerScaleKey;
                break;
        }
    }
    return self;
}

@end
