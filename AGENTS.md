# Instrucciones para agentes de IA

Estas reglas aplican a todos los cambios de código en Kabal.

## Arquitectura actual

- `lib/main.dart` es el punto de composición: elige `SqliteTransactionRepository` e inyecta la abstracción `TransactionRepository` en la aplicación. Las pantallas no deben crear implementaciones concretas de repositorios.
- `lib/repositories/transaction_repository.dart` define el contrato de persistencia; las implementaciones concretas viven en `lib/repositories/`.
- `lib/screens/` contiene la coordinación de estado y las pantallas por función. Mantén las pantallas enfocadas en presentar datos y emitir acciones mediante callbacks; si la lógica de negocio crece, extráela a una unidad comprobable en lugar de acumularla en widgets.
- `lib/widgets/` contiene componentes visuales compartidos. Pasa sus datos y acciones explícitamente; evita que dependan de pantallas específicas.
- `lib/models/` contiene entidades y objetos de datos independientes de la UI. `lib/services/` se reserva para capacidades externas o de plataforma, como el almacenamiento de imágenes QR.
- El estado de la aplicación usa `setState` por ahora. No introduzcas un gestor de estado, cliente HTTP o capas vacías sin una necesidad funcional concreta.

## Reglas para cambios futuros

- Mantén la dirección de dependencias hacia abstracciones: la UI no debe acoplarse a SQLite ni implementar llamadas HTTP. Inyecta repositorios o servicios por constructor y selecciona sus implementaciones en el punto de composición.
- Para una fuente remota futura, implementa el contrato apropiado detrás de un repositorio/servicio y conserva la UI independiente del transporte. Añade contratos o casos de uso cuando exista comportamiento real que lo justifique.
- Separa una pantalla por responsabilidad y reutiliza widgets comunes cuando tengan más de un consumidor. No conviertas el coordinador en un contenedor de todas las pantallas, modelos y detalles de infraestructura.
- Procura que los archivos fuente permanezcan por debajo de 600 líneas; empieza a separar responsabilidades antes de acercarte al límite. Prioriza cohesión y límites claros sobre dividir código solo para alcanzar un número.
- Conserva la inyección de dependencias en pruebas. Añade pruebas enfocadas para el comportamiento nuevo o modificado y ejecuta `flutter test` y `flutter analyze` al finalizar.
- Respeta el tema, localización y patrones existentes; presenta los errores al usuario de forma explícita y no sustituyas fallos por resultados aparentemente exitosos.

