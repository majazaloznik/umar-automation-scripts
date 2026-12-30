# zadnji podatki vseh mesečnih, četrtletnih in letnih serij na platformi (brez dnevnih)

`out_latest` · pogled v bazi (Power Query) · platform: views.latest_data_points_view (kopija mat. pogleda views.mat_latest_data_points)

Uporabniki: TODO

## Od kod pride

```mermaid
flowchart LR
  src_surs["src_surs"]:::source
  src_bs["src_bs"]:::source
  src_eurostat["src_eurostat"]:::source
  src_ecb["src_ecb"]:::source
  src_udb_metadata["src_udb_metadata<br/>UDB"]:::source
  src_wb_cmo["src_wb_cmo"]:::source
  src_elektrika["src_elektrika<br/>AK"]:::source
  src_fin_distress["src_fin_distress<br/>HM"]:::source
  src_denis_place["src_denis_place<br/>DR"]:::source
  src_smtk["src_smtk<br/>AK"]:::source
  src_mf_trosarine["src_mf_trosarine<br/>LF"]:::source
  src_desez["src_desez<br/>DR"]:::source
  src_donosnosti["src_donosnosti<br/>MP"]:::source
  src_zrsz["src_zrsz"]:::source
  src_zrsz_min["src_zrsz_min<br/>DR"]:::source
  platform_SURS["platform_SURS<br/>SURS tabele na platformi"]:::store
  platform_BS["platform_BS<br/>BS tabele na platformi"]:::store
  platform_ZRSZ["platform_ZRSZ<br/>ZRSZ tabele na platformi"]:::store
  platform_DESEZ["platform_DESEZ<br/>desezonirane tabele na platfo…"]:::store
  platform_EUROSTAT["platform_EUROSTAT<br/>Eurostat tabele na platformi"]:::store
  platform_ECB["platform_ECB<br/>ECB tabele na platformi"]:::store
  platform_BLOOMBERG["platform_BLOOMBERG<br/>Bloomberg donosnosti (D in M)…"]:::store
  platform_MF["platform_MF<br/>MF blagajne na platformi"]:::store
  platform_UMAR_AK["platform_UMAR_AK<br/>tabele AK0xx na platformi"]:::store
  platform_UMAR_DR["platform_UMAR_DR<br/>tabele DR0xx na platformi"]:::store
  platform_UMAR_HM["platform_UMAR_HM<br/>tabele HM0xx na platformi"]:::store
  platform_UMAR_JK["platform_UMAR_JK<br/>tabele JK001, JK002 na platfo…"]:::store
  platform_UMAR_LF["platform_UMAR_LF<br/>tabele LF0xx na platformi"]:::store
  platform_UMAR_UB["platform_UMAR_UB<br/>tabele UB0xx na platformi"]:::store
  platform_UMAR_other["platform_UMAR_other<br/>ostale UMAR tabele na platfor…"]:::store
  umardata_AK["umardata_AK<br/>umar-data/AK/umar_serije_poda…"]:::store
  umardata_DR["umardata_DR<br/>umar-data/DR/umar_serije_poda…"]:::store
  umardata_HM["umardata_HM<br/>umar-data/HM/umar_serije_poda…"]:::store
  umardata_JK["umardata_JK<br/>umar-data/JK/umar_serije_poda…"]:::store
  umardata_LF["umardata_LF<br/>umar-data/LF/umar_serije_poda…"]:::store
  umardata_UB["umardata_UB<br/>umar-data/UB/umar_serije_poda…"]:::store
  umardata_other["umardata_other<br/>ostale mape v umar-data (AJPE…"]:::store
  out_latest["out_latest<br/>zadnji podatki vseh mesečnih,…"]:::output
  subgraph task_bs_update_database_daily["task: bs-update-database-daily"]
    bs_import["bs_import"]:::step
    refresh_views_bs["refresh_views_bs"]:::step
  end
  style task_bs_update_database_daily fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_umar_add_data["task: umar-add_data"]
    feed_commodity_prices_UB["feed_commodity_prices_UB"]:::step
    feed_elektrika_AK["feed_elektrika_AK"]:::step
    feed_fin_vzdrznost_HM["feed_fin_vzdrznost_HM"]:::step
    feed_place_DR["feed_place_DR"]:::step
    feed_smtk_JK["feed_smtk_JK"]:::step
    feed_trosarine_LF["feed_trosarine_LF"]:::step
    feed_brezposelni_DR["feed_brezposelni_DR"]:::step
    ingest_AK["ingest_AK"]:::step
    ingest_DR["ingest_DR"]:::step
    ingest_HM["ingest_HM"]:::step
    ingest_JK["ingest_JK"]:::step
    ingest_LF["ingest_LF"]:::step
    ingest_UB["ingest_UB"]:::step
    ingest_other["ingest_other"]:::step
    refresh_views_umar_data["refresh_views_umar_data"]:::step
  end
  style task_umar_add_data fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_desez_update_database_daily["task: desez-update-database-daily"]
    desez_import["desez_import"]:::step
    refresh_views_desez["refresh_views_desez"]:::step
  end
  style task_desez_update_database_daily fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_zrsz_update_database["task: zrsz-update-database"]
    zrsz_import["zrsz_import"]:::step
    refresh_views_zrsz["refresh_views_zrsz"]:::step
  end
  style task_zrsz_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_surs_update_database["task: surs-update-database"]
    surs_import["surs_import"]:::step
    refresh_views_surs["refresh_views_surs"]:::step
  end
  style task_surs_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_ecb_update_database["task: ecb-update-database"]
    ecb_import["ecb_import"]:::step
    refresh_views_ecb["refresh_views_ecb"]:::step
  end
  style task_ecb_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_eurostat_update_database["task: eurostat-update-database"]
    eurostat_import["eurostat_import"]:::step
    refresh_views_eurostat["refresh_views_eurostat"]:::step
  end
  style task_eurostat_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_donosnosti_update_database["task: donosnosti-update-database"]
    donosnosti_import["donosnosti_import"]:::step
    refresh_views_donosnosti["refresh_views_donosnosti"]:::step
  end
  style task_donosnosti_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  subgraph task_mf_update_database["task: mf_update_database"]
    mf_import["mf_import"]:::step
    refresh_views_mf["refresh_views_mf"]:::step
  end
  style task_mf_update_database fill:none,stroke:#888780,stroke-dasharray:4 3,color:#888780
  src_bs --> bs_import
  bs_import --> platform_BS
  platform_BS --> refresh_views_bs
  refresh_views_bs --> out_latest
  src_wb_cmo --> feed_commodity_prices_UB
  feed_commodity_prices_UB --> umardata_UB
  src_elektrika --> feed_elektrika_AK
  feed_elektrika_AK --> umardata_AK
  src_fin_distress --> feed_fin_vzdrznost_HM
  feed_fin_vzdrznost_HM --> umardata_HM
  src_denis_place --> feed_place_DR
  feed_place_DR --> umardata_DR
  src_smtk --> feed_smtk_JK
  feed_smtk_JK --> umardata_JK
  src_mf_trosarine --> feed_trosarine_LF
  feed_trosarine_LF --> umardata_LF
  src_zrsz_min --> feed_brezposelni_DR
  feed_brezposelni_DR --> umardata_DR
  umardata_AK --> ingest_AK
  ingest_AK --> platform_UMAR_AK
  umardata_DR --> ingest_DR
  ingest_DR --> platform_UMAR_DR
  umardata_HM --> ingest_HM
  ingest_HM --> platform_UMAR_HM
  umardata_JK --> ingest_JK
  ingest_JK --> platform_UMAR_JK
  umardata_LF --> ingest_LF
  ingest_LF --> platform_UMAR_LF
  umardata_UB --> ingest_UB
  ingest_UB --> platform_UMAR_UB
  umardata_other --> ingest_other
  ingest_other --> platform_UMAR_other
  platform_UMAR_AK --> refresh_views_umar_data
  platform_UMAR_DR --> refresh_views_umar_data
  platform_UMAR_HM --> refresh_views_umar_data
  platform_UMAR_JK --> refresh_views_umar_data
  platform_UMAR_LF --> refresh_views_umar_data
  platform_UMAR_UB --> refresh_views_umar_data
  platform_UMAR_other --> refresh_views_umar_data
  refresh_views_umar_data --> out_latest
  src_desez --> desez_import
  desez_import --> platform_DESEZ
  platform_DESEZ --> refresh_views_desez
  refresh_views_desez --> out_latest
  src_zrsz --> zrsz_import
  zrsz_import --> platform_ZRSZ
  platform_ZRSZ --> refresh_views_zrsz
  refresh_views_zrsz --> out_latest
  src_surs --> surs_import
  surs_import --> platform_SURS
  platform_SURS --> refresh_views_surs
  refresh_views_surs --> out_latest
  src_ecb --> ecb_import
  ecb_import --> platform_ECB
  platform_ECB --> refresh_views_ecb
  refresh_views_ecb --> out_latest
  src_eurostat --> eurostat_import
  eurostat_import --> platform_EUROSTAT
  platform_EUROSTAT --> refresh_views_eurostat
  refresh_views_eurostat --> out_latest
  src_donosnosti --> donosnosti_import
  src_udb_metadata --> donosnosti_import
  donosnosti_import --> platform_BLOOMBERG
  platform_BLOOMBERG --> refresh_views_donosnosti
  refresh_views_donosnosti --> out_latest
  mf_import --> platform_MF
  platform_MF --> refresh_views_mf
  refresh_views_mf --> out_latest
  classDef source fill:#F0997B,stroke:#712B13,color:#4A1B0C,stroke-width:1px
  classDef step fill:#D3D1C7,stroke:#444441,color:#2C2C2A,stroke-width:1px
  classDef store fill:#5DCAA5,stroke:#085041,color:#04342C,stroke-width:1px
  classDef output fill:#AFA9EC,stroke:#3C3489,color:#26215C,stroke-width:1px
```

