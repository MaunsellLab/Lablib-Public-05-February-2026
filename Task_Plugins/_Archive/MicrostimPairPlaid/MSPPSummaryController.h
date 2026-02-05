//
//  MSPPSummaryController.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPP.h"
#import "MSPPStateSystem.h"

@interface MSPPSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
    long				blockLimit;
    long				blocksDone;
	long				dayComputer;			// Count of trials with computer certification errors
	long				dayEOTs[kEOTTypes];
    long				dayEOTTotal;
    long 				eotCode;
    NSDictionary		*fontAttr;
	long				juiceMS;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
	long 				lastEOTCode;
    double				lastStartTimeS;
    BOOL				newTrial;
	long				recentComputer;			// Count of trials with computer certification errors
    long				recentEOTs[kEOTTypes];
    long				recentEOTTotal;
    NSSize				staticWindowFrame;
	StimParams			stimParams[kStimTypes][kMaxStim];
    long 				taskMode;
	TrialDesc			trial;
    long				trialsDoneThisBlock;

    IBOutlet			LLEOTView *dayPlot;
    IBOutlet			LLEOTHistoryView *eotHistory;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet			NSTableView *trialTable;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
