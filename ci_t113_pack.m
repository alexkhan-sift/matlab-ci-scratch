% Test 113, step 2: put the compiled files from all three systems into ONE toolbox file.
% Two toolbox files are made: one from files compiled on R2024a, one from files compiled on the newest release.
clearvars
disp("=== T113 PACK: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
sets = ["R2024a", "latest"]; vers = ["0.1.0", "0.2.0"];
madeUpId = "00000000-0000-4000-8000-000000000113";
if ~isfolder("t113_tbx"), mkdir("t113_tbx"); end
for k = 1:2
    disp("--- compiled files that were built on " + sets(k) + " ---")
    try
        pkg = fullfile(pwd, "t113_pkg_" + sets(k));
        if ~isfolder(pkg), mkdir(pkg); end
        copyfile(fullfile(pwd, "t113_wrapper", "sift_t113_answer.m"), pkg);
        d = dir(fullfile(pkg, "*.mex*"));
        disp("compiled files received: " + numel(d))
        for j = 1:numel(d), disp("   " + string(d(j).name) + " | " + d(j).bytes + " bytes"); end
        o = matlab.addons.toolbox.ToolboxOptions(pkg, madeUpId, ToolboxName="Sift T113 Test", ToolboxVersion=vers(k));
        o.OutputFile = fullfile(pwd, "t113_tbx", "sift_t113_built_" + sets(k) + ".mltbx");
        matlab.addons.toolbox.packageToolbox(o);
        dd = dir(o.OutputFile);
        disp("ONE TOOLBOX FILE MADE: " + string(dd(1).name) + " | " + dd(1).bytes + " bytes | holds " + numel(d) + " compiled files")
    catch e
        disp("PACK FAILED -> " + string(e.message))
    end
end
disp("=== T113 PACK: TO HERE ===")
