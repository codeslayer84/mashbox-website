// Contact form: it writes an e-mail. Pressing the button opens the visitor's own mail program with a message
// filled in from the form. Nothing is sent to or stored by this site.
// The form is hidden in the HTML and shown here, so without scripts there is no dead button: the visitor sees
// the plain "write to ..." link instead. The address is read from that link (id "apply-mail"), so it is written
// in one place per page only.
(function () {
  var form = document.getElementById("apply-form");
  var mail = document.getElementById("apply-mail");
  if (!form || !mail) return;
  var to = (mail.getAttribute("href") || "").replace(/^mailto:/i, "");
  form.hidden = false;
  form.addEventListener("submit", function (e) {
    e.preventDefault();
    if (form.reportValidity && !form.reportValidity()) return;
    var lines = [];
    var fields = form.querySelectorAll("[data-label]");
    for (var i = 0; i < fields.length; i++) {
      var f = fields[i];
      var value = "";
      if (f.tagName === "FIELDSET") {
        var checked = f.querySelector("input:checked");
        value = checked ? checked.value : "";
      } else {
        value = f.value.trim();
      }
      var label = f.getAttribute("data-label");
      if (value) lines.push(label + (/[?:]$/.test(label) ? "" : ":") + "\n" + value + "\n");
    }
    // Line breaks in a mailto: body are CRLF (RFC 6068); a bare LF is what some Windows mail programs fail on.
    var body = lines.join("\n").replace(/\r?\n/g, "\r\n");
    var href = "mailto:" + to +
      "?subject=" + encodeURIComponent(form.getAttribute("data-subject")) +
      "&body=" + encodeURIComponent(body);
    var link = document.createElement("a");
    link.href = href;
    link.click();
    var done = document.getElementById("apply-done");
    if (done) done.hidden = false;
  });
})();
