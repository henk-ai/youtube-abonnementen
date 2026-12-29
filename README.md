# YouTube-abonnementen

Webapp voor iPad, Mac, Windows en Linux om je YouTube-abonnementen en playlists te beheren.

- **Abonnementen:** zoeken, sorteren, meerdere kanalen tegelijk opzeggen, exporteren en importeren.
- **Playlists:** maken, hernoemen en verwijderen, video's verplaatsen of kopiëren, volgorde wijzigen, dubbele en niet meer beschikbare video's opruimen, exporteren en importeren.

- **App:** https://henk-ai.github.io/youtube-abonnementen/
- **Handleiding:** https://henk-ai.github.io/youtube-abonnementen/handleiding.html

## Zelf installeren

Open [Google Cloud Shell](https://shell.cloud.google.com) en plak:

```
curl -fsSLO https://raw.githubusercontent.com/henk-ai/youtube-abonnementen/main/installeer.sh
bash installeer.sh
```

Cloud Shell draait in de browser en werkt op elk systeem. Lokaal kan het script op Mac en Linux, en op Windows via WSL.

Het script maakt je eigen kopie op GitHub, zet GitHub Pages aan, maakt het Google-project en zet de YouTube-API aan. Voor het toestemmingsscherm en de client-ID krijg je de juiste links met wat je moet invullen.

## Bestanden

| Bestand | Wat het is |
| --- | --- |
| `index.html` | De hele app, zonder server of build-stap |
| `handleiding.html` | Handleiding: installeren, delen, beheren, storingen |
| `installeer.sh` | Installatiehulp |

De app praat rechtstreeks vanuit je browser met Google. Er staan geen wachtwoorden, sleutels of client-ID's in deze repository.
