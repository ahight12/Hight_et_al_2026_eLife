function highGamma=extractHighGamma(data,Fs,decimateScale)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% Design the filter for extracting high-gamma (from Norman-Haignere %%%
%%% et al., Mesagrani lab) %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
filterOrder=6;
highGamma_lowerCutoff=70;
highGamma_upperCutoff=140;
[b,a]=butter(filterOrder/2,[highGamma_lowerCutoff,highGamma_upperCutoff]/(Fs/2),'bandpass'); 

nChannels=size(data,2);
% determine the parameters for computing spectrogram

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% create a moving window of duration 20 ms %%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
winSizeAvgPower=20;    % (in ms) the moving window average for the high-gamma channel
if nargin>=3
    movingWindow=ones(1,round(winSizeAvgPower/1000*(Fs/decimateScale)));
    movingWindow=[zeros(1,length(movingWindow)-1),movingWindow];
else
    movingWindow=ones(1,round(winSizeAvgPower/1000*Fs));
    movingWindow=[zeros(1,length(movingWindow)-1),movingWindow];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% go through and apply bandpass filter for each channel %%%
%%% while removing data that is 5*larger then 90th %ile %%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
for i=nChannels:-1:1
    %bandpass filter for extracting high gamma energy (envelope)
    tempData=abs(filtfilt(b,a,data(:,i)));  % band-pass filter for high-gamma channel, see filter "d" details above
    % artifact rejection, based on Norman-Haignere et al. 
    sortedData=sort(tempData);
    percentile90=sortedData(round(0.9*length(sortedData)));
    flag=0;
    tt=1;
    while ~flag
        if tempData(tt)>5*percentile90
            for ww=1:length(tempData)
                if tt+ww>length(tempData)
                    tempData(tt:end)=tempData(tt-1);
                    tt=length(tempData)+1;flag=1;
                elseif tempData(tt+ww)<=5*percentile90
                    interpPoints=[tempData(tt-1),tempData(tt+ww)];
                    tempData(tt:tt+ww-1)=interp1([0,1],interpPoints,(1/(ww+1):1/(ww+1):1-1/(ww+1)));
                    tt=tt+ww+1;
                end
            end
        else
            tt=tt+1;
        end
        if tt>length(tempData)
            flag=1;
        end
    end
    if nargin >=3 && ~isempty(decimateScale)
        tempData=decimate(tempData,decimateScale);
    end
    highGamma(:,i)=conv(squeeze(tempData.^2),movingWindow,'same');  % moving window average
end