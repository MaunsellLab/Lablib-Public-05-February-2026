//
//  LLPluginDefaults.h
//  Lablib
//
//  Created by John Maunsell on June 9, 2017.
//  Copyright 2017-2023. All rights reserved.
//

@import AppKit;
@interface LLPluginDefaults : NSObject {

    NSString *domainName;
}

- (instancetype)initWithPluginName:(NSString *)name;
- (void)registerDefaults:(NSDictionary *)dictionary;

@end

