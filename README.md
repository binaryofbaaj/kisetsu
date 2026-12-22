# kisetsu 季節

**Japan's 72 micro-seasons, in the terminal.**

The old Japanese calendar splits the year into 24 solar terms, and each of those into three *kō* of about five days. That gives 72 tiny seasons with names like *the east wind melts the ice*, *the first cherry blossoms*, *rotting grass turns to fireflies* and *bears go into their dens*. kisetsu shows the one you're in now: a small moving scene of it, its name in kanji with its reading and meaning, which day of the five it is, and what comes next. Each solar term also has a classical haiku.

![第11候 櫻始開: the first cherry blossoms](docs/preview.png)

![bush warblers sing in the hills · rotting grass turns to fireflies · great rains come and go · wild geese return · maple and ivy turn · bears go into their dens](docs/seasons.png)

## Install

**macOS 13 or later**, Apple Silicon or Intel, in Terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/binaryofbaaj/kisetsu/main/install.sh | sh
kisetsu
```

**Windows 10 or 11**, in PowerShell or Windows Terminal:

```powershell
irm https://raw.githubusercontent.com/binaryofbaaj/kisetsu/main/install.ps1 | iex
```

**From source:** `git clone https://github.com/binaryofbaaj/kisetsu && cd kisetsu && make install` (on Windows, with [Swift](https://www.swift.org/install/windows/) installed: `.\build.ps1`)

**Uninstall:** `rm ~/.local/bin/kisetsu` (on Windows: `Remove-Item -Recurse $env:LOCALAPPDATA\Programs\kisetsu`)

## Use

```sh
kisetsu               # today's season, gently moving (← → to look at the others, t back to today, q quit)
kisetsu --line        # 乃東生 self-heal sprouts · day 1 of 5
kisetsu --year        # all 72, with this year's dates
kisetsu --ko 11       # look at one of them (1–72)
kisetsu --date 2027-04-01
kisetsu --once        # print one picture
```

`kisetsu --line` is nice in a login message. Add it to the end of `~/.zshrc` and each new terminal opens with the season:

```sh
command -v kisetsu >/dev/null && kisetsu --line
```

## How it knows

A *kō* isn't a fixed date. It's 5° of the Sun's path around the sky, and the year begins at Risshun, when the Sun reaches 315°. kisetsu works out where the Sun is from its orbit, so the seasons begin at the right moment in any year. That matches the dates in Japanese almanacs to within a day.

Each of the 72 scenes is built from the same parts: the sky for the season and the time of day, distant hills, the ground (snow, paddies, a pond, a river, wheat, frost), a plant (plum, cherry, camellia, maple, bamboo, lotus, iris and others), a creature (warbler, geese, swallows, frogs, fireflies, a hawk, salmon, a deer), and the weather. In terminals with 24-bit colour the sky is a smooth gradient; other terminals get the nearest of the 256 standard colours.

The names follow the list used in Japan today, from the Meiji-era almanac, which builds on Shibukawa Shunkai's 1685 adaptation of the Chinese original. The romanised readings follow the list published by [nippon.com](https://www.nippon.com/en/features/h00124/); the English renderings are my own. The haiku are classical poems by Bashō, Buson, Issa, Chiyo-ni and Shiki, shown in romaji with my own translations.

## Build

```sh
make            # .build/kisetsu
make install    # ~/.local/bin/kisetsu
make dist       # universal release package: dist/kisetsu-macos.tar.gz
.\build.ps1 -Package   # Windows release package: dist\kisetsu-windows-x64.zip
```
