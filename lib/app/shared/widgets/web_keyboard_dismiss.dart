/// Closes the keyboard of a web page.
const webKeyboardCloseScript = r'''
(function () {
  var field = document.activeElement;
  if (field && field !== document.body && field.blur) field.blur();
})();
''';

/// Closes the keyboard of a web page when a tap lands outside its fields.
/// A drag that scrolls the page leaves it open. Uses touch events because
/// iOS sends no click for a tap on plain content.
const webKeyboardDismissScript = r'''
(function () {
  if (window.__egyakinKeyboardDismiss) return;
  window.__egyakinKeyboardDismiss = true;
  var plain = /^(button|checkbox|radio|submit|reset|range|color|file|image|hidden)$/;
  function typing(el) {
    if (!el || el.nodeType !== 1) return false;
    if (el.isContentEditable) return true;
    if (el.tagName === 'TEXTAREA') return !el.readOnly;
    return el.tagName === 'INPUT' && !plain.test(el.type) && !el.readOnly;
  }
  function keeps(target) {
    if (!target || target.nodeType !== 1) return false;
    if (typing(target)) return true;
    var label = target.closest('label');
    if (label && typing(label.control)) return true;
    var box = target.closest('.calc-input');
    return !!box && !target.closest('select');
  }
  var start = null;
  var pending = null;
  document.addEventListener('touchstart', function (e) {
    if (pending) pending();
    var field = document.activeElement;
    start = e.touches.length === 1 && typing(field)
      ? { x: e.touches[0].clientX, y: e.touches[0].clientY, field: field }
      : null;
  }, { capture: true, passive: true });
  document.addEventListener('touchmove', function (e) {
    if (!start) return;
    var t = e.touches[0];
    if (Math.abs(t.clientX - start.x) > 10 || Math.abs(t.clientY - start.y) > 10) start = null;
  }, { capture: true, passive: true });
  document.addEventListener('touchcancel', function () { start = null; }, true);
  document.addEventListener('touchend', function (e) {
    var tap = start;
    start = null;
    if (!tap) return;
    var target = e.target;
    if (target && target.nodeType !== 1) target = target.parentElement;
    if (keeps(target)) return;
    function drop() {
      document.removeEventListener('click', close, true);
      clearTimeout(timer);
      pending = null;
    }
    function close() {
      drop();
      setTimeout(function () {
        if (document.activeElement === tap.field) tap.field.blur();
      }, 0);
    }
    // A button gets its click before the page moves.
    var control = target && target.closest &&
      target.closest('a, button, label, select, input, summary, [role="button"], [onclick]');
    var timer = setTimeout(close, control ? 350 : 0);
    pending = drop;
    document.addEventListener('click', close, true);
  }, { capture: true, passive: true });
})();
''';
