# Drape Project

## Recap
- Flutter app in `c:\projects\drape\mobile` with splash, loading, login, home tabs, and a Measurements screen (photo/manual, unit toggle).
- Logo asset created at `c:\projects\drape\mobile\assets\logo.png` and native splash configured in `c:\projects\drape\mobile\pubspec.yaml`.
- Android + iOS bundle IDs set to `app.drape.mobile`, display name "Drape".
- Backend in `c:\projects\drape\backend` (.NET 10 minimal API). Upload endpoint at `POST /api/uploads`, files saved to `backend/uploads`, served at `/uploads`.
- DrapeForm name saved in `c:\projects\drape\docs\vision.md`.
- Flutter path: `C:\tools\flutter\bin\flutter.bat` (PATH set but may need new terminal).
- .NET path: `C:\Program Files\dotnet\dotnet.exe` (PATH set but may need new terminal).
## How to run

### Backend
```
cd c:\projects\drape\backend
"C:\Program Files\dotnet\dotnet.exe" run
```

### Mobile (Android emulator)
```
cd c:\projects\drape\mobile
C:\tools\flutter\bin\flutter.bat run -d emulator-5554
```
