import QtQuick 2.6
import QtQuick.LocalStorage 2.0
import "js/nif.js" as Nif
import "js/http.js" as Http

// Central data store: settings, token, cached data and all NIF Data API calls.
// Pages receive the store as a property and only read its properties / call
// its methods - they never talk to the network themselves.
QtObject {
    id: store

    // --- configuration (persisted) ---
    property string apiBase: Nif.DEFAULT_API_BASE
    property string tokenUrl: Nif.DEFAULT_TOKEN_URL
    property string scope: Nif.DEFAULT_SCOPE
    property string clientId: ""
    property string clientSecret: ""
    property string accessToken: ""     // manual bearer token, optional
    property bool liveUpdates: true
    property int liveInterval: 30       // seconds between live polls

    // --- session state ---
    property string token: ""
    property double tokenExpiry: 0
    property int seasonId: 0
    property string seasonName: ""
    property int tournamentId: 0
    property string tournamentName: "EHL"
    property bool busy: false
    property string lastError: ""
    property string lastUpdated: ""

    // --- data (normalized, cached) ---
    property var standings: []
    property var matches: []
    property var teams: []
    property var players: []
    property var teamStats: []
    property var goalies: []

    signal updated
    signal failed(string message)

    property var db: null

    Component.onCompleted: {
        openDb()
        loadSettings()
        loadCache()
    }

    // ------------------------------------------------------------------
    // persistence
    // ------------------------------------------------------------------

    function openDb() {
        db = LocalStorage.openDatabaseSync("Elitehockeyligaen", "1.0", "EHL data", 10000000)
        db.transaction(function (tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS kv (key TEXT PRIMARY KEY, value TEXT)")
        })
    }

    function readKv(key) {
        var out = ""
        db.transaction(function (tx) {
            var r = tx.executeSql("SELECT value FROM kv WHERE key=?", [key])
            if (r.rows.length > 0) {
                out = r.rows.item(0).value
            }
        })
        return out
    }

    function writeKv(key, value) {
        db.transaction(function (tx) {
            tx.executeSql("INSERT OR REPLACE INTO kv (key, value) VALUES (?, ?)", [key, value])
        })
    }

    function loadSettings() {
        apiBase = readKv("apiBase") || Nif.DEFAULT_API_BASE
        tokenUrl = readKv("tokenUrl") || Nif.DEFAULT_TOKEN_URL
        scope = readKv("scope") || Nif.DEFAULT_SCOPE
        clientId = readKv("clientId")
        clientSecret = readKv("clientSecret")
        accessToken = readKv("accessToken")
        liveUpdates = readKv("liveUpdates") !== "false"
        liveInterval = parseInt(readKv("liveInterval")) || 30
        token = readKv("token")
        tokenExpiry = parseFloat(readKv("tokenExpiry")) || 0
    }

    function saveSettings() {
        writeKv("apiBase", apiBase)
        writeKv("tokenUrl", tokenUrl)
        writeKv("scope", scope)
        writeKv("clientId", clientId)
        writeKv("clientSecret", clientSecret)
        writeKv("accessToken", accessToken)
        writeKv("liveUpdates", liveUpdates ? "true" : "false")
        writeKv("liveInterval", String(liveInterval))
    }

    function saveCache() {
        writeKv("seasonId", String(seasonId))
        writeKv("seasonName", seasonName)
        writeKv("tournamentId", String(tournamentId))
        writeKv("tournamentName", tournamentName)
        writeKv("standings", JSON.stringify(standings))
        writeKv("matches", JSON.stringify(matches))
        writeKv("teams", JSON.stringify(teams))
        writeKv("players", JSON.stringify(players))
        writeKv("teamStats", JSON.stringify(teamStats))
        writeKv("goalies", JSON.stringify(goalies))
        writeKv("lastUpdated", lastUpdated)
    }

    function loadCache() {
        seasonId = parseInt(readKv("seasonId")) || 0
        seasonName = readKv("seasonName")
        tournamentId = parseInt(readKv("tournamentId")) || 0
        tournamentName = readKv("tournamentName") || "EHL"
        standings = parseJsonKv("standings", [])
        matches = parseJsonKv("matches", [])
        teams = parseJsonKv("teams", [])
        players = parseJsonKv("players", [])
        teamStats = parseJsonKv("teamStats", [])
        goalies = parseJsonKv("goalies", [])
        lastUpdated = readKv("lastUpdated")
    }

    function parseJsonKv(key, fallback) {
        var raw = readKv(key)
        if (!raw) {
            return fallback
        }
        try {
            return JSON.parse(raw)
        } catch (e) {
            return fallback
        }
    }

    // ------------------------------------------------------------------
    // auth: OAuth2 client credentials against the NIF identity server
    // ------------------------------------------------------------------

    function ensureToken(cb) {
        if (accessToken !== "") {
            cb(null, accessToken)
            return
        }
        if (token !== "" && Date.now() < tokenExpiry - 60000) {
            cb(null, token)
            return
        }
        if (clientId === "" || clientSecret === "") {
            cb("Mangler API-nøkkel. Sett Client ID / Client Secret i Innstillinger " +
               "(eller lim inn et access token).")
            return
        }
        fetchToken(cb)
    }

    function fetchToken(cb) {
        var basic = Qt.btoa(clientId + ":" + clientSecret)
        Http.postForm(tokenUrl, { "Authorization": "Basic " + basic }, {
            "grant_type": "client_credentials",
            "scope": scope
        }, function (err, status, text) {
            handleTokenResponse(err, status, text, cb)
        })
    }

    function handleTokenResponse(err, status, text, cb) {
        if (err || status !== 200) {
            cb("Kunne ikke hente token (HTTP " + status + ")")
            return
        }
        try {
            var d = JSON.parse(text)
            token = d.access_token || ""
            tokenExpiry = Date.now() + (d.expires_in || 3600) * 1000
            writeKv("token", token)
            writeKv("tokenExpiry", String(tokenExpiry))
            cb(null, token)
        } catch (e) {
            cb("Ugyldig token-svar")
        }
    }

    function clearToken() {
        token = ""
        tokenExpiry = 0
        writeKv("token", "")
        writeKv("tokenExpiry", "0")
    }

    // ------------------------------------------------------------------
    // API access
    // ------------------------------------------------------------------

    function apiGet(path, cb) {
        ensureToken(function (err, tok) {
            if (err) {
                cb(err, null)
                return
            }
            doApiGet(path, tok, cb)
        })
    }

    function doApiGet(path, tok, cb, retried) {
        Http.getJson(apiBase + path, authHeaders(tok), function (err, status, data) {
            if (status === 401 && !retried) {
                clearToken()
                apiGet(path, cb)
                return
            }
            if (err || status !== 200) {
                cb("HTTP " + status + " fra " + path, null)
                return
            }
            cb(null, data)
        })
    }

    function authHeaders(tok) {
        return { "Authorization": "Bearer " + tok, "Accept": "application/json" }
    }

    // ------------------------------------------------------------------
    // refresh orchestration
    // ------------------------------------------------------------------

    function refreshAll(cb) {
        setBusy(true)
        fetchSeasonAndTournament(function (err) {
            if (err) {
                finishRefresh(err, cb)
                return
            }
            fetchAllSections(cb)
        })
    }

    function fetchSeasonAndTournament(cb) {
        var year = new Date().getFullYear()
        apiGet(Nif.seasonsUrl(apiBase, year), function (err, data) {
            if (err) {
                cb(err)
                return
            }
            var season = Nif.pickSeason(data, new Date())
            if (!season && year > 2020) {
                fetchSeasonForYear(year - 1, cb)
                return
            }
            applySeason(season, cb)
        })
    }

    function fetchSeasonForYear(year, cb) {
        apiGet(Nif.seasonsUrl(apiBase, year), function (err, data) {
            applySeason(err ? null : Nif.pickSeason(data, new Date()), cb)
        })
    }

    function applySeason(season, cb) {
        if (!season) {
            cb("Fant ingen ishockey-sesong")
            return
        }
        seasonId = parseInt(season.seasonId)
        seasonName = season.seasonName || ""
        apiGet(Nif.tournamentsInSeasonUrl(apiBase, seasonId), function (err, data) {
            if (err) {
                cb(err)
                return
            }
            applyTournament(Nif.pickEhlTournament(data), cb)
        })
    }

    function applyTournament(t, cb) {
        if (!t) {
            cb("Fant ikke EHL-turneringen for sesongen")
            return
        }
        tournamentId = parseInt(t.tournamentId)
        tournamentName = t.tournamentName || "EHL"
        cb(null)
    }

    function fetchAllSections(cb) {
        var jobs = [
            { key: "standings", path: Nif.standingsUrl(apiBase, tournamentId), apply: applyStandings },
            { key: "matches", path: Nif.matchesUrl(apiBase, tournamentId), apply: applyMatches },
            { key: "teams", path: Nif.teamsUrl(apiBase, tournamentId), apply: applyTeams },
            { key: "players", path: Nif.playersUrl(apiBase, tournamentId), apply: applyPlayers },
            { key: "teamStats", path: Nif.teamStatsUrl(apiBase, tournamentId), apply: applyTeamStats },
            { key: "goalies", path: Nif.goalieLeadersUrl(apiBase, tournamentId), apply: applyGoalies }
        ]
        runJobs(jobs, cb)
    }

    function runJobs(jobs, cb) {
        var failed = null
        var left = jobs.length
        if (left === 0) {
            finishRefresh(null, cb)
            return
        }
        for (var i = 0; i < jobs.length; i++) {
            fetchJob(jobs[i], function (err) {
                if (err && !failed) {
                    failed = err
                }
                if (--left === 0) {
                    finishRefresh(failed, cb)
                }
            })
        }
    }

    function fetchJob(job, cb) {
        apiGet(job.path, function (err, data) {
            if (err) {
                cb(err)
                return
            }
            job.apply(data)
            cb(null)
        })
    }

    function finishRefresh(err, cb) {
        if (err) {
            lastError = err
            failed(err)
        } else {
            lastError = ""
            lastUpdated = new Date().toLocaleTimeString()
            saveCache()
            updated()
        }
        setBusy(false)
        if (cb) {
            cb(err)
        }
    }

    function setBusy(b) {
        busy = b
    }

    // ------------------------------------------------------------------
    // section parsers (store raw arrays; views normalize/sort via Nif.*)
    // ------------------------------------------------------------------

    function applyStandings(data) {
        var list = data || []
        standings = list.map(function (s, i) { return Nif.normalizeStanding(s, i) })
        standings.sort(function (a, b) { return a.position - b.position })
    }

    function applyMatches(data) {
        var list = (data && data.matches) || []
        var now = new Date()
        var normalized = list.map(function (m) { return Nif.normalizeMatch(m, now) })
        for (var i = 0; i < normalized.length; i++) {
            normalized[i].section = Nif.matchSection(normalized[i], now)
        }
        matches = Nif.sortMatches(normalized)
    }

    function applyTeams(data) {
        teams = (data && data.teams) || []
    }

    function applyPlayers(data) {
        players = (data || []).map(function (p) { return Nif.normalizePlayer(p) })
    }

    function applyTeamStats(data) {
        teamStats = (data || []).map(function (t) { return Nif.normalizeTeamStat(t) })
    }

    function applyGoalies(data) {
        goalies = (data || []).map(function (g) { return Nif.normalizeGoalie(g) })
    }

    // ------------------------------------------------------------------
    // live + targeted refresh
    // ------------------------------------------------------------------

    function refreshLive() {
        if (busy || tournamentId === 0) {
            return
        }
        apiGet(Nif.matchesUrl(apiBase, tournamentId), function (err, data) {
            if (!err) {
                applyMatches(data)
            }
            apiGet(Nif.standingsUrl(apiBase, tournamentId), function (err2, data2) {
                if (!err2) {
                    applyStandings(data2)
                }
                if (!err && !err2) {
                    lastUpdated = new Date().toLocaleTimeString()
                    saveCache()
                    updated()
                }
            })
        })
    }

    function refreshMatches(cb) {
        if (tournamentId === 0) {
            cb("Ingen turnering valgt")
            return
        }
        setBusy(true)
        apiGet(Nif.matchesUrl(apiBase, tournamentId), function (err, data) {
            if (!err) {
                applyMatches(data)
                lastUpdated = new Date().toLocaleTimeString()
                saveCache()
                updated()
            } else {
                lastError = err
                failed(err)
            }
            setBusy(false)
            if (cb) {
                cb(err)
            }
        })
    }

    // ------------------------------------------------------------------
    // detail fetchers
    // ------------------------------------------------------------------

    function fetchMatchDetail(matchId, cb) {
        var detail = { matchId: matchId, match: null, periods: [], goals: [], penalties: [], players: [], goalies: [], roster: [] }
        var jobs = [
            { path: Nif.matchUrl(apiBase, matchId), set: function (d) { detail.match = d } },
            { path: Nif.incidentsUrl(apiBase, matchId), set: function (d) { detail.periods = (d && d.matchPeriodResults) || [] } },
            { path: Nif.matchGoalsUrl(apiBase, matchId), set: function (d) { detail.goals = (d || []).map(function (g) { return Nif.normalizeGoal(g) }) } },
            { path: Nif.matchPenaltiesUrl(apiBase, matchId), set: function (d) { detail.penalties = (d || []).map(function (p) { return Nif.normalizePenalty(p) }) } },
            { path: Nif.matchPlayersUrl(apiBase, matchId), set: function (d) { detail.players = d || [] } },
            { path: Nif.matchGoalieLeadersUrl(apiBase, matchId), set: function (d) { detail.goalies = d || [] } },
            { path: Nif.matchTeamMembersUrl(apiBase, matchId), set: function (d) { detail.roster = d || [] } }
        ]
        runDetailJobs(jobs, detail, cb)
    }

    function fetchTeamDetail(team, cb) {
        var info = { team: team, clubTeams: [], roster: [], upcoming: [] }
        var clubOrgId = team.clubOrgId
        var teamOrgId = team.teamId
        var jobs = [
            { path: Nif.clubTeamsUrl(apiBase, clubOrgId), set: function (d) { info.clubTeams = d || [] } },
            { path: Nif.rosterUrl(apiBase, teamOrgId), set: function (d) { info.roster = d || [] } },
            { path: Nif.scheduledMatchesUrl(apiBase, clubOrgId, tournamentId), set: function (d) { info.upcoming = d || [] } }
        ]
        runDetailJobs(jobs, info, cb)
    }

    function runDetailJobs(jobs, target, cb) {
        var left = jobs.length
        var failedMsg = null
        for (var i = 0; i < jobs.length; i++) {
            fetchDetailJob(jobs[i], function (err) {
                if (err) {
                    failedMsg = failedMsg || err
                }
                if (--left === 0) {
                    cb(failedMsg, target)
                }
            })
        }
    }

    function fetchDetailJob(job, cb) {
        apiGet(job.path, function (err, data) {
            if (!err) {
                job.set(data)
            }
            cb(err, data)
        })
    }
}
