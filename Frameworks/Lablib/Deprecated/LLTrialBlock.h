//
//  LLTrialBlock.h
//  Lablib
//
//  Created by John Maunsell on Sat Dec 27 2003.
//  Copyright 2003-2023. All rights reserved.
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
@property (readonly) long currentTrialIndex;
@property (readonly) long nextTrialIndex;
@property (readonly) long trialsDoneCurrentBlock;
@property (readonly) long trialsPerBlock;
@property (readonly) long trialsRemaining;
@property (readonly) long trialsRemainingCurrentBlock;

- (void)reset;
- (void)setTrialCount:(long)count;
- (void)setTriesCount:(long)count;
- (instancetype)initWithTrialCount:(long)trialNum triesCount:(long)repeats blockCount:(long)blockCount;
- (void)newBlock;
- (void)countCurrentTrial:(BOOL)correct;

@end
