@ECHO OFF
REM Bloomberg 10Y yields -> platform, daily 12:00. Runner: R/donosnosti/donosnosti_update_database.R
SET RSCRIPT="C:\Program Files\R\R-4.5.2\bin\x64\Rscript.exe"
SET REPO=\\192.168.38.7\public$\Avtomatizacija\umar-automation-scripts

%RSCRIPT% -e "source('%REPO:\=/%/R/donosnosti/donosnosti_update_database.R', encoding = 'UTF-8')" > %REPO%\logs\donosnosti_update_database.Rout 2>&1
SET RC=%ERRORLEVEL%

pushd %REPO%
git config --global http.proxy http://proxy.gov.si:80
git add logs\donosnosti_update_database.Rout
git commit -m "Umar data bot :robot: - donosnosti_update_database (rc=%RC%)" -- logs\donosnosti_update_database.Rout
git push
popd

EXIT /B %RC%
