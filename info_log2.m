function [It, It_percent] = info_log2(M,dim_actualStimuli)
% This m-file calculates the transmitted information (It) of matrix M 
% using natural logarithms (i.e. in natural units or 'nats')
n = sum(sum(M));    % total number of entries
sx = sum(M')';      % row sums
sy = sum(M)';       % column sums
gxy = find(M ~= 0); % indices for non-zero elements
gx = find(sx ~= 0); % indices for non-zero row sums
gy = find(sy ~= 0); % indices for non-zero column sums

Hxy = -sum(M(gxy).*log2(M(gxy)))/n; % element entropy
Hx = -sum(sx(gx).*log2(sx(gx)))/n;  % row entropy
Hy = -sum(sy(gy).*log2(sy(gy)))/n;  % column entropy

It = log2(n) + Hx + Hy - Hxy; % Transmitted information

%% now compute information transfer in terms of percent i.e., ratio of information transfer to stimulus entropy
% to compute stimulus entropy, we need to know whether rows or columns reflect the actual stimulus and not predicted stimulus.
% this dimension can be inputed into the function i.e., dim_actualStimuli
% dim 1 = actual trials are across columns
% dim 2 = actual trials are across rows

if nargin >= 2 && ~isempty(dim_actualStimuli)
    p=sum(M,dim_actualStimuli)/n;
else % try to guess the dim of actual stimuli
    if any(sum(M,1)<max(sum(M,2)))
        p=sum(M,1)/n;
    elseif any(sum(M,1)>max(sum(M,2)))
        p=sum(M,2)/n;
    else
        p=sum(M,1)/n;
    end
end

stimEntropy=-sum(p.*log2(p));  % a la Shannon's formula
It_percent=It/stimEntropy;      % ratio of information transmitted to total signal
