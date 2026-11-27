# Cliente API Monedas - Flutter (Evaluación 5 - IUPB)

Proyecto Flutter corregido y listo para abrir y ejecutar en VS Code.

## Pasos para ejecutar en VS Code

1. Haz clic derecho sobre `IUPB_PDM_Cliente_ApiMonedas-v2.zip` y elige **Extraer todo...** (en Windows creará la carpeta `IUPB_PDM_Cliente_ApiMonedas-v2` con `pubspec.yaml` directamente adentro, sin carpetas duplicadas).
2. En **VS Code**, ve a **File > Open Folder...** y abre esa carpeta (`IUPB_PDM_Cliente_ApiMonedas-v2`).
3. Abre la terminal en VS Code (`Ctrl + Ñ`) y ejecuta:
   ```bash
   flutter pub get
   ```
4. Verifica que tu API Spring Boot (`apiMonedas`) esté corriendo en `http://localhost:8080`.
5. Para ejecutar en **Chrome** (ya viene listo con soporte web):
   ```bash
   flutter run -d chrome
   ```
   *(O presiona `F5` en VS Code).*
6. Si deseas ejecutar también en **Emulador Android**, genera solo la carpeta Android una única vez (no sobrescribirá `lib/` ni `test/`):
   ```bash
   flutter create . --platforms=android --project-name cliente_api_monedas
   flutter run
   ```

## Pruebas unitarias / de widgets
```bash
flutter test
```
