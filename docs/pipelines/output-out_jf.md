# pogledi javnih financ (jf_full, jf_letni, jf_cetrtletni, jf_kumulative) na mat. pogledih mat_annual_yoy, mat_quarterly_yoy, mat_kumulative

`out_jf` · pogled v bazi (Power Query) · platform: views.jf_*; osvežuje jih samo MF runner

Uporabniki: TODO

## Od kod pride

```mermaid
flowchart LR
  platform_MF["platform_MF<br/>MF blagajne na platformi"]:::store
  out_jf["out_jf<br/>pogledi javnih financ (jf_ful…"]:::output
  subgraph task_mf_update_database["task: mf_update_database"]
    mf_import["mf_import"]:::step
    refresh_views_mf["refresh_views_mf"]:::step
  end
  style task_mf_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  mf_import --> platform_MF
  platform_MF --> refresh_views_mf
  refresh_views_mf --> out_jf
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Viri

| Vir | Kdo | Kje | Kdaj pride | Preverjanje |
|---|---|---|---|---|

## Taski

| Task | Kdaj | .bat | Log |
|---|---|---|---|
| [mf_update_database](task-mf_update_database.md) | mesečno, prvi in zadnji delovni dan 10:15 | `batch-scripts/mf_update_database.bat` | `logs/mf_update.Rout` |
