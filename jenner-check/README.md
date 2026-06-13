# Jenner compatibility tests

This folder was added by a pull request from the
[Jenner](https://jenneranalytics.com) project. Jenner is a SAS-compatible
engine that runs SAS code through an API, with support for more than 200
SAS procedures. Each `tNNN_*` subdirectory is a self-contained bundle built
from code in this repository, so you can watch your own program run on
Jenner with no local setup.

## What's in here

```
jenner-check/
├── README.md                     # this file
├── run_jenner.sh                 # runner (POSTs each bundle to the Jenner API)
├── run_jenner.sas                # SAS-side runner (optional)
├── run_jenner.bat                # Windows runner (optional)
├── t001_player_ba_macro/
│   ├── script.sas                # the SAS under test
│   ├── autoexec.sas              # options applied before the script
│   ├── expected.json             # stable fields pinned from a passing run
│   ├── expected/                 # log, listing, and artifact URLs captured
│   └── meta.json                 # provenance (source file + notes)
└── t002_player_ba_macro_mauer/
    └── …
```

Both bundles run your `%player_ba` macro. The only change from
`ProjectFinalDraft2-1.sas` is the data source: instead of reading the
Retrosheet zip at a hard-coded path, each bundle embeds a sample of your own
event lines inline, so it runs anywhere.

- `t001_player_ba_macro` — `%player_ba(year=2009, player_name=Derek Jeter)`
  on 2009 Yankees data.
- `t002_player_ba_macro_mauer` — `%player_ba(year=2015, player_name=Joe Mauer)`
  on 2015 Twins data.

## How to run it

From inside this folder:

```bash
./run_jenner.sh --all
```

That submits each bundle to the Jenner API and prints a pass/fail summary.
To run a single bundle:

```bash
./run_jenner.sh t001_player_ba_macro
```

You can also paste either `script.sas` into the hosted workspace at
[jenneranalytics.com](https://jenneranalytics.com) and run it there.

## What each bundle produces

The macro builds the by-month and by-opponent batting-average tables
(`ba_by_month`, `ba_by_opp`) and the two `PROC SGPLOT` bar charts. The
`expected/` folder holds the log, the listing, and links to the chart images
and datasets from the run we captured. Those links point to a specific run
and expire over time — re-running the bundle regenerates them.

## Don't want future PRs from us?

Reply to this PR with `no-more-prs` (case-insensitive) anywhere in a
comment, or open an issue titled `jenner-check: opt out`. We'll record your
repo as do-not-contact and stop automated PRs.

## About this project

Jenner is available for Mac on the Apple App Store, and by license for
Windows and Linux. Full context is at
[jenneranalytics.com](https://jenneranalytics.com).
