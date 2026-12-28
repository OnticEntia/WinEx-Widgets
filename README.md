# WinEx Widgets

The widgets for WinEx, a desktop layer for Windows 11. Each
folder here is one module: a `module.txt` manifest, a shader and
optionally a picture. A module holds no program code.

WinEx fetches from this collection when you choose **Get modules** in its
Library, or run:

```powershell
winex --fetch
```

## Working on a module

Point WinEx at your checkout, so that fetching reads these folders as
they are:

```powershell
winex --set widgets_source "D:\path\to\this\folder"
winex --fetch
```

Or install one folder directly while you work on it:

```powershell
winex --install .\<id> --replace
```

How a module is written is in WinEx's `docs/MODULES.md`.

## Adding or changing one

1. Put the module's folder here. Its name is its id: lower-case letters,
   digits, `-` and `_`. Its manifest says `kind=widget`.
2. When you change a module that is already here, raise its `version`.
   WinEx only fetches a module again when its version has changed.
3. Write the index, which also checks every module:

   ```powershell
   winex --index .
   ```

`index.txt` lists each module's version, author and files, so that WinEx
can read the collection over HTTPS. Commit it with your change.
