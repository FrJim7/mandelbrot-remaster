@echo off
REM Set important and useful folders.
set BIN_DIR=bin
set BUILD_DIR=build
set INCLUDE_DIR=include
set SRC_DIR=src
set CUDA_DIR=src\cuda

set DEPS_DIR=deps
set FREEIMAGE_DIR=%DEPS_DIR%\FreeImage

set FREEIMAGE_INCLUDE=%FREEIMAGE_DIR%\include
set FREEIMAGE_LIB=%FREEIMAGE_DIR%\lib

REM Set the flags used in the compilation.
set NVCC_COMPILE_FLAGS=-m64 -std=c++17 --extended-lambda -Xcompiler=/Zc:preprocessor -I %INCLUDE_DIR% -I %FREEIMAGE_INCLUDE%
set NVCC_LINK_FLAGS=%FREEIMAGE_LIB%\FreeImage.lib

REM Set the name of the executable.
set OUTPUT_NAME=mandel.exe

REM Configure Visual Studio build environment.
call "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64

echo .
echo ==============================
echo  Starting
echo ==============================
REM Ensure the folder structure remains.
if not exist %BUILD_DIR% mkdir %BUILD_DIR%
if not exist %BIN_DIR% mkdir %BIN_DIR%

REM End if a important folder does not exist.
if not exist %INCLUDE_DIR% (
    set ERROR_PATH=%INCLUDE_DIR%
    goto :errorDir
)
if not exist %CUDA_DIR% (
    set ERROR_PATH=%CUDA_DIR%
    goto :errorDir
)
if not exist %SRC_DIR% (
    set ERROR_PATH=%SRC_DIR%
    goto :errorDir
)

REM Delete previous project files.
if exist %BIN_DIR%\%OUTPUT_NAME% del /q %BIN_DIR%\%OUTPUT_NAME%
if exist %BUILD_DIR%\*.obj del /q %BUILD_DIR%\*.obj

REM Build project.
echo .
echo ==============================
echo  Compiling Files
echo ==============================

call :CompileSource "%SRC_DIR%\main.cpp" "%BUILD_DIR%\main.obj"
call :CompileSource "%SRC_DIR%\mandel.cpp" "%BUILD_DIR%\mandel.obj"
call :CompileSource "%SRC_DIR%\save_image.cpp" "%BUILD_DIR%\save_image.obj"
call :CompileSource "%CUDA_DIR%\mandel_cuda.cu" "%BUILD_DIR%\mandel_cuda.obj"
call :CompileSource "%CUDA_DIR%\save_image_cuda.cu" "%BUILD_DIR%\save_image_cuda.obj"

REM Link project.
echo .
echo ==============================
echo  Linking Files
echo ==============================

nvcc %NVCC_LINK_FLAGS% %BUILD_DIR%\main.obj %BUILD_DIR%\mandel.obj ^
%BUILD_DIR%\save_image.obj %BUILD_DIR%\mandel_cuda.obj ^
%BUILD_DIR%\save_image_cuda.obj -o %BIN_DIR%\%OUTPUT_NAME%
if errorlevel 1 goto :errorLink

REM Finish
echo .
echo ==============================
echo  Build completed successfully
echo  Output: %BIN_DIR%\%OUTPUT_NAME%
echo ==============================
pause
exit /b 0

:CompileSource
echo Compiling %1...
nvcc %NVCC_COMPILE_FLAGS% -c %1 -o %2
if errorlevel 1 (
    set FAILED_FILE=%1
    goto :errorCompile
)
exit /b 1

REM Folder Error
:errorDir
echo .
echo =====================================
echo  ERROR: Missing folder:
echo  %ERROR_PATH%
echo =====================================
pause
exit /b 1

REM Compile Error
:errorCompile
echo .
echo =====================================
echo  ERROR: Failed to compile:
echo  %FAILED_FILE%
echo =====================================
pause
exit /b 1

REM Linking Error
:errorLink
echo .
echo ============================================
echo  ERROR: The program was unable to be linked
echo ============================================
pause
exit /b 1