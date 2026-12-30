# Task goriva-update-database

| | |
|---|---|
| Task Scheduler | `\goriva-update-database` |
| Kdaj | dnevno 04:30 |
| .bat | `batch-scripts/goriva_update_database.bat` |
| Log | `logs/goriva_update_database.Rout` |
| Email (ime runa) | goriva_update_database |
| R | 4.5.2 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  src_goriva["src_goriva"]:::source
  platform_GORIVA["platform_GORIVA<br/>GORIVA tabela na platformi (F…"]:::store
  subgraph task_goriva_update_database["task: goriva-update-database"]
    goriva_import["goriva_import"]:::step
  end
  style task_goriva_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_goriva --> goriva_import
  goriva_import --> platform_GORIVA
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

