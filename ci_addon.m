% Clean-machine check of MathWorks' TOML add-on, then test 95.
% The machine has never had the add-on. No key. Nothing is sent to Sift.
% It downloads the add-on from MathWorks' package list or from the add-on's own GitHub releases page.
disp("=== ADD-ON CHECK: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
url = "https://github.com/mathworks/matlab-toml-yaml/releases/download/v0.1.6/MATLAB_Toolbox_for_TOML_and_YAML.mltbx";
how = "not installed"; listed = false;
disp("--- 1. before installing: a machine that never had the add-on ---")
try
    disp("is there a readtoml command? " + exist("readtoml", "file") + "   | 0 means no")
    T = matlab.addons.installedAddons;
    if isempty(T), listed = false; else, listed = any(contains(lower(string(T.Name)), "toml")); end
    disp("is it in the list of installed add-ons? " + string(listed))
catch e
    disp("could not check -> " + e.message)
end
try
    d = readtoml("no_such_file.toml"); disp("UNEXPECTED: readtoml ran")
catch e
    disp("calling readtoml anyway gives -> error name: " + string(e.identifier)); disp("   error text: " + string(e.message))
end
disp("--- 2. install the add-on, version 0.1.6 ---")
try
    if isMATLABReleaseOlderThan("R2024b")
        f = fullfile(tempdir, "toml_0_1_6.mltbx"); websave(f, url); d = dir(f);
        disp("downloaded the install file from GitHub: " + d.bytes + " bytes | expected 1743803: " + string(d.bytes == 1743803))
        matlab.addons.install(f, true); how = "install file from the add-on's GitHub releases page";
    else
        out = evalc("mpminstall(""tomlyaml@0.1.6"", Prompt=false);"); disp(strtrim(string(out)));
        how = "MATLAB's package manager, from MathWorks' package list";
    end
catch e
    disp("INSTALL FAILED:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
haveIt = exist("readtoml", "file") == 2;
disp("add-on installed: " + string(haveIt) + " | how: " + how)
try
    T = matlab.addons.installedAddons; hit = contains(lower(string(T.Name)), "toml");
    if any(hit), disp("version installed: " + strjoin(string(T.Version(hit)), ", ")); end
catch e
    disp("could not read the version -> " + e.message)
end
disp("=== ADD-ON CHECK: TO HERE ===")
disp("--- 3. test 95, as written ---")
run("t95_script.m")
disp("totals: add-on installed " + string(haveTb) + " | add-on right on " + nTbOK + " of 22 by the script's own scoring | small reader right " + nMiOK + ", refused " + nMiRef + ", wrong " + nMiWrong)
assert(nMiWrong == 0 && nMiOK == 15 && nMiRef == 7, "test 95: the small reader did not give the expected totals")
disp("TEST 95 SMALL READER PASSED ON THIS MACHINE")
