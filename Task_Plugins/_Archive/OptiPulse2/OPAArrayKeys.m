//
//  OPAArrayKeys.m
//  OptiPulse2
//
//  Created by John Maunsell on 4/7/18.
//

#import "OPA.h"
#import "OPAArrayKeys.h"

@implementation OPAArrayKeys

- (instancetype)initWithType:(StimType)stimType;
{
    if ((self = [super init]) != nil) {
        switch (stimType) {
            case kGaborType:
            default:
                _arrayKey = kOPAGaborArrayKey;
                _countKey = kOPAContrastsKey;
                _maxKey = kOPAMaxContrastPCKey;
                _minKey = kOPAMinContrastPCKey;
                _scaleKey = kOPAContrastScaleKey;
                break;
            case kLEDType:
                _arrayKey = kOPALEDArrayKey;
                _countKey = kOPAPowersKey;
                _maxKey = kOPAMaxPowerMWKey;
                _minKey = kOPAMinPowerMWKey;
                _scaleKey = kOPAPowerScaleKey;
                break;
        }
    }
    return self;
}

@end
