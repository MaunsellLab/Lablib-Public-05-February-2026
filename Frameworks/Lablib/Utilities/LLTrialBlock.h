//
//  LLTrialBlock.h
//  Lablib
//
//  Created by John Maunsell on Sat Dec 27 2003.
//  Copyright 2003-2022. All rights reserved.
//

@import AppKit;

@interface LLTrialBlock : NSObject {

@protected
    long            blocks;                // number of blocks to do
    long            blocksDone;            // number of blocks completed
    long            currentTrialIndex;
    long            triesCount;
    long            trialsPerBlock;
    long            trialsRemainingCurrentBlock;
    long            *trials;
}

@property long blocks;
@property (readonly) long blocksDone;
@property (readonly) long blocksRemaining;
- (void)countCurrentTrial:(BOOL)correct;
@property (readonly) long currentTrialIndex;
- (instancetype)initWithTrialCount:(long)trialNum triesCount:(long)repeats blockCount:(long)blockCount;
- (void)newBlock;
@property (readonly) long nextTrialIndex;
- (void)reset;
- (void)setTrialCount:(long)count;
- (void)setTriesCount:(long)count;
@property (readonly) long trialsDoneCurrentBlock;
@property (readonly) long trialsPerBlock;
@property (readonly) long trialsRemaining;
@property (readonly) long trialsRemainingCurrentBlock;

@end
