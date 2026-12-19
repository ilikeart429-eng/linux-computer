# Linux Computer

A real Linux computer that runs inside a web page. It boots a real Linux 6.8 kernel and a 32-bit Ubuntu 18.04 system on an emulated PC ([v86](https://github.com/copy/v86)), with a desktop, a file manager and a Downloads folder.

## Put it on GitHub Pages

1. Upload everything in this folder to a public repo. Keep `index.html` at the top level.
2. Go to **Settings > Pages**.
3. Under **Branch**, pick `main` and `/ (root)`, then press **Save**.

Opening `index.html` by double-clicking won't work. It has to come from a web server.

## What's on it

`bash`, `sudo`, `python3`, `tcc` (C compiler), `lua5.3`, `perl`, `nano`, `vi`, `htop`, `nmap`, `jq`, `curl`, and fun ones like `cmatrix`, `nsnake`, `bastet`, `sl`, `cowsay` and `neofetch`.

## Good to know

- The first visit downloads about 56 MB.
- Your home folder is saved in your browser. Changes anywhere else reset when you restart.
- Linux goes online through a public relay ([Mercury Workshop](https://github.com/MercuryWorkshop)'s `wisp.mercurywork.shop`), because web pages can't open normal network connections. The relay can see which sites Linux visits, so don't type real passwords in there. Change it or turn it off in Settings.
- `sudo apt update` takes a minute or two. Apps you install are gone after a restart.
- `ping` and `nmap` results for outside addresses aren't reliable, because the relay only carries TCP connections.
- It's an emulated PC, so it's much slower than your real one.
- Ubuntu 18.04 no longer gets standard security updates. That's fine for playing in the browser, but don't use this image as a real server.

Licences and source links are in `LICENSES.txt`. The files used to build the system are in `build/`.
