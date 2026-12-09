# Task umar-update_indicator_report

| | |
|---|---|
| Task Scheduler | `\umar-update_indicator_report` |
| Kdaj | dnevno 11:15 (po SURS) |
| .bat | `batch-scripts/update_report.bat` |
| Log | `logs/update_indicator_report.Rout` |
| Email (ime runa) | — |
| R | 4.1.3 |
| Teče po | — |
| Pred | — |
| Ponovni zagon | varen |

## Ponovni zagon

V Task Schedulerju desni klik na task → Run, ali poženi .bat. Izid je v logu zgoraj in v mailu bota.

## Koraki

```mermaid
flowchart LR
  platform_SURS["platform_SURS<br/>SURS tabele na platformi"]:::store
  out_indicator_report["out_indicator_report<br/>poročilo o indikatorjih"]:::output
  subgraph task_umar_update_indicator_report["task: umar-update_indicator_report"]
    indicator_report["indicator_report"]:::step
  end
  style task_umar_update_indicator_report fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  platform_SURS --> indicator_report
  indicator_report --> out_indicator_report
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Napaja

- [out_indicator_report](output-out_indicator_report.md)
