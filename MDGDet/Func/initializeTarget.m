function T0 = initializeTarget(D,o)
% The paper leaves initialization open. Estimate the background from the
% temporal mean and clutter from local temporal variance. Soft thresholding
% here sets only T0. The solver uses all original frames.
V = D - mean(D,3);
power = mean(V.^2,3);
% A wider smoothing window limits the target's effect on the noise estimate.
localPower = imgaussfilt(power,4*o.sigma,'Padding','symmetric');
sigma = sqrt(localPower+mean(power(:)));
tau = sqrt(2*log(numel(D))) .* sigma;
T0 = softThreshold(V,tau);
end
