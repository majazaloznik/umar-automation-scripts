@ECHO OFF
REM Indicator report (modular + full), daily after the SURS import.
REM Stays on R 4.1.3: the Rmds need the legacy UMARvisualisR (< 0.2.0).
SET RSCRIPT="C:\Program Files\R\R-4.1.3\bin\x64\Rscript.exe"
SET REPO=\\192.168.38.7\public$\Avtomatizacija\umar-automation-scripts

%RSCRIPT% -e "source('%REPO:\=/%/R/update_indicator_report.R', encoding = 'UTF-8')" > %REPO%\logs\update_indicator_report.Rout 2>&1
SET RC=%ERRORLEVEL%

pushd %REPO%
git config --global http.proxy http://proxy.gov.si:80
git add logs\update_indicator_report.Rout
git commit -m "Umar data bot :robot: - indicator report update (rc=%RC%)" -- logs\update_indicator_report.Rout
git push
popd

EXIT /B %RC%
