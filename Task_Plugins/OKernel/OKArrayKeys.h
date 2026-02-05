//
// OKArrayKeys.h
// OKernel
//
// Copyright 2018-2026 All rights reserved.
//

@interface OKArrayKeys : NSObject

@property (strong) NSString *arrayKey;
@property (strong) NSString *countKey;
@property (strong) NSString *maxKey;
@property (strong) NSString *minKey;
@property (strong) NSString *scaleKey;

- (instancetype)initWithType:(StimType)stimType;

@end
