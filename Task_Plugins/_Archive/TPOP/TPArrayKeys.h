//
//  TPArrayKeys.h
//  TPOP
//
//  Created by John Maunsell on 4/7/18.
//

#import "TP.h"

@interface TPArrayKeys : NSObject

@property (strong) NSString *arrayKey;
@property (strong) NSString *countKey;
@property (strong) NSString *maxKey;
@property (strong) NSString *minKey;
@property (strong) NSString *scaleKey;

- (instancetype)initWithType:(long)stimType;

@end
