function [channelsResponsive,channelsNonResponsive,trialsAnalyze,trialsReject]=identifyNoisyTrials(data,fs,recordingSites,trialWindows,thresholdRMS,newDataDirectory,trialFolderName,d_ERP_and_HG)

nTrigger=size(trialWindows,1);
nChannels=size(data,2);

channelsResponsive=[];
channelsNonResponsive=[];
for i=nChannels:-1:1
    data(:,i)=filtfilt(d_ERP_and_HG,squeeze(data(:,i)));
end
for i=nChannels:-1:1
    if ~any(recordingSites==i)
        continue
    end
    for nR=nTrigger:-1:1
        tempRMS(nR)=rms(squeeze(data(trialWindows(nR,1):trialWindows(nR,2),i)));
    end
    if mean(tempRMS)>=20
        channelsResponsive=[channelsResponsive,i];
    else
        channelsNonResponsive=[channelsNonResponsive,i];
    end
    signalRMS(i,1:nTrigger)=tempRMS;
end

maxRMS=max(signalRMS,[],1);
trialsReject=find(maxRMS>thresholdRMS);
trialsAnalyze=1:nTrigger;
trialsAnalyze(intersect(trialsAnalyze,trialsReject))=[];

buffer=10000;
trialWindows=trialWindows-buffer;
if ~isempty(trialsReject)
    tempMean=mean(squeeze(data(buffer:end-buffer,channelsResponsive)),2);
    figure('units','normalized','outerposition',[0 0 1 1]); plot(squeeze(data(buffer:end-buffer,channelsResponsive)));
    hold on
    for tR=trialsReject
        plot(trialWindows(tR,1):trialWindows(tR,2),squeeze(tempMean(trialWindows(tR,1):trialWindows(tR,2))),'r','linewidth',1.5)
    end
    for tA=trialsAnalyze
        plot(trialWindows(tA,1):trialWindows(tA,2),squeeze(tempMean(trialWindows(tA,1):trialWindows(tA,2))),'g','linewidth',1.5)
    end
    h(1)=plot([0 0],[0 0],'g','linewidth',1.5);h(2)=plot([0 0],[0 0],'r','linewidth',1.5);
    legend(h,'trial pass','trial reject');
    title(trialFolderName,'Interpreter','none')
    xlim([0,length(tempMean)])
    warning('artifact rejection triggered, the figure will be saved for further analysis')
    fNameArtRej=[newDataDirectory,'artifactRejectionFor_' trialFolderName '.png'];
    saveas(gcf,fNameArtRej)
end