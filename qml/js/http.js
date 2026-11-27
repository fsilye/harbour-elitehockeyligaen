// Minimal XMLHttpRequest wrapper with callbacks (Qt 5.6 QML JS has no Promise).
// cb(err, status, text) - err is null on HTTP-level success (any 2xx/3xx-less).

function request(opts, cb) {
    var xhr = new XMLHttpRequest();
    xhr.onreadystatechange = function () {
        if (xhr.readyState !== 4) {
            return;
        }
        if (xhr.status === 0) {
            cb("Nettverksfeil", 0, "");
        } else {
            cb(null, xhr.status, xhr.responseText);
        }
    };
    xhr.open(opts.method || "GET", opts.url, true);
    var headers = opts.headers || {};
    for (var h in headers) {
        if (headers.hasOwnProperty(h)) {
            xhr.setRequestHeader(h, headers[h]);
        }
    }
    xhr.send(opts.body || null);
}

function getJson(url, headers, cb) {
    request({ method: "GET", url: url, headers: headers }, function (err, status, text) {
        if (err) {
            cb(err, status, null);
            return;
        }
        try {
            cb(null, status, JSON.parse(text));
        } catch (e) {
            cb("Kunne ikke tolke svar: " + e, status, null);
        }
    });
}

function postForm(url, headers, formFields, cb) {
    var parts = [];
    for (var k in formFields) {
        if (formFields.hasOwnProperty(k)) {
            parts.push(encodeURIComponent(k) + "=" + encodeURIComponent(formFields[k]));
        }
    }
    var h = { "Content-Type": "application/x-www-form-urlencoded" };
    for (var k2 in headers) {
        if (headers.hasOwnProperty(k2)) {
            h[k2] = headers[k2];
        }
    }
    request({ method: "POST", url: url, headers: h, body: parts.join("&") }, cb);
}
