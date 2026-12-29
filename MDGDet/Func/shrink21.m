function Z = shrink21(X,tau)
%SHRINK21 Eqs. (32)-(34), block soft threshold along the rank dimension.
mag = sqrt(sum(X.^2,3));
Z = X .* max(0,1-tau./max(mag,realmin));
end
