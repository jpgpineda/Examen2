# Bankodemia — Segundo examen práctico de desarrollo iOS

## Objetivo

Este repositorio es una **prueba técnica en equipo**. *Bankodemia* es un cliente bancario hecho en UIKit (XIBs + patrón Coordinator + MVP) que usa **Firebase Auth** para autenticación, **Firestore** para el perfil del usuario, la **API de Bankodemia** para cuenta, beneficiarios y movimientos, y **Lottie** para el loader.

La app tiene **3 errores** en la pantalla de Beneficiarios y **4 implementaciones pendientes** en la pantalla de Cuenta de usuario. Su trabajo es corregir los errores y completar las implementaciones. Cada reactivo tiene un valor según el esfuerzo que requiere; en total suman **10 puntos**.

## Requisitos

- Xcode 26 o superior (el *deployment target* es iOS 26.5).
- Las dependencias (Firebase y Lottie) se resuelven solas con Swift Package Manager al abrir `Bankodemia.xcodeproj`.
- Firebase ya viene configurado en el repositorio: **no** creen un proyecto nuevo ni reemplacen el `GoogleService-Info.plist`.

## Flujo de trabajo con Git

**1. Clonar el repositorio y crear la rama del equipo**

```bash
git clone <url-del-repo>
cd Bankodemia2
git switch -c equipo-<nombre-del-equipo> main
git push -u origin equipo-<nombre-del-equipo>
```

La rama del equipo es la rama de integración. Nadie trabaja directo sobre ella.

**2. Cada integrante trabaja en su propia rama**

Partiendo **de la rama del equipo**, no de `main`:

```bash
git switch equipo-<nombre-del-equipo>
git pull
git switch -c equipo-<nombre-del-equipo>/<tu-nombre>
```

Al terminar, cada integrante abre un **Merge Request de su rama hacia la rama del equipo**.

**3. Reglas del flujo**

| Regla | Por qué |
|---|---|
| Un reactivo por integrante como mínimo | La calificación es individual además de grupal |
| El MR declara en su descripción qué reactivo resuelve | Para poder evaluarlo sin reconstruir el historial |
| Nadie aprueba ni mergea su propio MR: lo revisa otro integrante | El review cuenta como parte de la entrega |
| Al menos un commit por reactivo, con mensaje claro | Por ejemplo `fix: corrige el crash al entrar a Beneficiarios` |

**4. Entrega final**

El equipo abre un MR de `equipo-<nombre>` hacia `main` con una tabla de autoría en la descripción:

| Reactivo | Integrante | MR |
|---|---|---|
| B1 | | !12 |
| B2 | | !13 |

## Reglas de entrega

1. El proyecto **debe compilar y ejecutarse** en el simulador. Si no compila, no se evalúa ningún reactivo.
2. Respeten la arquitectura existente: `Coordinator` para la navegación, `Presenter` para la lógica de cada pantalla, y los repositorios (`AuthRepositoryProtocol`, `UserRepositoryProtocol`, `AccountRepositoryProtocol`, `BeneficiaryRepositoryProtocol`) para hablar con Firebase y con la API. **Ningún ViewController llama a Firebase ni a `APIClient` directamente.**
3. Los elementos de UI se agregan en el **`.xib`** de cada vista, no desde código, para poder conectar los outlets.
4. Corregir un error borrando o comentando código que sí se necesita **no** cuenta.

## Rúbrica

| # | Reactivo | Puntos |
|---|---|:---:|
| **Pantalla de Beneficiarios** | | **4** |
| B1 | Crash al entrar a la pantalla | 1.5 |
| B2 | La información de la API no se muestra en pantalla | 1.5 |
| B3 | Al seleccionar un beneficiario no se abre su detalle | 1 |
| **Pantalla de Cuenta de usuario** | | **6** |
| C1 | Layout para mostrar la información del usuario | 2 |
| C2 | Cargar la información al entrar, con loader | 1.5 |
| C3 | Flujo de cierre de sesión | 1 |
| C4 | Consumir la API de `account` | 1.5 |
| | **Total** | **10** |

---

## Pantalla de Beneficiarios

### B1. Crash al entrar a la pantalla — 1.5 puntos

**Síntoma:** la app truena al abrir el tab de Beneficiarios.

| Criterio | Puntos |
|---|:---:|
| Se identifica la causa y se corrige conservando la funcionalidad de la pantalla | 1 |
| La pantalla se mantiene estable al entrar y salir de ella varias veces | 0.5 |

### B2. La información de la API no se muestra — 1.5 puntos

**Síntoma:** la petición a `GET /beneficiaries` responde correctamente (se puede ver en el log de la consola), pero la tabla se queda vacía.

| Criterio | Puntos |
|---|:---:|
| La lista muestra los beneficiarios que devuelve la API, con alias, nombre y número de cuenta | 1 |
| Se manejan la lista vacía y el error de red sin dejar la pantalla en blanco ni el loader colgado | 0.5 |

### B3. No se abre el detalle del beneficiario — 1 punto

**Síntoma:** al tocar una celda de la lista no pasa nada.

| Criterio | Puntos |
|---|:---:|
| Al tocar una celda se abre la pantalla del beneficiario seleccionado, con sus datos ya cargados | 0.5 |
| La navegación se resuelve en `BeneficiariesCoordinator`: el Presenter sólo avisa por closure, el Coordinator hace el `push` | 0.5 |

---

## Pantalla de Cuenta de usuario

Esta pantalla **no existe todavía**: `AppDIContainer.makeProfileViewController(onLogout:)` devuelve un `UIViewController` vacío, por eso el tab de Perfil se ve en blanco. Hay que construirla completa.

