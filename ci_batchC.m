% Runs eleven MATLAB-only tests in one file, then compares the output, line by line,
% with the output the same file gave on a Windows PC on the same MATLAB release.
% Decimal numbers (timings and memory) are blanked before comparing. No key. Nothing is sent to Sift.
matlab_sdk_batchC
rel = "R" + string(version("-release"));
here = string(fileparts(which("matlab_sdk_batchC")));
outFile = fullfile(here, "batchC_output_" + rel + ".txt"); baseFile = fullfile(here, "baseline_" + rel + ".txt");
tidy = @(L) strtrim(regexprep(regexprep(regexprep(L, '<a href="[^"]*"[^>]*>|</a>', ''), '\d+\.\d+(e[-+]?\d+)?', '#'), '\s+', ' '));
skip = ["AUDIT BATCH C", "MATLAB ", "Output saved to"];
disp("=== BATCH C COMPARE: COPY FROM HERE ===")
disp("MATLAB " + version + " | machine type: " + computer)
nA = 0;
try
    A = tidy(readlines(outFile)); A = A(strlength(A) > 0 & ~startsWith(A, skip)); nA = numel(A);
    stopped = A(contains(A, "STOPPED") | contains(A, "FAILED"));
    disp("lines this machine printed: " + nA + " | lines saying STOPPED or FAILED: " + numel(stopped))
    if ~isfile(baseFile)
        disp("no Windows PC output to compare with for " + rel)
    else
        Bn = tidy(readlines(baseFile)); Bn = Bn(strlength(Bn) > 0 & ~startsWith(Bn, skip));
        disp("lines the Windows PC printed on " + rel + ": " + numel(Bn))
        if numel(Bn) == nA
            d = find(A ~= Bn);
            disp("COMPARED LINES: " + nA + " | DIFFERENT: " + numel(d))
            for k = 1:min(numel(d), 60)
                disp("  line " + d(k) + " here:       " + A(d(k))); disp("  line " + d(k) + " Windows PC: " + Bn(d(k)))
            end
        else
            onlyHere = setdiff(A, Bn, "stable"); onlyPC = setdiff(Bn, A, "stable");
            disp("LINE COUNTS DIFFER | lines only here: " + numel(onlyHere) + " | lines only on the Windows PC: " + numel(onlyPC))
            for k = 1:min(numel(onlyHere), 40), disp("  only here:       " + onlyHere(k)); end
            for k = 1:min(numel(onlyPC), 40), disp("  only Windows PC: " + onlyPC(k)); end
        end
    end
catch e
    disp("COMPARE STOPPED:"); disp(getReport(e, "extended", "hyperlinks", "off"))
end
disp("=== BATCH C COMPARE: TO HERE ===")
assert(nA > 250, "the eleven tests printed far fewer lines than expected")
