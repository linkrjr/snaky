# Snaky

<p align="center">
  <img src="images/old-snake.png" />
</p>

My first attempt at making a video game: a <a href="https://www.lexaloffle.com/pico-8.php" target="_blank">PICO-8</a> take on the classic Snake.

<a href="https://www.lexaloffle.com/pico-8.php" target="_blank">PICO-8</a> is a tiny fantasy console for making and sharing games. It runs on Windows, macOS, and Linux—and yes, it comes with a command line, creation tools, and its own cartridge browser, SPLORE.

Written in <a href="https://www.lua.org/">Lua</a>, powered entirely by questionable human decisions—no AI involved.

<p align="center">
  Click the image below to play the game.</br>
  <a href="https://linkrjr.github.io/snaky/">
    <img src="images/snaky.p8.png" />
  </a></br>
  <a href="https://www.lexaloffle.com/bbs/?pid=191786#p">Also on the Lexaloffle BBS</a>
</p>

## Web build (GitHub Pages)

The playable site lives in `docs/` and is served at <https://linkrjr.github.io/snaky/>.

**Regenerate it** after any change to the cart (`snaky.p8`) or its Lua files, from the repo root:

```sh
scripts/export-web.sh
```

It expects PICO-8 at `/Applications/PICO-8.app/Contents/MacOS/pico8`. To use another install, set `PICO8=/path/to/pico8`. The script only rewrites the player files (`docs/player.html`, `docs/snaky.js`); the page itself (`docs/index.html`, hero art, fonts) is left alone.

**Commit the updated `docs/` folder**: Pages only serves what is committed.

One-time setup: Settings → Pages → Build and deployment → Deploy from a branch → `main`, `/docs`.
