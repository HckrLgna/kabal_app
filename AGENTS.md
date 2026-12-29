# Instrucciones para agentes de IA

Estas reglas aplican a todos los cambios de código en Kabal.

## Arquitectura actual

- `lib/main.dart` es el punto de composición: elige las implementaciones SQLite e inyecta `TransactionRepository`, `PlanningRepository` y `CategoryQrRepository`. Las pantallas no deben crear implementaciones concretas de repositorios.
- `lib/repositories/` define los contratos de persistencia y sus implementaciones. Mantén las pantallas dependientes de abstracciones, no de SQLite.
- `lib/screens/` contiene la coordinación de estado y las pantallas por función. Mantén las pantallas enfocadas en presentar datos y emitir acciones mediante callbacks; si la lógica de negocio crece, extráela a una unidad comprobable en lugar de acumularla en widgets.
- `lib/widgets/` contiene componentes visuales compartidos. Pasa sus datos y acciones explícitamente; evita que dependan de pantallas específicas.
- `lib/models/` contiene entidades y objetos de datos independientes de la UI. `lib/services/` contiene lógica de dominio comprobable y capacidades externas o de plataforma, como el cálculo de sobres o el almacenamiento de imágenes QR.
- Los cambios de persistencia deben incluir la migración de esquema correspondiente en `lib/data/transaction_database.dart`; conserva las asignaciones porcentuales como instantáneas en el ingreso que las originó.
- Los QRs pertenecen a categorías y se persisten mediante `CategoryQrRepository`; no agregues imágenes o vigencias QR a `TransactionEntry`.
- La moneda actual es BOB (`Bs`); no agregues conversión ni tipo de cambio sin un requisito funcional explícito.
- El estado de la aplicación usa `setState` por ahora. No introduzcas un gestor de estado, cliente HTTP o capas vacías sin una necesidad funcional concreta.

## Reglas para cambios futuros

- Mantén la dirección de dependencias hacia abstracciones: la UI no debe acoplarse a SQLite ni implementar llamadas HTTP. Inyecta repositorios o servicios por constructor y selecciona sus implementaciones en el punto de composición.
- Para una fuente remota futura, implementa el contrato apropiado detrás de un repositorio/servicio y conserva la UI independiente del transporte. Añade contratos o casos de uso cuando exista comportamiento real que lo justifique.
- Separa una pantalla por responsabilidad y reutiliza widgets comunes cuando tengan más de un consumidor. No conviertas el coordinador en un contenedor de todas las pantallas, modelos y detalles de infraestructura.
- Procura que los archivos fuente permanezcan por debajo de 600 líneas; empieza a separar responsabilidades antes de acercarte al límite. Prioriza cohesión y límites claros sobre dividir código solo para alcanzar un número.
- Conserva la inyección de dependencias en pruebas. Añade pruebas enfocadas para el comportamiento nuevo o modificado y ejecuta `flutter test` y `flutter analyze` al finalizar.
- Respeta el tema, localización y patrones existentes; presenta los errores al usuario de forma explícita y no sustituyas fallos por resultados aparentemente exitosos.

