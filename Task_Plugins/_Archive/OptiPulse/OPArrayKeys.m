//
//  OPArrayKeys.m
//  OptiPulse
//
//  Created by John Maunsell on 4/7/18.
//

#import "OPArrayKeys.h"

@implementation OPArrayKeys

- (instancetype)initWithType:(StimType)stimType;
{
    if ((self = [super init]) != nil) {
        switch (stimType) {
            case kGaborType:
            default:
                _arrayKey = kOPGaborArrayKey;
                _countKey = kOPContrastsKey;
                _maxKey = kOPMaxContrastPCKey;
                _minKey = kOPMinContrastPCKey;
                _scaleKey = kOPContrastScaleKey;
                break;
            case kLEDType:
                _arrayKey = kOPLEDArrayKey;
                _countKey = kOPPowersKey;
                _maxKey = kOPMaxPowerMWKey;
                _minKey = kOPMinPowerMWKey;
                _scaleKey = kOPPowerScaleKey;
                break;
            case kDelayType:
                _arrayKey = kOPOpticalArrayKey;
                _countKey = kOPDelaysKey;
                _maxKey = kOPMaxDelayMSKey;
                _minKey = kOPMinDelayMSKey;
                _scaleKey = nil;
                break;
        }
    }
    return self;
}

@end