> Los repositorios que necesitan ya están implementados y listos para inyectar: `UserRepositoryProtocol.fetch(userId:)` para el perfil, `AccountRepositoryProtocol.fetchAccount()` para la cuenta y `AuthRepositoryProtocol.signOut()` para cerrar sesión. El trabajo está en la vista, el presenter y el cableado en el contenedor de dependencias — no en la capa de red.

### C1. Layout para mostrar la información del usuario — 2 puntos

El diseño es **libre**. Usen `Model/UserProfile.swift` como guía de qué mostrar: `name`, `lastName`, `userName`, `email`, `phone`, `bornDate` y `genre`.

| Criterio | Puntos |
|---|:---:|
| XIB con Auto Layout correcto que muestra los siete campos del perfil, legible en iPhone SE y en iPhone Pro Max | 1 |
| La pantalla sigue MVP: protocolo de vista, Presenter con sus dependencias por inicializador y sin lógica de datos en el ViewController | 0.5 |
| Se expone en `ViewControllerFactory` / `AppDIContainer` y aparece en el tab de Perfil | 0.5 |

### C2. Cargar la información al entrar, con loader — 1.5 puntos

| Criterio | Puntos |
|---|:---:|
| Al entrar a la pantalla se consulta el perfil del usuario autenticado y se muestra en los campos | 0.5 |
| El loader se muestra durante la carga y desaparece al terminar, con éxito o con error | 0.5 |
| Se maneja el caso de un usuario sin perfil guardado (la consulta devuelve `nil`) y el caso de error, con un mensaje en pantalla | 0.5 |

### C3. Flujo de cierre de sesión — 1 punto

| Criterio | Puntos |
|---|:---:|
| Hay un botón de cerrar sesión que llama a `AuthRepositoryProtocol.signOut()` y presenta el error si falla | 0.5 |
| Al cerrar sesión la app regresa a la pantalla de Welcome, usando el closure `onLogout` que `ProfileCoordinator` ya recibe | 0.5 |

### C4. Consumir la API de `account` — 1.5 puntos

| Criterio | Puntos |
|---|:---:|
| Se consume `GET /account` y se muestran el número de cuenta y el saldo del usuario | 1 |
| El saldo se formatea con `Util/Money.swift` (la API responde centavos: `5000` es `$50.00`) y se maneja la respuesta `no_account` | 0.5 |

---

## Referencia de la API

**Base URL:** `https://us-central1-bankapp-e47b0.cloudfunctions.net/api`

**Autenticación:** todos los endpoints requieren el ID token de Firebase en el header `Authorization: Bearer <idToken>`. `FirebaseTokenProvider` ya se encarga de obtenerlo y renovarlo; `APIClient` reintenta una vez ante un `401` con token fresco.

**Todos los montos son enteros en centavos.** Las llaves del JSON van en `camelCase`.

| Método | Ruta | Cuerpo | Respuesta |
|---|---|---|---|
| `POST` | `/account` | — | `Account` · `409 account_exists` si ya tenía |
| `GET` | `/account` | — | `Account` · `404 no_account` si no existe |
| `PUT` | `/account` | `{ "amount": 5000 }` | `Account` con el saldo actualizado |
| `GET` | `/beneficiaries` | — | `[Beneficiary]` (puede venir vacío) |
| `POST` | `/beneficiaries` | `BeneficiaryInput` | `Beneficiary` |
| `GET` | `/beneficiaries/{id}` | — | `Beneficiary` · `404` |
| `PUT` | `/beneficiaries/{id}` | `BeneficiaryInput` (los 4 campos) | `Beneficiary` |
| `DELETE` | `/beneficiaries/{id}` | — | `{ "id": "...", "deleted": true }` |
| `POST` | `/transaction` | `TransactionRequest` | `Transaction` |
| `GET` | `/transaction` | — | `[Transaction]`, del más reciente al más antiguo |

**Modelos** (ver `Bankodemia/Model/`)

```jsonc
// Account
{ "id": "...", "ownerId": "...", "accountNumber": "1234567890", "balance": 5000, "createdAt": {...} }

// Beneficiary
{ "id": "...", "ownerId": "...", "name": "...", "lastName": "...",
  "accountNumber": "1234567890", "alias": "...", "createdAt": {...}, "updatedAt": {...} }

// BeneficiaryInput  (cuerpo de POST y PUT)
{ "name": "...", "lastName": "...", "accountNumber": "1234567890", "alias": "..." }

// TransactionRequest
{ "toBeneficiaryId": "...", "amount": 5000, "description": "opcional" }
```

**Contrato de error.** Cualquier `4xx`/`5xx` responde `{ "error": "<código>", "message": "<texto>" }`. Los códigos están mapeados en `Network/APIError.swift`:

`unauthorized` · `expired` · `invalid_body` · `invalid_amount` · `insufficient_funds` · `same_account` · `no_account` · `not_found` · `beneficiary_not_found` · `dest_account_not_found` · `account_exists` · `internal_error`

## Cómo probar

- **Creen su usuario desde la app**, con el flujo de registro completo hasta *Información personal*. Ese flujo es el que guarda el `UserProfile` en Firestore; si entran con un usuario que nunca lo completó, la consulta del perfil devuelve `nil` — es justo el caso que pide C2.
- **La cuenta se crea sola** la primera vez que entran a Home: se consulta `GET /account` y, si no existe, se crea con `POST /account`.
- **Para tener saldo**, usen *Depositar* en Home.
- **Para probar transferencias** necesitan el `accountNumber` de otro usuario; úsense entre integrantes del equipo.
- En compilaciones de DEBUG, `APIClient` imprime en consola el cURL equivalente de cada petición y la respuesta completa. Úsenlo para distinguir un problema de red de uno de presentación.

¡Éxito!
