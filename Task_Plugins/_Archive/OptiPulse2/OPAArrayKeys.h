//
//  OPAArrayKeys.h
//  OptiPulse2
//
//  Created by John Maunsell on 4/7/18.
//

@interface OPAArrayKeys : NSObject

@property (strong) NSString *arrayKey;
@property (strong) NSString *countKey;
@property (strong) NSString *maxKey;
@property (strong) NSString *minKey;
@property (strong) NSString *scaleKey;

- (instancetype)initWithType:(StimType)stimType;

@end
