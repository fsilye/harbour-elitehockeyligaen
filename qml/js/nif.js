.pragma library

// NIF Data API (data.nif.no) endpoint builders, selection and parsing helpers.
// Pure functions only - no I/O - so they can be unit tested off-device.

var SPORT_ID = 152; // ishockey
var ORG_ID = 373;   // Norges Ishockeyforbundet

var DEFAULT_API_BASE = "https://data.nif.no/api/v1";
var DEFAULT_TOKEN_URL = "https://id.nif.no/connect/token";
var DEFAULT_SCOPE = "data_ta_read data_icehockey_read data_org_read " +
    "data_activity_read data_ta_scheduledmatches_read data_ta_matchincidents_read " +
    "data_tateams_read data_scheduledmatches_sport_read data_venuematch_read data_broadcast_read";

var WEEKDAYS_NO = ["søndag", "mandag", "tirsdag", "onsdag", "torsdag", "fredag", "lørdag"];

// ---------------------------------------------------------------------------
// Endpoint URLs
// ---------------------------------------------------------------------------

function seasonsUrl(apiBase, year) {
    return apiBase + "/ta/Seasons/?sportId=" + SPORT_ID + "&year=" + year + "&orgId=" + ORG_ID;
}

function tournamentsInSeasonUrl(apiBase, seasonId) {
    return apiBase + "/ta/Tournament/Season/" + seasonId;
}

function tournamentUrl(apiBase, tournamentId) {
    return apiBase + "/ta/Tournament?tournamentId=" + tournamentId;
}

function standingsUrl(apiBase, tournamentId) {
    return apiBase + "/ta/TournamentStandings?tournamentId=" + tournamentId;
}

function matchesUrl(apiBase, tournamentId) {
    return apiBase + "/ta/TournamentMatches/?tournamentId=" + tournamentId;
}

function teamsUrl(apiBase, tournamentId) {
    return apiBase + "/ta/TournamentTeams?tournamentId=" + tournamentId;
}

function playersUrl(apiBase, tournamentId) {
    return apiBase + "/icehockey/TournamentPlayers/" + tournamentId;
}

function teamStatsUrl(apiBase, tournamentId) {
    return apiBase + "/icehockey/TeamStatistics/" + tournamentId;
}

function goalieLeadersUrl(apiBase, tournamentId) {
    return apiBase + "/icehockey/TournamentGoalieLeaders/" + tournamentId;
}

function matchUrl(apiBase, matchId) {
    return apiBase + "/ta/Match?matchId=" + matchId;
}

function incidentsUrl(apiBase, matchId) {
    return apiBase + "/ta/MatchIncidents?matchId=" + matchId;
}

function matchGoalsUrl(apiBase, matchId) {
    return apiBase + "/icehockey/Match/Goals/" + matchId;
}

function matchPlayersUrl(apiBase, matchId) {
    return apiBase + "/icehockey/Match/Players/" + matchId;
}

function matchPenaltiesUrl(apiBase, matchId) {
    return apiBase + "/icehockey/Match/Penalties/" + matchId;
}

function matchShootoutsUrl(apiBase, matchId) {
    return apiBase + "/icehockey/Match/ShootOuts/" + matchId;
}

function matchGoalieLeadersUrl(apiBase, matchId) {
    return apiBase + "/icehockey/Match/GoalieLeaders/" + matchId;
}

function matchTeamMembersUrl(apiBase, matchId) {
    return apiBase + "/ta/MatchTeamMembers/" + matchId;
}

function clubTeamsUrl(apiBase, clubOrgId) {
    return apiBase + "/org/Teams?orgId=" + clubOrgId + "&sportId=" + SPORT_ID;
}

function rosterUrl(apiBase, teamOrgId) {
    return apiBase + "/ta/TeamMembers/" + teamOrgId;
}

function scheduledMatchesUrl(apiBase, orgId, tournamentId) {
    return apiBase + "/ta/ScheduledMatches/" + orgId + "?tournamentId=" + tournamentId;
}

// ---------------------------------------------------------------------------
// Date / time helpers
// ---------------------------------------------------------------------------

function parseDate(s) {
    if (!s) {
        return null;
    }
    var m = /^(\d{4})-(\d{2})-(\d{2})[T ](\d{2})?:?(\d{2})?/.exec(s);
    if (m) {
        return new Date(+m[1], +m[2] - 1, +m[3], +(m[4] || 0), +(m[5] || 0));
    }
    m = /^(\d{2})\/(\d{2})\/(\d{4})/.exec(s); // MM/DD/YYYY as used by Seasons
    if (m) {
        return new Date(+m[3], +m[1] - 1, +m[2]);
    }
    return null;
}

