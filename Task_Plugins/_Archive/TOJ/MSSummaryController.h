//
//  MSSummaryController.h
//  Experiment
//
//  Created by John Maunsell on Fri Apr 11 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MS.h"
#import "MSStateSystem.h"

@interface MSSummaryController : LLScrollZoomWindow {

    double				accumulatedRunTimeS;
//    NSSize				baseMaxContentSize;
//	float				baseContentViewWidthPix;				// original width of view frame (and bounds)
    long				blockLimit;
    long				blocksDone;
	long				dayComputer;			// Count of trials with computer certification errors
	//long				dayEOTs[kEOTTypes];
	long				dayEOTs[kEOTTypesTotal];
    long				dayEOTTotal;
	long                sessionTrialsDone;
    long 				eotCode;
    NSDictionary		*fontAttr;
    NSDictionary		*labelFontAttr;
    NSDictionary		*leftFontAttr;
	long 				lastEOTCode;
    double				lastStartTimeS;
    BOOL				newTrial;
	long				recentComputer;			// Count of trials with computer certification errors
//  long				recentEOTs[kEOTTypes];
	long				recentEOTs[kEOTTypesTotal];
    long				recentEOTTotal;
    NSSize				staticWindowFrame;
	StimParams			stimParams[kStimTypes];
    long 				taskMode;
	TrialDesc			trial;
	Parameters			myParameters;
    long				trialsDoneThisBlock;

    IBOutlet			LLEOTView *dayPlot;
    IBOutlet			LLEOTHistoryView *eotHistory;
    IBOutlet			NSTableView *percentTable;
    IBOutlet			LLEOTView *recentPlot;
    IBOutlet			NSTableView *trialTable;
}

//- (IBAction)changeZoom:(id)sender;
- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
//- (void)positionZoomButton;
//- (void)setScaleFactor:(double)factor;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