## Viri

| Vir | Kdo | Kje | Kdaj pride | Preverjanje |
|---|---|---|---|---|
| BS PX tabele | — | px.bsi.si | samodejno; BS objavlja nepravilno, zato tečemo dnevno | — |
| vse desezonirane serije (20 virov, DESEZONIRANJEfetchR::desezoniranje_config) | DR | DESEZONIRANJE/<področje>/... | Denis desezonira podatke in jih odloži v mapo obdobja | ime mape po vzorcu iz configa; manjkajoča ali napačno poimenovana mapa javi ISSUES |
| ZRSZ Trg dela v številkah (9 tabel, ZRSZfetchR::zrsz_meta()) | — | ess.gov.si/partnerji/trg-dela/trg-dela-v-stevilkah/ | samodejno, ZRSZ objavi v začetku meseca | vsaka tabela posebej; neuspel prenos ali branje javi ISSUES |
| SiStat PX tabele | — | pxweb.stat.si | samodejno, po koledarju objav SURS | — |
| ECB Data Portal | — | data.ecb.europa.eu | samodejno | — |
| Eurostat API | — | ec.europa.eu/eurostat | samodejno | — |
| dnevne donosnosti 10-letnih obveznic (Bloomberg, 10 držav) | MP | data/donosnosti/Donosnosti_10Ya.xlsx, list RAW DATA | Marjan osveži iz Bloomberga približno enkrat tedensko | bloki po glavi "Date"; spremenjena struktura ali nabor držav ustavi uvoz; datoteka starejša od 10 dni javi ISSUES |
| metapodatki davčnih serij | UDB | umar-data/UDB/umar_serije_metadata_UDB.xlsx | ročno, ob novih serijah | — |
| World Bank commodity prices (CMO) | — | worldbank.org/en/research/commodity-markets | samodejno, mesečno v začetku meseca | — |
| poraba elektrike po odjemnih skupinah | AK | data/elektrika/Poraba el. po odjemnih skupinah*.xlsx | Andrej odloži novo datoteko v mapo | — |
| finančna vzdržnost gospodinjstev | HM | data/fin.vzdrznost/FinancialDistress*.xlsx | ročno odložena datoteka | — |
| masa plač in prejemniki plač po SKD | DR | Users/DRogan/EO/Plače (nove SKD skupine).xlsx | Denis posodobi datoteko po objavi SURS (~45 dni po koncu meseca) | — |
| rezultati kratkoročnega dinamičnega faktorskega modela (nowcast BDP) | AK | Users/AKuštrin/Dinamični_faktorski_model/smtk_YYYY_qN.xlsx | Andrej odloži novo datoteko ob vsaki oceni modela; ob reestimaciji se spremenijo tudi pretekle vrednosti | feeder preveri imena stolpcev na listih Q in M; če Andrej v modelu kaj preimenuje, feeder ustavi in javi ISSUES z novimi imeni |
| mesečni podatki o trošarinah | LF | data/trosarine/ (ročno odloženo) | MF pošlje datoteko, ki jo je treba ročno odložiti v mapo | — |
| brezposelni po razlogih prijave/odjave | DR | data\brezposelni\MIN tabele\ MIN-1 in MIN-6 .xlsx tabele | MIN tabele odloži DR začetek meseca | v MIN_1 in MIN_6 preveri pravilno vrstico v prvem stolpcu. |

