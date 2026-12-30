# Task zrsz-update-database

| | |
|---|---|
| Task Scheduler | `\zrsz-update-database` |
| Kdaj | mesečno 4. in 5. ob 09:00 |
| .bat | `batch-scripts/zrsz_update_database.bat` |
| Log | `logs/zrsz_update_database.Rout` |
| Email (ime runa) | zrsz_update_database |
| R | 4.5.2 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  src_zrsz["src_zrsz"]:::source
  platform_ZRSZ["platform_ZRSZ<br/>ZRSZ tabele na platformi"]:::store
  out_latest["out_latest<br/>zadnji podatki vseh mesečnih,…"]:::output
  subgraph task_zrsz_update_database["task: zrsz-update-database"]
    zrsz_import["zrsz_import"]:::step
    refresh_views_zrsz["refresh_views_zrsz"]:::step
  end
  style task_zrsz_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_zrsz --> zrsz_import
  zrsz_import --> platform_ZRSZ
  platform_ZRSZ --> refresh_views_zrsz
  refresh_views_zrsz --> out_latest
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Napaja

- [out_latest](output-out_latest.md)
