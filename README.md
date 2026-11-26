# My Vaccine App

Aplicación móvil desarrollada en **Flutter** implementando **Clean Architecture**, gestión de estado con **Riverpod**, rutas protegidas con **GoRouter**, modelos inmutables con **Freezed** y consumo de API REST mediante **Dio**.

## Arquitectura del Proyecto (Clean Architecture)

El código dentro de `lib/` está organizado de forma modular por características (`features`) y configuración transversal (`config`):

- **`lib/config/`**: Configuración global de la aplicación:
  - `constants/environment.dart`: Carga de variables de entorno (`.env`) con `flutter_dotenv`.
  - `router/`: Definición de rutas y redirección protegida según estado de autenticación (`GoRouter` + `GoRouterNotifier`).
  - `theme/`: Tema Material 3, tipografías `Montserrat Alternates` y paleta de colores institucional.
- **`lib/features/`**: Módulos funcionales (`auth`, `home`, `dependent`, `family-groups`, `vaccine-records`, `shared`) divididos en tres capas:
  1. **`domain/`**: Reglas de negocio puras, entidades (`User`, `UserInfo`, `RegisterUserRequest`, `Dependent`) y contratos abstractos (`AuthDataSource`, `AuthRepository`, `DependentDatasources`, `DependentRepository`).
  2. **`infrastructure/`**: Implementaciones concretas de datasources y repositorios con `Dio`, mappers, manejo de errores (`CustomError`) y servicios de infraestructura (`SharedPreferences`, `ImagePicker`, inputs con `Formz`).
  3. **`presentation/`**: Proveedores de estado con `Riverpod` (`AuthNotifier`, `LoginFormNotifier`, `RegistrationFormNotifier`, `UserImageNotifier`), pantallas y widgets reutilizables (`SideMenu`).

## Configuración y Ejecución

1. Clonar el repositorio e instalar dependencias:
   ```bash
   flutter pub get
   ```
2. Configurar el archivo `.env` en la raíz a partir de `.env.template` apuntando a la URL del backend (`my-vaccine-api`):
   ```env
   API_URL=http://<TU_IP_LOCAL>:<PUERTO>
   ```
3. Ejecutar la aplicación:
   ```bash
   flutter run
   ```
