# Task desez-update-database-daily

| | |
|---|---|
| Task Scheduler | `\desez-update-database-daily` |
| Kdaj | dnevno 14:00 |
| .bat | `batch-scripts/desez_update_database.bat` |
| Log | `logs/desez_update_database.Rout` |
| Email (ime runa) | desez_update_database |
| R | 4.5.2 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  src_desez["src_desez<br/>DR"]:::source
  platform_DESEZ["platform_DESEZ<br/>desezonirane tabele na platfo…"]:::store
  out_latest["out_latest<br/>zadnji podatki vseh mesečnih,…"]:::output
  subgraph task_desez_update_database_daily["task: desez-update-database-daily"]
    desez_import["desez_import"]:::step
    refresh_views_desez["refresh_views_desez"]:::step
    desez_grafi["desez_grafi"]:::step
    spegu_trg_dela["spegu_trg_dela"]:::step
  end
  style task_desez_update_database_daily fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_desez --> desez_import
  desez_import --> platform_DESEZ
  platform_DESEZ --> refresh_views_desez
  refresh_views_desez --> out_latest
  platform_DESEZ --> desez_grafi
  platform_DESEZ --> spegu_trg_dela
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Napaja

- [out_latest](output-out_latest.md)
