function [estFactors,err]=estFactors_TCA(data,R,nBR)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% data = raw data w/ dims. (nth channel x timeSamples x nth trial)
%%% R = # of latent factors i.e., number of unique stimuli, tones or CI ch.
%%% nBR = number of bootstrap replicants
%%% Tensor_Tollbox, I think from https://www.tensortoolbox.org/index.html
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

data = tensor(data); % need to format raw data into tensor matrix

for n = nBR : -1 : 1
    % fit model
    % % estFactors{n} = cp_als(tensor(data),R,'printitn',10,'maxiters',200);
    estFactors{n} = cp_als(tensor(data),R,'printitn',0,'maxiters',200);

    % store error
    err(n) = norm(full(estFactors{n}) - data)/norm(data);
end

%%% sort estimated factors as a function of error
[err,idxErr]=sort(err,'ascend');
estFactors=estFactors(idxErr);