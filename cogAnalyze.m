function [center,amplitudeA,FWHM,tuningNorm]=cogAnalyze(respArray,channelReject,nDimAmp)

%%%% cog = Center Of Gravity... 
%%%% compute center of mass where frequency is on a circular domain. This
%%% helps in order to reduce bias towards center when computing preferred
%%% frequency on a linear scale

if ndims(respArray)>=3
    if nargin>=3 && ~isempty(nDimAmp)
        respArray=squeeze(nanmean(respArray,nDimAmp));
    else
        respArray=squeeze(nanmean(respArray,2));
    end
end

%% determine how many channels to compute cog analysis
[~,nCh]=size(respArray);

%% condition the respArray for center of gravity outputs (i.e. center, amplitude, and "tuning")
center=nan(1,nCh);
amplitudeA=nan(1,nCh);
FWHM=nan(1,nCh);
tuningNorm=nan(1,nCh);

for ch=1:nCh
    tempRespArray=squeeze(respArray(:,ch));
    if nargin >=2
        if any(ch==channelReject) || sum(isnan(tempRespArray))==length(tempRespArray)
            continue
        end
    end
    % "DC" compensation
    magDC=min(tempRespArray,[],'all','omitnan');
    tempRespArray=tempRespArray-magDC;
    
    
    angles=(0:length(tempRespArray)-1)/(length(tempRespArray))*(2*pi);
    cogX=tempRespArray'.*cos(angles);
    cogY=tempRespArray'.*sin(angles);
    meanCogX=sum(cogX)/length(angles);
    meanCogY=sum(cogY)/length(angles);
    if meanCogX<0
        cogAngle=atan(abs(meanCogX)/abs(meanCogY));
        cogAngle=cogAngle+pi/2;
    else
        cogAngle=atan(abs(meanCogY)/abs(meanCogX));
    end
    if meanCogY<0
        cogAngle=2*pi-cogAngle;
    end
    amplitudeA(ch)=sqrt((meanCogX)^2+(meanCogY)^2)+magDC;

    center(ch)=cogAngle/(2*pi)*length(tempRespArray)+1;
    if center(ch)>length(tempRespArray)
        if center(ch)>length(tempRespArray)+0.5
            center(ch)=1;
        else
            center(ch)=length(tempRespArray);
        end
    end
    tuningNorm(ch)=sqrt(meanCogX^2+meanCogY^2);
    tempAmp=max(tempRespArray);
    FWHM(ch)=length(find(tempRespArray>=tempAmp/2));
end
