% RUN_TESTS  Checks two controller designs against the requirements in README.md.
mdl = 'altitude_hold';
load_system(mdl);
designs = {'P only', 0.12, 0; 'PI', 0.12, 0.005};
target = 6000;
figure; hold on; grid on;

for i = 1:size(designs,1)
    Kp = designs{i,2};  Ki = designs{i,3};
    out = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
    t = out.alt.Time;  h = out.alt.Data;
    err = abs(h - target);

    ids      = {'REQ-01','REQ-02','REQ-03','REQ-04','REQ-05'};
    measured = [max(err(t>=80 & t<100)), ...
                max(h(t<100)) - target, ...
                max(abs([out.vs.Data; out.cmd.Data])), ...
                max(err(t>=100)), ...
                max(err(t>=160))];
    limit    = [20, 50, 25, 50, 10];

    fprintf('\n%s (Kp = %g, Ki = %g)\n', designs{i,1}, Kp, Ki);
    for k = 1:numel(ids)
        if measured(k) <= limit(k) + 1e-3, verdict = 'PASS'; else, verdict = 'FAIL'; end
        fprintf('  %s  measured %6.1f  limit %4.0f  %s\n', ids{k}, measured(k), limit(k), verdict);
    end
    plot(t, h, 'LineWidth', 1.5);
end

yline(target, '--');
xline(100, ':', 'Downdraft starts');
legend(designs{:,1}, 'Target', 'Location', 'southeast');
xlabel('Time (s)'); ylabel('Altitude (ft)'); title('Altitude-hold response');
exportgraphics(gcf, 'results.png');
