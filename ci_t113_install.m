% Test 113, step 3: on a clean machine, install each toolbox file and call the function.
% Nothing else is installed. No compiler is used here. No key. Nothing is sent to Sift.
clearvars
disp("=== T113 INSTALL: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer + " | compiled-file ending here: " + mexext)
sets = ["R2024a", "latest"]; ran = [false false];
madeUpId = "00000000-0000-4000-8000-000000000113";
for k = 1:2
    disp("--- the toolbox whose compiled files were built on " + sets(k) + " ---")
    f = fullfile(pwd, "t113_dl", "sift_t113_built_" + sets(k) + ".mltbx");
    try
        if ~isfile(f), error("the toolbox file is missing"); end
        matlab.addons.install(f, true); rehash;
        here = fileparts(string(which("sift_t113_answer")));
        d = dir(fullfile(here, "*.mex*"));
        disp("compiled files that arrived inside the one toolbox file: " + numel(d))
        for j = 1:numel(d), disp("   " + string(d(j).name)); end
        [~, n, x] = fileparts(string(which("sift_t113_hello")));
        disp("the one this MATLAB picked: " + n + x)
        v = sift_t113_answer();
        ran(k) = isequal(v, 42);
        disp("ANSWER: " + v + " | expected 42: " + string(ran(k)))
    catch e
        disp("DID NOT RUN -> " + string(e.message))
    end
    try
        clear mex
        T = matlab.addons.installedAddons; hit = find(string(T.Identifier) == madeUpId)';
        for j = hit, matlab.addons.uninstall(T.Identifier(j), T.Version(j)); end
        rehash;
        disp("removed again. Still installed: " + string(exist("sift_t113_answer", "file") == 2))
    catch e
        disp("could not remove it -> " + extractBefore(string(e.message) + newline, newline))
    end
end
disp("T113 RESULT | compiled on R2024a, ran here: " + string(ran(1)) + " | compiled on the newest release, ran here: " + string(ran(2)))
disp("=== T113 INSTALL: TO HERE ===")
