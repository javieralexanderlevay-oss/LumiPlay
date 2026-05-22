# Configurar Firebase en CineVerse (gratis)

Proyecto conectado: **LumiPlay** (`lumi-play`)  
URLs: https://lumi-play.web.app · https://lumi-play.firebaseapp.com

CineVerse usa el **plan Spark (gratuito)** de Firebase: Authentication, Firestore y Hosting.

Las credenciales ya están en `lib/firebase_options.dart` (`isConfigured = true`).

## 1. Consola Firebase (ya creado)

## 2. Activar servicios

### Authentication
- **Build → Authentication → Comenzar**
- Método: **Correo electrónico/contraseña** → Activar

### Firestore
- **Build → Firestore → Crear base de datos**
- Modo: **Producción** (luego pegas las reglas de abajo) o **Prueba** para desarrollo
- Región: la más cercana (ej. `southamerica-east1`)

### Hosting (opcional, para web)
- **Build → Hosting → Comenzar**

## 3. Registrar apps Flutter

En **Configuración del proyecto → Tus apps**:

| Plataforma | Notas |
|------------|--------|
| **Web** | Copia el `firebaseConfig` |
| **Android** | Package: `com.cineverse.app` (o el de tu `build.gradle`) |
| **Windows** | Si compilas desktop |

## 4. Firebase CLI + login (en tu PC)

```bash
npm install -g firebase-tools
firebase login
```

Usa la misma cuenta de Google de la consola LumiPlay.

## 5. Reglas Firestore (desarrollo)

En Firestore → **Reglas**, pega para pruebas con tu cuenta:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

Para producción, restringe por usuario (`users/{uid}`).

## 6. Colecciones que usa CineVerse

| Colección | Contenido |
|-----------|-----------|
| `movies` | Películas + URL de stream |
| `series` | Series |
| `episodes` | Episodios por serie |
| `tv_channels` | Canales TV en vivo |
| `users` | Perfil (vinculado a Auth UID) |
| `favorites` | Favoritos |
| `history` | Continuar viendo |
| `notifications` | Avisos |
| `watch_party_rooms` | Salas watch party |
| `app_meta/seeded_v1` | Flag de catálogo inicial |

Al primer arranque con Firebase activo, la app **siembra el catálogo demo** desde los datos locales.

## 7. Ejecutar la app

```bash
flutter pub get
flutter run -d chrome
```

Banner superior:
- **Gris** = modo demo (sin Firebase)
- **Violeta** = conectado a Firebase

## 8. Desplegar web en Hosting (gratis)

```bash
flutter build web
firebase init hosting
# public: build/web
firebase deploy --only hosting
```

## 9. Límites gratis (Spark)

- Firestore: 50K lecturas/día, 20K escrituras/día
- Auth: usuarios ilimitados en email/password
- Hosting: 10 GB almacenamiento, 360 MB/día transferencia

Suficiente para desarrollo y MVP.

## 10. Próximos pasos en producción

- Subir pósters a **Firebase Storage**
- URLs HLS reales en campo `streamUrl` de cada película
- Reglas Firestore por `request.auth.uid`
- Cloud Functions para watch party sync (opcional)
