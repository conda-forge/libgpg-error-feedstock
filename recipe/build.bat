@echo on

:: Run build.sh with MSYS2 bash and the MinGW-w64 (m2w64) toolchain.
set "PREFIX=%PREFIX:\=/%"
set "BUILD_PREFIX=%BUILD_PREFIX:\=/%"
set "SRC_DIR=%SRC_DIR:\=/%"
set "CONDA_PREFIX=%BUILD_PREFIX%"
set "MSYSTEM=UCRT64"
set "MSYS2_PATH_TYPE=inherit"
set "CHERE_INVOKING=1"

bash -l "%RECIPE_DIR:\=/%/build.sh"
if errorlevel 1 exit 1
