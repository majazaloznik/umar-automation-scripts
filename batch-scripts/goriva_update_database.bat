@ECHO OFF
REM goriva.si fuel prices -> platform, daily 04:30. Runner: R/goriva/goriva_update_database.R
SET RSCRIPT="C:\Program Files\R\R-4.5.2\bin\x64\Rscript.exe"
SET REPO=\\192.168.38.7\public$\Avtomatizacija\umar-automation-scripts

%RSCRIPT% -e "source('%REPO:\=/%/R/goriva/goriva_update_database.R')" > %REPO%\logs\goriva_update_database.Rout 2>&1
SET RC=%ERRORLEVEL%

pushd %REPO%
git config --global http.proxy http://proxy.gov.si:80
git add logs\goriva_update_database.Rout
git commit -m "Umar data bot :robot: - goriva_update_database (rc=%RC%)" -- logs\goriva_update_database.Rout
git push
popd

EXIT /B %RC%
