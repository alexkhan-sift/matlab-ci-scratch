% Test 113, step 1: compile a tiny C function on this machine with this MATLAB.
% No key. No network. Nothing is sent to Sift.
clearvars
disp("=== T113 BUILD: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer + " | compiled-file ending here: " + mexext)
ok = false;
try
    cc = mex.getCompilerConfigurations("C", "Selected");
    if isempty(cc)
        disp("C compiler MATLAB picked: none found")
    else
        disp("C compiler MATLAB picked: " + string(cc(1).Name) + " | version " + string(cc(1).Version))
    end
catch e
    disp("could not ask which compiler -> " + extractBefore(string(e.message) + newline, newline))
end
try
    if ~isfolder("t113_out"), mkdir("t113_out"); end
    out = evalc("mex(""t113_hello.c"", ""-outdir"", ""t113_out"", ""-output"", ""sift_t113_hello"")");
    disp(strtrim(string(out)))
    d = dir(fullfile("t113_out", "sift_t113_hello." + mexext)); ok = ~isempty(d);
    if ok, disp("BUILT: " + d(1).name + " | " + d(1).bytes + " bytes"); end
catch e
    disp("BUILD FAILED -> " + string(e.message))
end
try
    if ok
        addpath(fullfile(pwd, "t113_out"));
        disp("runs on the machine that built it, answer: " + sift_t113_hello())
    end
catch e
    disp("built, but did not run here -> " + string(e.message))
end
disp("COMPILED FILE BUILT: " + string(ok))
disp("=== T113 BUILD: TO HERE ===")
