// acspro-gk.js — tampilan desktop 1280 px di layar apa pun (sistem desain gk-ui):
// bila jendela lebih sempit, seluruh halaman diperkecil pas selebar layar, tanpa scroll ke samping.
(function () {
  var W = 1280;
  function fit() {
    var w = document.documentElement.clientWidth || window.innerWidth;
    var z = w < W ? w / W : 1;
    document.documentElement.style.zoom = z === 1 ? '' : String(z);
  }
  fit();
  window.addEventListener('resize', fit);
  document.addEventListener('DOMContentLoaded', fit);
  window.addEventListener('load', fit);
  if (window.ResizeObserver) {
    var last = 0;
    new ResizeObserver(function () {
      var w = document.documentElement.clientWidth;
      if (w !== last) { last = w; fit(); }
    }).observe(document.documentElement);
  }
})();
