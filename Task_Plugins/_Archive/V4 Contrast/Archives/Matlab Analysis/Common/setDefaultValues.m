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
global requiredModulation;
global requiredCountStartMS;
global requiredCountStopMS;
global testData;

condition = 'b';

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
    firstFileName = [];
    lastFileName = [];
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

% Artemis Data
elseif (condition == 'a')
    testData = false;
    firstFileName = 'waa';
    lastFileName = 'waz';
    allowedOris = [4 2];
    allowedConts = [12 12];
    allowedContrastFactor = [1.5874 1.5874];
    allowedOverContrasts = [1 1];             % values with maximum conts must have overContrast
    requiredN = [12, 12];
end
    
requiredStimulusMS = 100;
maxPAttend = 0.00;
requiredModulation = 0;                     % attentional modulation (0 for no requirement -1.1 for 10% negative modulation)
requiredMinResponse = 0;
requiredMaxResponse = 0;
requiredMaxC50 = 0;
requiredMinC50 = 0;
requiredCountStartMS = 50;
requiredCountStopMS = 200;