//
// LLObserverKeys.m
// Copyright 2018-2026 All rights reserved.
//
// Intended to standardize and simplify adding and removing LLTaskPlugin as an observer of key values.  Eventually
// this class might want to maintain a dictionary of what is and is not observed, but we really shouldn't need that
// if this class is used correctly.

#import <AppKit/AppKit.h>

#import <Lablib/LLObserverKeys.h>

@implementation LLObserverKeys

- (void)addObserver:(id)observer forKeyArray:(NSArray *)keyArray;
{
    [self addObserver:observer forKeyArray:keyArray alreadyLocked:NO];
}

- (void)addObserver:(id)observer forKeyArray:(NSArray *)keyArray alreadyLocked:(BOOL)preLocked;
{
    long index;

    if (!preLocked) {
        [self.observerLock lock];
    }
    for (index = 0; index < keyArray.count; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:observer
              forKeyPath:[NSString stringWithFormat:@"values.%@", keyArray[index]]
              options:NSKeyValueObservingOptionNew context:nil];
    }
    [self.observerLock unlock];

}

- (void)addObserver:(id)observer forKey:(NSString *)keyPath alreadyLocked:(BOOL)preLocked;
{
    if (!preLocked) {
        [self.observerLock lock];
    }
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:observer
        forKeyPath:[NSString stringWithFormat:@"values.%@", keyPath]
        options:NSKeyValueObservingOptionNew context:nil];
    [self.observerLock unlock];
}

- (void)addObserver:(id)observer forKey:(NSString *)keyPath;
{
    [self addObserver:observer forKey:keyPath alreadyLocked:NO];
}

- (void)addObserver:(id)observer forKeys:(NSString **)keyPaths alreadyLocked:(BOOL)preLocked;
{
    long index;

    if (!preLocked) {
        [self.observerLock lock];
    }
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:observer
                                                  forKeyPath:[NSString stringWithFormat:@"values.%@", keyPaths[index]]
                                                  options:NSKeyValueObservingOptionNew context:nil];
    }
    [self.observerLock unlock];
}

- (void)addObserver:(id)observer forKeys:(NSString **)keyPaths;
{
    [self addObserver:(id)observer forKeys:(NSString **)keyPaths alreadyLocked:NO];
}

- (instancetype)init;
{
    if (self = [super init]) {
        _observerLock = [[NSLock alloc] init];
    }
    return self;
}

- (void)removeObserver:(id)observer forKeyArray:(NSArray *)keyArray;
{
    [self removeObserver:observer forKeyArray:keyArray leaveLocked:NO];
}

- (void)removeObserver:(id)observer forKeyArray:(NSArray *)keyArray leaveLocked:(BOOL)keepLock;
{
    long index;

    [self.observerLock lock];
    for (index = 0; index < keyArray.count; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:observer
                    forKeyPath:[NSString stringWithFormat:@"values.%@", keyArray[index]]];
    }
    if (!keepLock) {
        [self.observerLock unlock];
    }
}

- (void)removeObserver:(id)observer forKeys:(NSString **)keyPaths leaveLocked:(BOOL)keepLock;
{
    long index;

    [self.observerLock lock];
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:observer
                        forKeyPath:[NSString stringWithFormat:@"values.%@", keyPaths[index]]];
    }
    if (!keepLock) {
        [self.observerLock unlock];
    }
}

- (void)removeObserver:(id)observer forKeys:(NSString **)keyPaths;
{
    [self removeObserver:observer forKeys:keyPaths leaveLocked:NO];
}

- (void)removeObserver:(id)observer forKey:(NSString *)keyPath leaveLocked:(BOOL)keepLock;
{
    [self.observerLock lock];
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:observer
                                        forKeyPath:[NSString stringWithFormat:@"values.%@", keyPath]];
    if (!keepLock) {
        [self.observerLock unlock];
    }
}

- (void)removeObserver:(id)observer forKey:(NSString *)keyPath;
{
    [self removeObserver:observer forKey:keyPath leaveLocked:NO];
}

@end
