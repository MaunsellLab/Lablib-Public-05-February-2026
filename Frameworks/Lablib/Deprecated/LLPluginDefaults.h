//
// LLPluginDefaults.h
// Lablib
//
// Copyright 2017-2025. All rights reserved.
//

#import <AppKit/AppKit.h>
@interface LLPluginDefaults : NSObject {

    NSString *domainName;
}

- (instancetype)initWithPluginName:(NSString *)name;
- (void)registerDefaults:(NSDictionary *)dictionary;

@end