function pad2(n) {
    return (n < 10 ? "0" : "") + n;
}

function formatDate(d) {
    if (!d) {
        return "";
    }
    return pad2(d.getDate()) + "." + pad2(d.getMonth() + 1) + "." + d.getFullYear();
}

function formatDateLong(d) {
    if (!d) {
        return "";
    }
    return WEEKDAYS_NO[d.getDay()] + " " + formatDate(d);
}

function formatTime(t) {
    if (t === null || t === undefined || t === "") {
        return "";
    }
    var s = String(t);
    while (s.length < 4) {
        s = "0" + s;
    }
    return s.substring(0, s.length - 2) + ":" + s.substring(s.length - 2);
}

// seconds within a period -> "m:ss"
function formatClock(sec) {
    var n = parseInt(sec);
    if (isNaN(n)) {
        return String(sec || "");
    }
    var m = Math.floor(n / 60);
    var s = n % 60;
    return m + ":" + pad2(s);
}

// fraction 0..1 -> percent number with one decimal
function toPercent(frac) {
    var n = parseFloat(frac);
    if (isNaN(n)) {
        return 0;
    }
    return Math.round(n * 1000) / 10;
}

function isSameDay(a, b) {
    return a && b && a.getFullYear() === b.getFullYear() &&
            a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
}

// ---------------------------------------------------------------------------
// Selection helpers
// ---------------------------------------------------------------------------

function pickSeason(seasonsResponse, now) {
    var list = (seasonsResponse && seasonsResponse.seasons) || [];
    var fallback = null;
    for (var i = 0; i < list.length; i++) {
        var s = list[i];
        if (String(s.orgIdOwner) !== String(ORG_ID)) {
            continue;
        }
        var from = parseDate(s.seasonDateFrom);
        var to = parseDate(s.seasonDateTo);
        if (from && to && from <= now && now <= to) {
            return s;
        }
        if (from && (!fallback || from > parseDate(fallback.seasonDateFrom))) {
            fallback = s;
        }
    }
    return fallback;
}

function pickEhlTournament(seasonResponse) {
    var list = (seasonResponse && seasonResponse.tournamentsInSeason) || [];
    var fallback = null;
    for (var i = 0; i < list.length; i++) {
        var t = list[i];
        var name = (t.tournamentName || "").toLowerCase();
        if (name === "ehl") {
            return t;
        }
        if (name.indexOf("ehl") === 0 && name.indexOf("treningskamper") === -1 &&
                t.isResultPublished && !fallback) {
            fallback = t;
        }
    }
    return fallback;
}

// ---------------------------------------------------------------------------
// Match helpers
// ---------------------------------------------------------------------------

function shortTeamName(name) {
    if (!name) {
        return "";
    }
    return String(name).replace(/\s*-\s*MEN.*$/i, "").trim();
}

function matchIsFinished(m) {
    return !!(m.matchResult && m.matchResult.matchEndResult);
}

function matchStatus(m, now) {
    if (matchIsFinished(m)) {
        return "finished";
    }
    var d = parseDate(m.matchDate);
    if (d && isSameDay(d, now) && m.liveArena) {
        return "live";
    }
    return "scheduled";
}

function normalizeMatch(m, now) {
    var r = m.matchResult || {};
    return {
        matchId: m.matchId,
        matchNo: m.matchNo,
        roundName: m.roundName || "",
        home: m.hometeamOrgName || shortTeamName(m.hometeam),
        away: m.awayteamOrgName || shortTeamName(m.awayteam),
        homeFull: shortTeamName(m.hometeam),
        awayFull: shortTeamName(m.awayteam),
        homeClubOrgId: m.hometeamClubOrgId,
        awayClubOrgId: m.awayteamClubOrgId,
        venue: m.activityAreaName || "",
        date: m.matchDate || "",
        startTime: m.matchStartTime,
        spectators: m.spectators || 0,
        homeGoals: r.homeGoals,
        awayGoals: r.awayGoals,
        result: r.matchEndResult || "",
        status: matchStatus(m, now),
        lastChange: m.lastChangeDate || ""
    };
}

