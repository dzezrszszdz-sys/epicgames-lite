# epicgames-lite

Egyszeru, parancssoros (CMD) inditó az Epic Games telepitett jatekaihoz Windows 11-re. Nem kell hozza az Epic Games Launcher futtatasa, nem kell semmit telepiteni.

## Hasznalat

1. Toltsd le az `epic-lite.bat` es az `epic-lite.ps1` fajlt ugyanabba a mappaba.
2. Inditsd az `epic-lite.bat`-ot.
3. Megjelenik a telepitett jatekok listaja. Ird be a jatek nevet (vagy a nev egy reszet), nyomj Entert, es a jatek elindul.
4. Kilepes: `q`.

## Hogyan mukodik

Az Epic altal telepitett jatekok adatait a `C:\ProgramData\Epic\EpicGamesLauncher\Data\Manifests` mappabol olvassa ki, es a jatek exe-jet kozvetlenul inditja.

## Fortnite es anti-cheat jatekok

Az olyan jatekok, amelyek csak a hivatalos Epic Games Launcheren keresztul indulnak (pl. Fortnite, Easy Anti-Cheat vagy BattlEye vedelemmel), a program automatikusan az Epic sajat inditasi parancsaval (`com.epicgames.launcher://`) inditja. Ilyenkor a launcher a hatterben elindul. A tobbi jatek tovabbra is kozvetlenul indul.
