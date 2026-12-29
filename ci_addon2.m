% Second look at MathWorks' TOML add-on on a clean machine.
% 1. What does this release's package manager know? 2. Install from the add-on's GitHub releases page
% on every release. 3. Run test 95. No key. Nothing is sent to Sift.
clearvars
disp("=== ADD-ON SECOND LOOK: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
url = "https://github.com/mathworks/matlab-toml-yaml/releases/download/v0.1.6/MATLAB_Toolbox_for_TOML_and_YAML.mltbx";
disp("--- 1. the package manager on this release ---")
disp("has an mpminstall command: " + string(exist("mpminstall", "file") > 0) + " | has an mpmListRepositories command: " + string(exist("mpmListRepositories", "file") > 0))
try
    out = evalc("R = mpmListRepositories; disp(R)"); disp("places the package manager looks:"); disp(strtrim(string(out)))
catch e
    disp("could not list the places it looks -> " + string(e.message))
end
try
    out = evalc("mpminstall(""tomlyaml"", Prompt=false, DryRun=true);"); disp("practice run, any version:"); disp(strtrim(string(out)))
catch e
    disp("practice run, any version: FAILED -> " + string(e.message))
end
disp("--- 2. install from the add-on's GitHub releases page ---")
haveIt = false;
try
    f = fullfile(tempdir, "toml_0_1_6.mltbx"); websave(f, url); d = dir(f);
    disp("downloaded: " + d.bytes + " bytes | expected 1743803: " + string(d.bytes == 1743803))
    matlab.addons.install(f, true);
catch e
    disp("INSTALL FAILED -> " + string(e.message))
end
try
    haveIt = exist("readtoml", "file") == 2; disp("add-on installed: " + string(haveIt))
    T = matlab.addons.installedAddons; hit = contains(lower(string(T.Name)), "toml");
    if any(hit), disp("version installed: " + strjoin(string(T.Version(hit)), ", ")); end
catch e
    disp("could not read the version -> " + string(e.message))
end
disp("=== ADD-ON SECOND LOOK: TO HERE ===")
disp("--- 3. test 95, as written ---")
run("t95_script.m")
disp("ADD-ON SECOND LOOK RAN TO THE END | add-on installed: " + string(haveIt))
