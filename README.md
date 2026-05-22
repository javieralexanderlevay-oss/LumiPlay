# CineVerse 2.0

Plataforma premium de streaming: **películas**, **series**, **TV en vivo**, watch party, recomendaciones IA y panel admin.

Diseño cinematográfico oscuro · Preparada para **Firebase** (Auth + Firestore + Hosting, plan gratuito).

## Inicio rápido

```bash
flutter pub get
flutter run -d chrome
```

O doble clic en `ejecutar_cineverse.bat` → opción 1 (Chrome).

## Firebase

1. Crea proyecto en [Firebase Console](https://console.firebase.google.com)
2. Sigue **[FIREBASE_SETUP.md](FIREBASE_SETUP.md)**
3. `flutterfire configure` → `isConfigured = true` en `lib/firebase_options.dart`

Sin Firebase la app funciona en **modo demo** con catálogo local.

## Navegación

| Tab | Ruta | Función |
|-----|------|---------|
| Inicio | `/` | Hero, continuar viendo, TV, top 10 |
| Explorar | `/browse` | Géneros, películas, series |
| En vivo | `/live-tv` | Canales + chat |
| Mi lista | `/favorites` | Favoritos |
| Perfil | `/profile` | Cuenta y ajustes |

## Credenciales demo (modo local)

| Rol | Email | Contraseña |
|-----|-------|------------|
| Premium | premium@cineverse.com | 123456 |
| Admin | admin@cineverse.com | 123456 |

Con Firebase: registra tu propio usuario en la app.

## Pruebas

```bash
flutter test
```

## Estructura

```
lib/
├── core/firebase/     # Auth, Firestore, bootstrap
├── core/database/     # Mock + híbrido Firestore
├── features/          # Módulos por pantalla
└── shared/widgets/    # UI reutilizable
```

## Repositorio GitHub

https://github.com/javieralexanderlevay-oss/LumiPlay

```bash
subir_github.cmd
```

## Despliegue web

```bash
desplegar_todo.cmd
```
