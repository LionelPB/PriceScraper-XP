# PriceScraper-XP

Build PriceScraper for Windows XP. 
This works with Windows only and requires you to have installed specific Visual Studio Build Tools versions. 
You can also download precompiled releases in the releases page. 

## OS requirements
- Windows 10 version 1803 or newer
- Visual Studio Build Tools 2017
- The `v141_xp` component installed
- [Python 3.8.20 by R-YaTian](https://github.com/R-YaTian/CPython3.8.20WinXP/releases/download/v3.8.20_final/python-3.8.20-full.exe) ([Download](https://github.com/R-YaTian/CPython3.8.20WinXP/releases/download/v3.8.20_final/python-3.8.20-full.exe))

## Installing dependencies
First you'll need Visual Studio Build Tools 2017:
- Ensure you select the desktop development with C/C++ workload
- In the `Components` tab, search for `v141_xp`. You'll see an option mentioning XP support. Check it to ensure it will be installed

Then you need an (unofficial) Python build. Officially, Python 3.4.4 was the latest to support XP, but PriceScraper requires libraries (e. g. playwright) which need Python 3.8.x at least. 
- **[Download Python 3.8.20 by R-YaTian](https://github.com/R-YaTian/CPython3.8.20WinXP/releases/download/v3.8.20_final/python-3.8.20-full.exe) and run the installer**. Remember to check `Add to PATH`. If you already have another Python version and the `python` command opens 3.8.20 instead of your version, you'll need to modify the PATH variable so your Python version comes **before** Python 3.8.20.
- **Ensure it works** by running `py -3.8`. You should see this: `Python 3.8.20+ (heads/master:6f5e47cacf9, Nov 28 2024, 17:42:33)` proving this is an unofficial build (the `+` in `3.8.20+` means that it was built based on a later commit than the 3.8.20 official one)

Once everything above is installed, you'll need to install **a patched Nuitka version** (nuitka-4.3.4-xp.tar.gz, modified on Dec 2, 2026 to restore stock Windows XP DLL compatibility and updated on Dec 18, 2026 to fix the ASYNC_AWAIT C++ linkage mismatch from Nuitka/Nuitka#4234 needed for Playwright; redistributed under AGPL-3.0) that was modified to add XP support. The official version needs entry points from DLLs that weren't there under XP. I patched Nuitka replacing those modern DLLs with DLLs available in stock XP and tested it with a small "Hello world" Tkinter program which worked under XP.
When compiling, Nuitka will complain it is outdated, but you must ignore it because updating it will remove the patch and break XP compatibility. 

`compile.bat` should install the patched Nuitka. 

## Build instructions
First, open the **`x86 Native Tools Command Prompt for VS 2017`**, and `cd` to the *`PriceScraper-XP`* folder. 

>[!Important]
> 
> Ensure you're opening the `x86 Native Tools Command Prompt for VS 2017` and not the `Developer command prompt for VS 2017`, as it will build a 64-bit EXE which won't be compatible with 32-bit XP. 

***Important**: Do not delete any file or interrupt downloads/installs. You can delete the `wheels` folder if you think there might be a corrupted file, as the install script doesn't download a file if it seems to be downloaded. If the download was interrupted, delete the corrupted file and rerun the build script to redownload the file.*

In the `x86 Native Tools Command Prompt for VS 2017` window, run the `compile.bat` file. It will download and install dependencies, and finally compile the final EXE.










To build this I've had to spend hours testing with trial and error. So star this repository and the PriceScraper repository if you can. 
