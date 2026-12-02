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
