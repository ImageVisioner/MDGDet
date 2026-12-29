function op = directionalOperators(m,f,o)
%DIRECTIONALOPERATORS Eqs. (12)-(14),(30),(38): periodic forward differences.
% OMWV along modes 1 and 2; NOSV along 45 and 135 degree diagonals.
op.step = [1 0; 0 1; 1 1; 1 -1];
op.active = 1:4;
op.xi = zeros(m,f);
for j = op.active
    phase = (0:m-1)'/m*op.step(j,1) + (0:f-1)/f*op.step(j,2);
    op.xi = op.xi + o.rho*4*sin(pi*phase).^2;
end
end
