# Desplegar CineVerse en LumiPlay (Firebase)

Proyecto Firebase: **lumi-play**  
URLs tras el deploy:
- https://lumi-play.web.app
- https://lumi-play.firebaseapp.com

## Antes del primer deploy (una sola vez en Firebase Console)

1. **Authentication** → Sign-in method → activar **Correo/Contraseña**
2. **Firestore** → Crear base de datos → modo prueba o producción
3. **Firestore → Reglas** → publicar `firestore.rules` del repo (o pegar reglas de FIREBASE_SETUP.md)
4. En tu PC: instalar [Firebase CLI](https://firebase.google.com/docs/cli) y Node.js

```bash
npm install -g firebase-tools
firebase login
```

Inicia sesión con la misma cuenta de Google que usa la consola de LumiPlay.

## Desplegar la app web

```bash
cd c:\Users\pc\Desktop\CineVerse
flutter pub get
flutter build web --release
firebase deploy --only hosting,firestore:rules
```

La primera vez puede preguntar el proyecto: elige **lumi-play**.

## Probar en línea

1. Abre https://lumi-play.web.app
2. Regístrate en la app (crea cuenta con tu email)
3. El banner debe decir **Conectado a Firebase**
4. El catálogo demo se sube solo a Firestore la primera vez

## GitHub (opcional)

```bash
git init
git add .
git commit -m "CineVerse 2.0 con Firebase LumiPlay"
git remote add origin https://github.com/TU_USUARIO/TU_REPO.git
git push -u origin main
```

## Render (alternativa a Firebase Hosting)

Si prefieres Render en lugar de Firebase Hosting:

1. Conecta el repo de GitHub en [render.com](https://render.com)
2. Tipo: **Static Site**
3. Build: `flutter build web --release`
4. Publish directory: `build/web`
5. Render necesita Flutter en el build — usa Docker o build local y sube `build/web`

**Recomendación:** usa Firebase Hosting (ya lo tienes gratis en Spark).

## Script rápido Windows

```bat
desplegar_lumiplay.bat
```
