// acspro-gk.js — tampilan desktop 1280 px di layar apa pun (sistem desain gk-ui):
// bila jendela lebih sempit, seluruh halaman diperkecil pas selebar layar, tanpa scroll ke samping.
(function () {
  var W = 1280;
  var de = document.documentElement;
  de.style.overflowY = 'scroll';
  function fit() {
    // Lebar diukur tanpa zoom: di Chrome baru clientWidth ikut terskala oleh zoom.
    if (de.style.zoom) de.style.zoom = '';
    var w = de.clientWidth || window.innerWidth;
    var z = w < W ? w / W : 1;
    de.style.zoom = z === 1 ? '' : String(z);
  }
  fit();
  window.addEventListener('resize', fit);
  window.addEventListener('load', fit);
  document.addEventListener('DOMContentLoaded', function () {
    fit();
    if (!window.ResizeObserver) return;
    var p = document.createElement('div');
    p.setAttribute('aria-hidden', 'true');
    p.style.cssText = 'position:fixed;left:0;right:0;top:0;height:0;visibility:hidden;pointer-events:none';
    document.body.appendChild(p);
    new ResizeObserver(function () { fit(); }).observe(p);
  });
})();

// Tombol muat ulang di header (seperti NOC Monitor / VPS Guard). Header dibuat ulang oleh UI ACS-Pro,
// jadi tombol dipasang lagi bila hilang. Di halaman yang punya tombol Refresh sendiri (Overview),
// tombol itu yang ditekan; di halaman lain halaman dimuat ulang.
(function () {
  var ICON = '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M17.7 6.3A8 8 0 1 0 20 12h-2a6 6 0 1 1-1.8-4.3L13 11h7V4l-2.3 2.3Z"/></svg>';
  function label() { return (window.__t && window.__t('Refresh')) || 'Refresh'; }
  function ensure() {
    var um = document.querySelector('#header > .user-menu');
    if (!um || um.querySelector('.gk-refresh')) return;
    var b = document.createElement('button');
    b.type = 'button';
    b.className = 'gk-refresh';
    b.innerHTML = ICON;
    b.title = label();
    b.setAttribute('aria-label', label());
    b.addEventListener('click', function () {
      var own = document.querySelector('#content .ov-refresh button');
      if (own) { if (!own.disabled) own.click(); }
      else location.reload();
      b.classList.add('spin');
      setTimeout(function () { b.classList.remove('spin'); }, 700);
    });
    um.insertBefore(b, um.firstChild);
  }
  document.addEventListener('DOMContentLoaded', function () {
    ensure();
    new MutationObserver(ensure).observe(document.body, { childList: true, subtree: true });
  });
})();
