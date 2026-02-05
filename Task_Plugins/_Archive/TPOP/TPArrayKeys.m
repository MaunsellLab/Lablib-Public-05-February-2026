//
//  TPArrayKeys.m
//  TPOP
//
//  Created by John Maunsell on 4/7/18.
//

#import "TPArrayKeys.h"
#import "TP.h"

@implementation TPArrayKeys

- (instancetype)initWithType:(long)stimType;
{
    if ((self = [super init]) != nil) {
        switch (stimType) {
            case kVisual:
            default:
                _arrayKey = kTPVisualArrayKey;
                _countKey = kTPContrastsKey;
                _maxKey = kTPMaxContrastPCKey;
                _minKey = kTPMinContrastPCKey;
                _scaleKey = kTPContrastScaleKey;
               break;
            case kOnePhoton:
                _arrayKey = kTP1PArrayKey;
                _countKey = kTPPowersKey;
                _maxKey = kTPMaxPowerMWKey;
                _minKey = kTPMinPowerMWKey;
                _scaleKey = kTPPowerScaleKey;
                break;
        }
    }
    return self;
}

@end
