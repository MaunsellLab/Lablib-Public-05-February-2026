//
// LLPluginDefaults.m
// Lablib
//
// Copyright 2017-2025. All rights reserved.
//

#import <Lablib/LLPluginDefaults.h>

@implementation LLPluginDefaults

- (NSArray *)arrayForKey:(NSString *)defaultName;
{
	NSArray *array;
	
	array = [[NSUserDefaults standardUserDefaults] arrayForKey:defaultName];
	return array;
}

- (BOOL)boolForKey:(NSString *)defaultName;
{
	BOOL value;
	
	value = [[NSUserDefaults standardUserDefaults] boolForKey:defaultName];
	return value;
}

- (NSData *)dataForKey:(NSString *)defaultName;
{
	NSData *data;
	
	data = [[NSUserDefaults standardUserDefaults] dataForKey:defaultName];
	return data;
}

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] removeSuiteNamed:domainName];
}

- (NSDictionary *)dictionaryForKey:(NSString *)defaultName;
{
	NSDictionary *dictionary;
	
	dictionary = [[NSUserDefaults standardUserDefaults] dictionaryForKey:defaultName];
	return dictionary;
}

- (float)floatForKey:(NSString *)defaultName;
{
	float value;
	
	value = [[NSUserDefaults standardUserDefaults] floatForKey:defaultName];
	return value;
}

- (instancetype)init;
{
	if ((self = [super init]) != nil) {
        domainName = @"org.lablib.knot.unnamed";
	}
	return self;
}

- (instancetype)initWithPluginName:(NSString *)name;
{
	if ((self = [super init]) != nil) {
        domainName = [NSString stringWithFormat:@"org.lablib.knot.%@", name];
        [[NSUserDefaults standardUserDefaults] addSuiteNamed:domainName];
	}
	return self;
}

- (NSInteger)integerForKey:(NSString *)defaultName;
{
	int value;
	
	value = (int)[[NSUserDefaults standardUserDefaults] integerForKey:defaultName];
	return value;
}

- (id)objectForKey:(NSString *)defaultName;
{
	id object;
	
	object = [[NSUserDefaults standardUserDefaults] objectForKey:defaultName];
	return object;
}

- (BOOL)objectIsForcedForKey:(NSString *)key;
{
	BOOL result;
	
	result = [[NSUserDefaults standardUserDefaults] objectIsForcedForKey:key];
	return result;
}

- (void)registerDefaults:(NSDictionary *)dictionary;
{
    [[NSUserDefaults standardUserDefaults] setPersistentDomain:dictionary forName:domainName];
}

- (void)removeObjectForKey:(NSString *)defaultName;
{
	[[NSUserDefaults standardUserDefaults] removeObjectForKey:defaultName];
}

- (void)setBool:(BOOL)value forKey:(NSString *)defaultName;
{
	[[NSUserDefaults standardUserDefaults] setBool:value forKey:defaultName];
}

- (void)setFloat:(float)value forKey:(NSString *)defaultName;
{
	[[NSUserDefaults standardUserDefaults] setFloat:value forKey:defaultName];
}

- (void)setInteger:(NSInteger)value forKey:(NSString *)defaultName;
{
	[[NSUserDefaults standardUserDefaults] setInteger:value forKey:defaultName];
}

- (void)setObject:(id)value forKey:(NSString *)defaultName;
{
	[[NSUserDefaults standardUserDefaults] setObject:value forKey:defaultName];
}

- (NSArray *)stringArrayForKey:(NSString *)defaultName;
{
	return [[NSUserDefaults standardUserDefaults] stringArrayForKey:defaultName];
}

- (NSString *)stringForKey:(NSString *)defaultName;
{
	return [[NSUserDefaults standardUserDefaults] stringForKey:defaultName];
}

@end
