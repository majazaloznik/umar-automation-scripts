# Task donosnosti-update-database

| | |
|---|---|
| Task Scheduler | `\donosnosti-update-database` |
| Kdaj | dnevno 12:00 |
| .bat | `batch-scripts/donosnosti_update_database.bat` |
| Log | `logs/donosnosti_update_database.Rout` |
| Email (ime runa) | donosnosti_update_database |
| R | 4.5.2 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  src_udb_metadata["src_udb_metadata<br/>UDB"]:::source
  src_donosnosti["src_donosnosti<br/>MP"]:::source
  platform_BLOOMBERG["platform_BLOOMBERG<br/>Bloomberg donosnosti (D in M)…"]:::store
  subgraph task_donosnosti_update_database["task: donosnosti-update-database"]
    donosnosti_import["donosnosti_import"]:::step
  end
  style task_donosnosti_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_donosnosti --> donosnosti_import
  src_udb_metadata --> donosnosti_import
  donosnosti_import --> platform_BLOOMBERG
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