function sortMatches(list) {
    var rank = { live: 0, finished: 1, scheduled: 2 };
    return list.slice().sort(function (a, b) {
        var ra = rank[a.status] !== undefined ? rank[a.status] : 3;
        var rb = rank[b.status] !== undefined ? rank[b.status] : 3;
        if (ra !== rb) {
            return ra - rb;
        }
        var da = parseDate(a.date) || new Date(0);
        var db = parseDate(b.date) || new Date(0);
        if (ra === 1) { // finished: newest first
            return db - da;
        }
        return da - db;
    });
}

function matchSection(m, now) {
    var d = parseDate(m.date);
    if (!d) {
        return "";
    }
    if (isSameDay(d, now)) {
        return "I dag";
    }
    var yesterday = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 1);
    if (isSameDay(d, yesterday)) {
        return "I går";
    }
    return formatDateLong(d);
}

// ---------------------------------------------------------------------------
// Standings / stats helpers
// ---------------------------------------------------------------------------

function normalizeStanding(s, index) {
    return {
        position: s.position || index + 1,
        orgId: s.orgId,
        team: s.orgName || "",
        matches: s.matches || 0,
        wins: s.victories || 0,
        draws: s.draws || 0,
        losses: s.losses || 0,
        goalsFor: s.goalsScored || 0,
        goalsAgainst: s.goalsConceeded || 0,
        goalDiff: s.goalDifference || 0,
        points: s.totalPoints || 0
    };
}

function normalizePlayer(p) {
    return {
        rank: p.rank || 0,
        personId: p.personId,
        name: ((p.firstName || "") + " " + (p.lastName || "")).trim(),
        team: p.teamShortName || p.teamName || "",
        games: p.gamesPlayed || 0,
        goals: p.goalsScored || 0,
        assists: p.assists || 0,
        points: p.points || p.pts || 0,
        pim: p.pim || 0,
        position: p.position || "",
        plusMinus: p.plusMinus || 0
    };
}

function sortPlayers(players, key) {
    var k = key || "points";
    return players.slice().sort(function (a, b) {
        if (b[k] !== a[k]) {
            return b[k] - a[k];
        }
        return a.name.localeCompare(b.name);
    });
}

function normalizeGoalie(g) {
    return {
        rank: g.rank || 0,
        personId: g.personId,
        name: ((g.firstName || "") + " " + (g.lastName || "")).trim(),
        team: g.teamShortName || g.teamName || "",
        games: g.gamesPlayed || 0,
        wins: g.wins || 0,
        losses: g.losses || 0,
        so: g.so || 0,
        ga: g.ga || 0,
        gaa: g.gaa || 0,
        svPct: toPercent(g.svPct)
    };
}

function normalizeTeamStat(t) {
    return {
        team: t.teamName || "",
        games: t.gp || 0,
        ppg: t.ppgf || 0,
        ppa: t.ppga || 0,
        ppPct: toPercent(t.ppPct),
        pkPct: toPercent(t.pkPct),
        shots: t.tsh || 0,
        faceoffs: toPercent(t.faceoffsWinPct)
    };
}

function findTeam(teams, name) {
    if (!teams || !name) {
        return null;
    }
    var needle = String(name).toLowerCase().trim();
    for (var i = 0; i < teams.length; i++) {
        var t = teams[i];
        var hay = String(t.team || "").toLowerCase().trim();
        if (hay === needle || hay.indexOf(needle) === 0) {
            return t;
        }
    }
    return null;
}

function normalizeGoal(g) {
    var assists = [];
    if (g.firstAssistLastName) {
        assists.push((g.firstAssistFirstName + " " + g.firstAssistLastName).trim());
    }
    if (g.secondAssistLastName) {
        assists.push((g.secondAssistFirstName + " " + g.secondAssistLastName).trim());
    }
    return {
        period: g.periodName || "",
        time: formatClock(g.periodTime),
        scorer: ((g.firstName || "") + " " + (g.lastName || "")).trim(),
        shirtNo: g.shirtNo,
        team: g.teamName || "",
        home: g.homeOrAwayTeam === "H",
        goalType: g.goalType || "",
        assists: assists,
        emptyNet: !!g.emptyNet,
        penaltyShot: !!g.penaltyShot,
        gwg: !!g.gameWinningGoal
    };
}

function normalizePenalty(p) {
    return {
        period: p.servingStartPeriodName || "",
        player: ((p.firstName || "") + " " + (p.lastName || "")).trim(),
        team: p.teamName || "",
        minutes: p.severityMinutes || 0,
        infraction: p.infractionType || ""
    };
}
