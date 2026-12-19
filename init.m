function [trainIndexes, predictionLength, predictionIndexes] = init(SN,PN, train, StartTD, EndTD, StartPD, EndPD, useDynEdges)
disp("Init")

stock_name = SN;
load(stock_name);       % Date Open Close High Low

% see train section: if 0 a specified .mat file is loaded
%                    if 1 a new training is done
TRAIN = train;

if (~TRAIN)
    filename = (PN);
    load(filename);
end

% see sequences train section: if 0 a new sequence is grouped every #days = latency
%                              if 1 a new sequence is grouped every day
shiftWindowByOne = 1;

% select training period, date format YYYY-MM-DD
startTrainDate = StartTD;
endTrainDate   = EndTD;
startTrainDateIdx = indexOfDate(Date, startTrainDate);
endTrainDateIdx   = indexOfDate(Date, endTrainDate);
trainIndexes = startTrainDateIdx:endTrainDateIdx;

% select prediction period, date format YYYY-MM-DD 
startPredictionDate = StartPD;
%endPredictionDate   = Date(end);
endPredictionDate   = EndPD;
startPredictionDateIdx = indexOfDate(Date, startPredictionDate);
endPredictionDateIdx   = indexOfDate(Date, endPredictionDate);    
predictionLength = endPredictionDateIdx - startPredictionDateIdx + 1;
predictionIndexes = startPredictionDateIdx:endPredictionDateIdx;

% dynamic edges for discretization: -   if 1, edges are changed accordingly to
%                                       training set
%                                   -   if 0, default values for edges are
%                                       used
useDynamicEdges = useDynEdges;

discretizationPoints = [50 10 10];    % uniform intervals to discretize observed parameters
totalDiscretizationPoints = discretizationPoints(1)*discretizationPoints(2)*discretizationPoints(3);

underlyingStates = 4; % number of hidden states
mixturesNumber = 4;   % number of mixture components for each state
latency = 10;         % days aka vectors in sequence
% Export all initialized/loaded variables to main.m's workspace
vars = who;
for k = 1:numel(vars)
    assignin('caller', vars{k}, eval(vars{k}));
end

end
