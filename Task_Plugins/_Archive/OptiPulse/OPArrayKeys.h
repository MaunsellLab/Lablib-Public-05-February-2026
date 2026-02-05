//
//  OPArrayKeys.h
//  OptiPulse
//
//  Created by John Maunsell on 4/7/18.
//

#import "OP.h"

@interface OPArrayKeys : NSObject

@property (strong) NSString *arrayKey;
@property (strong) NSString *countKey;
@property (strong) NSString *maxKey;
@property (strong) NSString *minKey;
@property (strong) NSString *scaleKey;

- (instancetype)initWithType:(StimType)stimType;

@end
