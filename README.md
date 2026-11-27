# harbour-elitehockeyligaen

Sailfish OS app for **Elitehockeyligaen (EHL)** - the top Norwegian ice hockey
league. Pure QML (Silica) app, no compiled binary, launched with
`sailfish-qml`.

## Features

- **Tabell** - live standings (position, matches, W/D/L, goals, points)
- **Kamper** - match results and fixtures grouped by day, live matches
  highlighted, tap a match for details
- **Kampstatistikk** - per match: score, period results, goals with scorers
  and assists, penalties, goalies, best players
- **Statistikk** - scoring and assist leaders (points / goals / assists),
  goalie leaders and team statistics
- **Lag** - team information (club, arena, colours, contact) and rosters

Data is fetched from the **NIF Data API on `https://data.nif.no`**
(`/api/v1/...`, ice hockey = sport 152, Norges Ishockeyforbundet = org 373).

## Updating

- Data is refreshed automatically **when the app starts** (cached data is
  shown instantly while fresh data is fetched).
- **Live updates**: while the app is in the foreground, match results and
  standings are polled from data.nif.no (default every 30 s, configurable).
  Matches in progress are re-polled on the match page.
- **Manual refresh**: pull down ("Oppdater nå") on any page.

## API access (data.nif.no requires OAuth2)

`data.nif.no` is NIF's partner API and requires a Bearer token. The app
implements the documented OAuth2 **client credentials** flow against
`https://id.nif.no/connect/token`. To use it:

1. Request API access from NIF Digital:
   <https://forms.office.com/r/LNSJAxKJZu> - you receive a
   **Client ID**, **Client Secret** and **scopes**.
2. Open the app, go to **Innstillinger**, enter Client ID / Client Secret
   (the default scope already requests the needed `data_*_read` scopes),
   or paste an existing access token.
3. Tap "Lagre og test".

Default scope:
`data_ta_read data_icehockey_read data_org_read data_activity_read data_ta_scheduledmatches_read data_ta_matchincidents_read data_tateams_read data_scheduledmatches_sport_read data_venuematch_read data_broadcast_read`

API base URL and token URL can also be overridden in Settings.

## Install on Jolla Phone (Sailfish OS 5.x, aarch64)

Download the RPM from the
[Releases](https://github.com/frankps/harbour-elitehockeyligaen/releases)
page (e.g. `harbour-elitehockeyligaen-1.0.0-1.aarch64.rpm`) and install:

```sh
pkcon install-local harbour-elitehockeyligaen-1.0.0-1.aarch64.rpm
```

(or use Settings > App install / `devel-su pkcon install-local ...` on older
releases).

## Build from source

With the Sailfish OS SDK (target `SailfishOS-5.1.0.11-aarch64`):

```sh
sfdk init   # or use mb2 directly in this directory
mb2 -t SailfishOS-5.1.0.11-aarch64 build-rpm -o rpm-build
```

The repo also contains a GitHub Actions workflow
(`.github/workflows/build-rpm.yml`) that builds the aarch64 RPM with the
official Sailfish SDK Docker image.

## Project layout

```
harbour-elitehockeyligaen/
├── bin/harbour-elitehockeyligaen      # launcher script -> sailfish-qml
├── harbour-elitehockeyligaen.desktop  # incl. X-Sailjail Internet permission
├── icons/harbour-elitehockeyligaen.png
├── qml/
│   ├── harbour-elitehockeyligaen.qml  # ApplicationWindow + live poll timer
│   ├── Store.qml                      # settings/cache (LocalStorage), OAuth2
│   │                                  # token handling, all API calls
│   ├── js/nif.js                      # pure endpoint/parsing helpers
│   ├── js/http.js                     # XHR wrapper (callback style, Qt 5.6)
│   ├── components/                    # isolated reusable rows
│   ├── cover/CoverPage.qml
│   └── pages/                         # Main, Standings, Results, Match,
│                                      # Teams, Team, Stats, Settings
└── rpm/harbour-elitehockeyligaen.spec
```

## Data source

All data: NIF Data API, <https://data.nif.no> (Norges idrettsforbund).
OpenAPI/Swagger UI: <https://data.nif.no/index.html>.

## License

MIT, see [LICENSE](LICENSE).
