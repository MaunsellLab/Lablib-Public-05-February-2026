//
//  LLRDKProbData.h
//  Lablib
//
//  Created by John Maunsell on 11/3/25.
//

#ifndef LLRDKProbData_h
#define LLRDKProbData_h

#import <AppKit/AppKit.h>
#import <Lablib/LLDotFuncStep.h>

@interface LLRDKProbData : NSObject {
}

@property (strong, readonly) NSPointerArray *dotDesc;
@property (nonatomic, readonly) long numExcess;     // number of excess dots
@property float prob;                               // probability for this set of dots
@property long numDirs;                             // number of directions assigned this probability
@property long numDots;                             // number of dots associated with this probability
@property long numRDKDots;                          // number of dots in the entire RDK
@property long numToMove;                           // number of dots that need to be moved

- (BOOL)dirAtIndex:(long)i;
- (void)doCounts:(float *)dirProbs allDots:(NSData *)allDotDesc;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithProb:(float)theProb numRDKDots:(long)numTotalDots;
- (void)setDir:(BOOL)val atIndex:(long)i;
- (void)setDirsFromBuffer:(const BOOL [kNumDegBins])buf;

@end


#endif /* LLRDKProbData_h */
