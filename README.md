# akademiaansible.pl

Statyczna kopia dawnej strony WordPress (Zenbox), hostowana na GitHub Pages z katalogu `docs/`.
Adres główny: https://akademiaansible.pl (www przekierowuje na adres bez www).

- `docs/` — strona (HTML/CSS/JS/obrazki); edycja treści: bezpośrednio w `docs/*/index.html`
- `build.sh` — ponowne pobranie strony z WordPressa (działało tylko dopóki stary hosting był online)

DNS (OVH): apex A → 185.199.108.153, .109, .110, .111; `www` CNAME → jakubgitcode.github.io.
