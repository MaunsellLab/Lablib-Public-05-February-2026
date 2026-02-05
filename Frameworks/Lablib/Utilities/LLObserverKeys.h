//
// LLObserverKeys.h
//
// Copyright 2018-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLObserverKeys : NSObject {

}

@property (retain) NSLock *observerLock;

- (void)addObserver:(id)observer forKeyArray:(NSArray *)keyArray;
- (void)addObserver:(id)observer forKeyArray:(NSArray *)keyArray alreadyLocked:(BOOL)preLocked;
- (void)addObserver:(id)observer forKey:(NSString *)keyPath alreadyLocked:(BOOL)preLocked;
- (void)addObserver:(id)observer forKey:(NSString *)keyPath;
- (void)addObserver:(id)observer forKeys:(NSString **)keyPaths alreadyLocked:(BOOL)preLocked;
- (void)addObserver:(id)observer forKeys:(NSString **)keyPaths;
- (void)removeObserver:(id)observer forKeyArray:(NSArray *)keyArray;
- (void)removeObserver:(id)observer forKeyArray:(NSArray *)keyArray leaveLocked:(BOOL)keepLock;
- (void)removeObserver:(id)observer forKey:(NSString *)keyPath leaveLocked:(BOOL)keepLock;
- (void)removeObserver:(id)observer forKey:(NSString *)keyPath;
- (void)removeObserver:(id)observer forKeys:(NSString **)keyPaths leaveLocked:(BOOL)keepLock;
- (void)removeObserver:(id)observer forKeys:(NSString **)keyPaths;

@end

#import <AppKit/AppKit.h>
