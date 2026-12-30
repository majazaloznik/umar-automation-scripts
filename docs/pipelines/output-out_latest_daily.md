# zadnji podatki dnevnih serij na platformi (ICE, Bloomberg; kmalu GORIVA)

`out_latest_daily` · pogled v bazi (Power Query) · platform: views.latest_data_points_daily_view (kopija mat. pogleda views.mat_latest_data_points_daily)

Uporabniki: TODO

## Od kod pride

```mermaid
flowchart LR
  src_ice["src_ice"]:::source
  src_udb_metadata["src_udb_metadata<br/>UDB"]:::source
  src_donosnosti["src_donosnosti<br/>MP"]:::source
  platform_BLOOMBERG["platform_BLOOMBERG<br/>Bloomberg donosnosti (D in M)…"]:::store
  platform_ICE["platform_ICE<br/>ICE tabele na platformi (GASO…"]:::store
  out_latest_daily["out_latest_daily<br/>zadnji podatki dnevnih serij …"]:::output
  subgraph task_donosnosti_update_database["task: donosnosti-update-database"]
    donosnosti_import["donosnosti_import"]:::step
    refresh_views_donosnosti["refresh_views_donosnosti"]:::step
  end
  style task_donosnosti_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_ice_update_database["task: ice-update-database"]
    ice_import["ice_import"]:::step
    refresh_views_ice["refresh_views_ice"]:::step
  end
  style task_ice_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_donosnosti --> donosnosti_import
  src_udb_metadata --> donosnosti_import
  donosnosti_import --> platform_BLOOMBERG
  platform_BLOOMBERG --> refresh_views_donosnosti
  refresh_views_donosnosti --> out_latest_daily
  src_ice --> ice_import
  ice_import --> platform_ICE
  platform_ICE --> refresh_views_ice
  refresh_views_ice --> out_latest_daily
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Viri

| Vir | Kdo | Kje | Kdaj pride | Preverjanje |
|---|---|---|---|---|
| dnevne donosnosti 10-letnih obveznic (Bloomberg, 10 držav) | MP | data/donosnosti/Donosnosti_10Ya.xlsx, list RAW DATA | Marjan osveži iz Bloomberga približno enkrat tedensko | bloki po glavi "Date"; spremenjena struktura ali nabor držav ustavi uvoz; datoteka starejša od 10 dni javi ISSUES |
| metapodatki davčnih serij | UDB | umar-data/UDB/umar_serije_metadata_UDB.xlsx | ročno, ob novih serijah | — |
| ICE gasoil futures | — | ICE | samodejno, delovni dnevi | — |

## Taski

| Task | Kdaj | .bat | Log |
|---|---|---|---|
| [donosnosti-update-database](task-donosnosti-update-database.md) | dnevno 12:00 | `batch-scripts/donosnosti_update_database.bat` | `logs/donosnosti_update_database.Rout` |
| [ice-update-database](task-ice-update-database.md) | dnevno 07:00 | `batch-scripts/ice_update_database.bat` | `logs/ice_update_database.Rout` |
