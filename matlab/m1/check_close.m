function ok = check_close(name, value, target, tol)
%CHECK_CLOSE Print PASS or FAIL for one value against a target.
% tol is relative, or absolute when the target is zero.
err = abs(value - target);
if target ~= 0, err = err/abs(target); end
ok = err <= tol;            % NaN compares false, so an unfilled blank fails
if ok, word = 'PASS'; else, word = 'FAIL'; end
fprintf('%s  %-44s got %12.6g  target %12.6g  error %.2e\n', ...
        word, name, value, target, err);
end
