function setDefaultValues;

global allowedConts;
global allowedContrastFactor;
global allowedOris;
global allowedOverContrasts;
global firstFileName;
global lastFileName;
global requiredN;
global requiredOris;
global requiredConts;
global requiredContrastFactor;
global requiredStimulusMS;
global requiredMaxResponse;
global requiredMinResponse;
global requiredMaxC50;
global requiredMinC50;
global maxPAttend;
global requiredMaxModulation;
global requiredMinModulation;
global requiredMaxPModulation;
global requiredMinBootPAny;                     % check whether a cell pass for any parameter
global requiredMinBootPNone;
global requiredMaxRankSum;
global requiredMinRankSum;
global requiredRankSign;
global requiredCountStartMS;
global requiredCountStopMS;
global testData;
global condition;
global requiredSPhase;


condition = 'a';

% Test data
if (condition == 't')
    testData = true;
    firstFileName = [];
    lastFileName = [];
    allowedOris = [4 4 2];
    allowedConts = [5 12 12];
    allowedContrastFactor = [4 1.5874 1.5874];
    allowedOverContrasts = [0 1 1];             % values with maximum conts must have overContrast
    requiredN = [20, 12, 12];

% Combined Data
elseif (condition == 'b')
    testData = false;
    firstFileName = ['waa'];
    lastFileName = ['wpz'];
    allowedOris = [4 4 2];
    allowedConts = [5 12 12];
    allowedContrastFactor = [4 1.5874 1.5874];
    allowedOverContrasts = [0 1 1];             % values with maximum conts must have overContrast
    requiredN = [20, 12, 12];

% Porthos Data
elseif (condition == 'p')
    testData = false;
    firstFileName = 'wpa';
    lastFileName = 'wpz';
    allowedOris = [4];
    allowedConts = [5];
    allowedContrastFactor = [4];
    allowedOverContrasts = [0];             % values with maximum conts must have overContrast
    requiredN = [20];

% Artamis Data
elseif (condition == 'a')
    testData = false;
    firstFileName = 'wadaa00';
    lastFileName = 'wadaa00';
    allowedOris = [4 2];
    allowedConts = [12 12];
    allowedContrastFactor = [1.5874 1.5874];
    allowedOverContrasts = [1 1];             % values with maximum conts must have overContrast
    requiredN = [12, 12];

% Adaptation Data
elseif (condition == 'd')
    testData = false;
    firstFileName = 'waa';
    lastFileName = 'wpz';
    allowedOris = [1 1 1 1 1];
    allowedConts = [4 4 6 7 12];
    allowedContrastFactor = [10 3.16 2 2.5 1.59];
    allowedOverContrasts = [1 0 0 0 1];             
    requiredN = [20 20 20 20 20];
    requiredSPhase = [0 0 0 0 0];

% Reynolds Data
elseif (condition == 'r')
    testData = false;
    firstFileName = 'waa';
    lastFileName = 'wpz';
    allowedOris = [1 1];
    allowedConts = [5 6];
    allowedContrastFactor = [4 2];
    allowedOverContrasts = [0 0];             
    requiredN = [20, 20];
    requiredSPhase = [90 90];


% Reynolds, Latency, and Adaptation Data
elseif (condition == 'x')
    testData = false;
    firstFileName = 'waa';
    lastFileName = 'wpz';
    allowedOris = [1 1 1 1 1 1 1];
    allowedConts = [5 6 4 4 6 12 7];
    allowedContrastFactor = [4 2 10 3.16 2 1.59 2.5];
    allowedOverContrasts = [0 0 1 0 0 1 0];             
    requiredN = [20 20 20 20 20 20 20];
    requiredSPhase = [90 90 0 0 0 0 0];

end



requiredStimulusMS = 100;
maxPAttend = 0.0;                              % statistical p from anova
requiredMinBootPAny = [0.0, 0.0, 0.0, 0.0];     % m, rMax, n, c50 required p statistics
requiredMinBootPNone = [0.0, 0.0, 0.0, 0.0];
requiredMaxRankSum = 0.00;
requiredMinRankSum = 0.00;
requiredRankSign = 0;                           % positive for positive effect, negative similarly, zero for either
requiredMinModulation = 0;
requiredMaxModulation = 0;                      % attentional modulation (0 for no requirement -1.1 for 10% negative modulation)
requiredMinResponse = 0;
requiredMaxResponse = 0;
requiredMaxC50 = 0;                             % required max and min c50 percentage [0:100]
requiredMinC50 = 0;    
requiredCountStartMS = 50;
requiredCountStopMS = 200;
requiredMaxPModulation = 0.00;