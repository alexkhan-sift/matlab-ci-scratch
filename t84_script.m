clearvars
disp("MATLAB " + version)
GET = matlab.net.http.RequestMethod.GET;
opt = matlab.net.http.HTTPOptions("ConnectTimeout", 10);
jobs = {"a wait of 3 seconds      ", "?Retry-After=3", "Retry-After";
        "a wait of 120 seconds    ", "?Retry-After=120", "Retry-After";
        "looked up in lower case  ", "?Retry-After=3", "retry-after";
        "no wait header at all    ", "?Other=1", "Retry-After";
        "a date, not a number     ", "?Retry-After=" + string(urlencode('Wed, 21 Oct 2026 07:28:00 GMT')), "Retry-After"};
for j = 1:size(jobs, 1)
    try
        r = send(matlab.net.http.RequestMessage(GET), matlab.net.URI("https://httpbin.org/response-headers" + jobs{j, 2}), opt);
        f = r.getFields(jobs{j, 3});
        if isempty(f)
            fprintf("%s status %d | HEADER FOUND: false | the SDK would use its own waits\n", jobs{j, 1}, double(r.StatusCode));
        else
            v = string(f(1).Value); n = str2double(v);
            fprintf("%s status %d | HEADER FOUND: true  | value as sent: '%s' | as a number: %s | USABLE AS SECONDS: %s\n", jobs{j, 1}, double(r.StatusCode), v, string(n), string(~isnan(n) && n >= 0));
        end
    catch e
        disp(jobs{j, 1} + " STOPPED -> " + e.message)
    end
end
disp(" "); disp("WROTE NOTHING. Done.")
