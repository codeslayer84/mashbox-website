// Before/after slider on the front page.
// Without this script the two pictures sit side by side (or stacked on a narrow screen), each with its label, so
// nothing is lost. With it, the pictures are laid over each other and a handle (role "slider") divides them: what
// is left of the handle is the picture as filmed, what is right of it the filtered one. The value is the share of
// the frame, in percent, that shows the original.
// There is no animation here at all (no transitions, no easing), so there is nothing for "reduce motion" to stop.
(function () {
  var figures = document.querySelectorAll(".compare");
  for (var i = 0; i < figures.length; i++) setup(figures[i]);

  function setup(figure) {
    var frame = figure.querySelector(".compare-frame");
    if (!frame) return;

    var handle = document.createElement("div");
    handle.className = "compare-handle";
    handle.tabIndex = 0;
    handle.setAttribute("role", "slider");
    handle.setAttribute("aria-label", "Before and after: how much of the picture shows the original");
    handle.setAttribute("aria-orientation", "horizontal");
    handle.setAttribute("aria-valuemin", "0");
    handle.setAttribute("aria-valuemax", "100");
    // The grip is drawn in CSS; this keeps it out of the way of the pictures' own text alternatives.
    var grip = document.createElement("span");
    grip.className = "compare-grip";
    grip.setAttribute("aria-hidden", "true");
    handle.appendChild(grip);
    frame.appendChild(handle);

    var value = 50;
    function set(v) {
      v = Math.round(Math.max(0, Math.min(100, v)));
      value = v;
      frame.style.setProperty("--pos", v + "%");
      handle.setAttribute("aria-valuenow", String(v));
      handle.setAttribute("aria-valuetext", v + "% original on the left, " + (100 - v) + "% filtered on the right");
    }

    function fromPointer(e) {
      var box = frame.getBoundingClientRect();
      if (!box.width) return;
      set(((e.clientX - box.left) / box.width) * 100);
    }

    // Pointer events cover mouse, pen and touch. touch-action: pan-y (in the CSS) lets a vertical swipe on a phone
    // still scroll the page; a sideways one moves the handle.
    var dragging = false;
    frame.addEventListener("pointerdown", function (e) {
      if (e.pointerType === "mouse" && e.button !== 0) return;
      dragging = true;
      try { frame.setPointerCapture(e.pointerId); } catch (err) { /* a synthetic pointer: carry on without capture */ }
      handle.focus({ preventScroll: true });
      fromPointer(e);
      e.preventDefault();
    });
    frame.addEventListener("pointermove", function (e) { if (dragging) fromPointer(e); });
    function end(e) {
      dragging = false;
      try { frame.releasePointerCapture(e.pointerId); } catch (err) { /* not captured */ }
    }
    frame.addEventListener("pointerup", end);
    frame.addEventListener("pointercancel", end);

    handle.addEventListener("keydown", function (e) {
      var step = e.shiftKey ? 10 : 2;
      var next = null;
      switch (e.key) {
        case "ArrowLeft": case "ArrowDown": next = value - step; break;
        case "ArrowRight": case "ArrowUp": next = value + step; break;
        case "PageDown": next = value - 10; break;
        case "PageUp": next = value + 10; break;
        case "Home": next = 0; break;
        case "End": next = 100; break;
      }
      if (next === null) return;
      e.preventDefault();
      set(next);
    });

    set(value);
    figure.classList.add("is-live");
  }
})();
