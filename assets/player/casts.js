// Shows a player below every link to a terminal recording (.cast). Without JavaScript the link still works.
// The player is asciinema-player 3.19.0, served from this site; see LICENSE in this folder.
(() => {
  const base = new URL(".", document.currentScript.src);
  const start = () => {
    const links = [...document.querySelectorAll('a[href$=".cast"]')];
    if (!links.length) return;
    const css = document.createElement("link");
    css.rel = "stylesheet";
    css.href = new URL("asciinema-player.css", base);
    const js = document.createElement("script");
    js.src = new URL("asciinema-player.min.js", base);
    js.onload = () => links.forEach((link) => {
      const box = document.createElement("div");
      box.style.margin = "0 0 24px";
      (link.closest("p, li") || link).after(box);
      AsciinemaPlayer.create(link.href, box, {
        fit: "width", rows: 30, idleTimeLimit: 2, preload: true, poster: "npt:9:59:59", terminalFontSize: "small",
      });
    });
    document.head.append(css, js);
  };
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", start);
  else start();
})();
