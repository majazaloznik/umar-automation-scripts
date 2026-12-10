@ECHO OFF
REM Eurostat metabase monitor, daily 11:03 and 23:03. Runner: R/eurostat/eurostat_update_metabase.R
SET RSCRIPT="C:\Program Files\R\R-4.5.2\bin\x64\Rscript.exe"
SET REPO=\\192.168.38.7\public$\Avtomatizacija\umar-automation-scripts

%RSCRIPT% -e "source('%REPO:\=/%/R/eurostat/eurostat_update_metabase.R')" > %REPO%\logs\eurostat_update_metabase.Rout 2>&1
SET RC=%ERRORLEVEL%

pushd %REPO%
git config --global http.proxy http://proxy.gov.si:80
git add logs\eurostat_update_metabase.Rout
git commit -m "Umar data bot :robot: - eurostat_update_metabase (rc=%RC%)" -- logs\eurostat_update_metabase.Rout
git push
popd

EXIT /B %RC%