## Taski

| Task | Kdaj | .bat | Log |
|---|---|---|---|
| [bs-update-database-daily](task-bs-update-database-daily.md) | dnevno 11:00 | `batch-scripts/bs_update_database.bat` | `logs/bs_update_database.Rout` |
| [umar-add_data](task-umar-add_data.md) | dnevno 10:20, petek še 12:00, 13:00, 14:00 | `batch-scripts/umar-add_new_data.bat` | `logs/umar-data_update.log` |
| [desez-update-database-daily](task-desez-update-database-daily.md) | dnevno 14:00 | `batch-scripts/desez_update_database.bat` | `logs/desez_update_database.Rout` |
| [zrsz-update-database](task-zrsz-update-database.md) | mesečno 4. in 5. ob 09:00 | `batch-scripts/zrsz_update_database.bat` | `logs/zrsz_update_database.Rout` |
| [surs-update-database](task-surs-update-database.md) | dnevno 10:32 | `batch-scripts/surs_update_database.bat` | `logs/surs_update_database.Rout` |
| [ecb-update-database](task-ecb-update-database.md) | dnevno 10:00 | `batch-scripts/ecb_update_database.bat` | `logs/ecb_update_database.Rout` |
| [eurostat-update-database](task-eurostat-update-database.md) | dnevno 11:00 in 23:00 | `batch-scripts/eurostat_update_database.bat` | `logs/eurostat_update_database.Rout` |
| [donosnosti-update-database](task-donosnosti-update-database.md) | dnevno 12:00 | `batch-scripts/donosnosti_update_database.bat` | `logs/donosnosti_update_database.Rout` |
| [mf_update_database](task-mf_update_database.md) | mesečno, prvi in zadnji delovni dan 10:15 | `batch-scripts/mf_update_database.bat` | `logs/mf_update.Rout` |
