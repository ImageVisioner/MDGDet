function W = directionalWeights(B,op,o)
%DIRECTIONALWEIGHTS Eqs. (15)-(18). One weight per rank-vector group.
% Pool the structure tensor across coefficient channels before projection.
g1 = (circshift(B,-1,1)-circshift(B,1,1))/2;
g2 = (circshift(B,-1,2)-circshift(B,1,2))/2;
smooth = @(X) imgaussfilt(mean(X,3),o.sigma,'Padding','circular');
s11 = smooth(g1.^2);
s22 = smooth(g2.^2);
s12 = smooth(g1.*g2);
W = cell(1,4);
for j = op.active
    v = op.step(j,:)/norm(op.step(j,:));
    E = v(1)^2*s11 + 2*v(1)*v(2)*s12 + v(2)^2*s22;
    W{j} = (max(E,0) + o.epsilon).^(-o.beta);
end
end
