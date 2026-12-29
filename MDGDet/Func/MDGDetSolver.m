function [T,Out] = MDGDetSolver(Y,o,S,T0)
%MDGDETSOLVER Eqs. (9)-(11),(24)-(45). Store mode-3 unfoldings as n x mf.
assert(isequal(size(Y),size(S),size(T0)), 'MDGDet:PriorSize','Prior size mismatch.');
[m,f,n] = size(Y);
r = min([o.R,n,m*f]);
unfold = @(X) reshape(X,[],n)';
fold = @(X) reshape(X',m,f,n);
Y3 = unfold(Y);
S3 = unfold(S);
op = directionalOperators(m,f,o);

% Truncated SVD initialization of the background factors from all frames.
if n <= m*f
    [V,d] = eig(Y3*Y3','vector');
    [~,idx] = sort(d,'descend');
    A = V(:,idx(1:r));
else
    [V,~,~] = svd(Y3,'econ');
    A = V(:,1:r);
end
B = reshape(Y3'*A,m,f,r);
L3 = A*reshape(B,[],r)';
T3 = unfold(T0);
U = cell(1,4);
history = zeros(o.max_it,11);
for k = 1:o.max_it
    prevL = L3;
    prevT = T3;
    % Eq. (43) uses L^k. Next update A and B with the new residual.
    [T3,Wtgt] = updateT(Y3-prevL,prevT,S3,o);
    R3 = Y3-T3;
    A = updateA(R3,B,o);
    [B,U,inner] = updateB(R3,A,B,U,op,o);
    L3 = A*reshape(B,[],r)';
    % Eq. (45) is a sum of two squared relative changes.
    dL = sum((L3-prevL).^2,'all')/max(sum(prevL(:).^2),eps);
    dT = sum((T3-prevT).^2,'all')/max(sum(prevT(:).^2),eps);
    smooth = o.lambda1*sum((circshift(A,-1,1)-A).^2,'all');
    sparseTerm = o.lambda2*sum(Wtgt.*abs(T3),'all');
    fidelity = o.mu/2*sum((R3-L3).^2,'all');
    history(k,:) = [dL+dT dL dT inner smooth sparseTerm fidelity];
    if k == 1 || mod(k,10)==0
        fprintf('MDGDet %3d: Eq45 %.4g, ADMM %d, gap %.3g\n',k,dL+dT,inner(1),inner(2));
    end
    if ~all(isfinite(history(k,:)))
        error('MDGDet:Numerics','Non-finite solver state at iteration %d.',k);
    end
    if dL+dT < o.tol, break; end
end
Out.history = array2table(history(1:k,:),'VariableNames', ...
    {'Res','dL','dT','innerSteps','primalGap','relativeB','OMWV','NOSV', ...
     'factorSmoothness','weightedSparsity','fidelity'});
Out.history.objective = sum(history(1:k,7:11),2);
Out.Res = history(1:k,1)';
Out.converged = Out.Res(end) < o.tol;
Out.A = A;
Out.B = B;
Out.rank = r;
T = fold(T3);
end
