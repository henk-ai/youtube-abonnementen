# YouTube-abonnementen

Webapp voor iPad en Mac om je YouTube-abonnementen te beheren: zoeken, sorteren, meerdere kanalen tegelijk opzeggen, en de lijst exporteren en importeren.

- **App:** https://henk-ai.github.io/youtube-abonnementen/
- **Handleiding:** https://henk-ai.github.io/youtube-abonnementen/handleiding.html

## Zelf installeren

Open [Google Cloud Shell](https://shell.cloud.google.com) en plak:

```
curl -fsSLO https://raw.githubusercontent.com/henk-ai/youtube-abonnementen/main/installeer.sh
bash installeer.sh
```

Het script maakt je eigen kopie op GitHub, zet GitHub Pages aan, maakt het Google-project en zet de YouTube-API aan. Voor het toestemmingsscherm en de client-ID krijg je de juiste links met wat je moet invullen.

## Bestanden

| Bestand | Wat het is |
| --- | --- |
| `index.html` | De hele app, zonder server of build-stap |
| `handleiding.html` | Handleiding: installeren, delen, beheren, storingen |
| `installeer.sh` | Installatiehulp |

De app praat rechtstreeks vanuit je browser met Google. Er staan geen wachtwoorden, sleutels of client-ID's in deze repository.
