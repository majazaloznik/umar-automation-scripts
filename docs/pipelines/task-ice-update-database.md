# Task ice-update-database

| | |
|---|---|
| Task Scheduler | `\ice-update-database` |
| Kdaj | dnevno 07:00 |
| .bat | `batch-scripts/ice_update_database.bat` |
| Log | `logs/ice_update_database.Rout` |
| Email (ime runa) | ice_update_database |
| R | 4.5.2 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  src_ice["src_ice"]:::source
  platform_ICE["platform_ICE<br/>ICE tabele na platformi (GASO…"]:::store
  out_latest_daily["out_latest_daily<br/>zadnji podatki dnevnih serij …"]:::output
  subgraph task_ice_update_database["task: ice-update-database"]
    ice_import["ice_import"]:::step
    refresh_views_ice["refresh_views_ice"]:::step
  end
  style task_ice_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_ice --> ice_import
  ice_import --> platform_ICE
  platform_ICE --> refresh_views_ice
  refresh_views_ice --> out_latest_daily
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Napaja

- [out_latest_daily](output-out_latest_daily.md)
