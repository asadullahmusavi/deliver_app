@echo off
setlocal
cd /d "%~dp0.." || exit /b 1
if "%~1"=="" (
  echo Usage: tool\publish-masar.cmd https://YOUR-WORKER.workers.dev
  exit /b 1
)
call npx.cmd --yes wrangler@4 deploy --keep-vars || exit /b 1
node tool\check-cloud.mjs "%~1" --production || exit /b 1
node tool\check-cloud.mjs "%~1" --production --voice || exit /b 1
echo Both voice language checks passed. Open http://localhost:8080 when Flutter is ready.
call flutter run -d web-server --web-hostname=localhost --web-port=8080 "--dart-define=MASAR_AI_URL=%~1"
