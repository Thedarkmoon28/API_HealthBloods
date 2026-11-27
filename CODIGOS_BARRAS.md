# Códigos de barras en Posh Control

Actualización: 27 de noviembre de 2026.

## Implementado

- Producto contiene codigoBarras, con constructores, getter y setter.
- Controlador consulta, valida y guarda el código; REST delega en el controlador.
- GET /productos devuelve codigoBarras junto con los datos existentes.
- GET /productos?q=POSH-852583 también busca en el código.
- GET /productos/codigo-barras/{codigo} devuelve el producto activo correspondiente.
- Al crear, codigoBarras es opcional: si se omite se genera POSH- seguido del ítem.
- Al actualizar por PUT, si se omite codigoBarras se conserva el valor anterior, incluso si cambia el ítem. Así las etiquetas impresas no cambian sin pedirlo.
- Si se envía codigoBarras debe ser texto no vacío de 1 a 64 caracteres: letras ASCII, números, punto, guion o guion bajo; empieza por letra o número. No se aceptan null, espacios, barras ni números JSON.
- Código único, con distinción entre mayúsculas y minúsculas. Conserva ceros iniciales.
- Mantiene las cinco tablas; solo agrega una columna y un índice a productos.
- ConeccionMysql no se modificó.

Son códigos internos Code 128, no UPC/EAN del fabricante. Los PNG y PDF están en assets/codigos-barras. Una imagen representa exactamente el texto POSH- seguido del ítem.

## 1. Actualizar la base existente ANTES de desplegar la API

En el editor SQL de TiDB o MySQL Workbench selecciona tu base real y ejecuta:

```text
database/05_actualizar_codigos_y_cantidades.sql
```

No se necesita crear otra base ni repetir el esquema completo. El script:

1. Agrega codigo_barras si falta.
2. Agrega su índice único si falta.
3. Actualiza las cantidades proporcionadas, registra los 14 códigos POSH y activa esos 14 productos.
4. Muestra la tabla actualizada y un conteo de códigos, cuyo resultado esperado es 14.

No elimina usuarios ni registros históricos. Los cálculos anteriores conservan los valores aplicados en ese momento. Repetir el script conserva la columna y el índice, pero vuelve a asignar las cantidades/códigos de esta entrega y vuelve a activar esos productos; no lo ejecutes posteriormente si quieres conservar modificaciones distintas.

Si ya tenías una columna o índice con el mismo nombre pero otra definición, hay que revisar SHOW CREATE TABLE productos. Si aparecen errores, detén la ejecución y revisa el mensaje; no continúes con un despliegue incompleto. Si ya hay códigos duplicados, el índice único rechazará esos datos.

Si el conteo es menor de 14 porque faltan productos, ejecuta después database/04_catalogo_base_existente.sql, que inserta los faltantes sin duplicar los existentes.

Para una instalación nueva: 01_schema.sql y 02_catalogo.sql (MySQL local), o 03_tidb_base_existente.sql y 04_catalogo_base_existente.sql sobre una base vacía ya seleccionada.

## 2. Compilar y desplegar

```powershell
cd 'C:\Users\mario\Documents\NetBeansProjects\API_HealthBloods'
& 'C:\Program Files\NetBeans-25\netbeans\java\maven\bin\mvn.cmd' clean verify
```

Se genera target/ROOT.war. Después sube los cambios al repositorio y despliega esa versión en Render. Conserva DB_URL, DB_USER, DB_PASSWORD y AUTH_SECRET existentes. El esquema debe estar actualizado antes, porque las nuevas consultas seleccionan codigo_barras.

Los cambios de esta entrega están en el proyecto local. No se modificó automáticamente TiDB ni se publicó la nueva versión de Render.

## 3. Nueva ruta para Bruno o cualquier cliente

Base:

```text
https://api-healthbloods.onrender.com/api/posh
```

Solicitud después de actualizar base y despliegue:

```http
GET /api/posh/productos/codigo-barras/POSH-852583
Authorization: Bearer TOKEN_RECIBIDO_AL_INICIAR_SESION
```

La respuesta tiene el mismo formato del detalle de producto:

```json
{
  "id": "UUID_DEL_PRODUCTO",
  "item": "852583",
  "nombre": "Mini muffins con chispas de chocolate",
  "marca": "Café Valley Bakery",
  "codigoBarras": "POSH-852583",
  "diasTrasDescongelar": 28,
  "articulosPorCaja": 8,
  "articulosPorNivel": 64,
  "activo": true,
  "fechaActualizacion": "FECHA_UTC_DEL_SERVIDOR"
}
```

Los UUID y fechas de este ejemplo son marcadores. No reemplaces el UUID de la respuesta por el ítem al llamar /calculos o /registros.

- 200: producto activo encontrado.
- 400: código con formato inválido.
- 401: falta sesión o token vencido.
- 404: no existe ese código en un producto activo.
- 409 al guardar un producto: código o ítem duplicado.

Empleado y administrador pueden buscar códigos. Solo el administrador puede crear o cambiar productos/códigos.

La colección Bruno incluye la petición 12, Buscar por código de barras. Utiliza el token del login.

## 4. Crear o cambiar un producto con código

POST /productos o PUT /productos/{id}, con token de administrador:

```json
{
  "item": "DEMO-001",
  "nombre": "Producto de demostración",
  "marca": "Demostración",
  "codigoBarras": "POSH-DEMO-001",
  "diasTrasDescongelar": 10,
  "articulosPorCaja": 6,
  "articulosPorNivel": 48,
  "activo": true
}
```

Las cantidades DEMO son ilustrativas. El campo codigoBarras se envía siempre como String, incluso si el valor solo tiene dígitos. Para los productos reales ya se cargan los valores de la tabla siguiente mediante el script.

## 5. Catálogo definitivo de códigos y cantidades

| Ítem | Código Code 128 | Artículos por caja | Artículos por nivel |
|---|---|---:|---:|
| 7070 | POSH-7070 | 25 | 200 |
| 7859 | POSH-7859 | 20 | 160 |
| 512447 | POSH-512447 | 4 | 40 |
| 672832 | POSH-672832 | 4 | 20 |
| 845499 | POSH-845499 | 8 | 80 |
| 852583 | POSH-852583 | 8 | 64 |
| 1583892 | POSH-1583892 | 8 | 64 |
| 1644309 | POSH-1644309 | 30 | 240 |
| 1748643 | POSH-1748643 | 6 | 36 |
| 1763550 | POSH-1763550 | 6 | 36 |
| 1767386 | POSH-1767386 | 6 | 48 |
| 1838774 | POSH-1838774 | 9 | 72 |
| 2069264 | POSH-2069264 | 10 | 80 |
| 2091056 | POSH-2091056 | 8 | 32 |

Un nivel ya contiene el total de artículos indicado. No multiplicarlo otra vez por artículos por caja.

## 6. Integración con la app (código para el desarrollador iOS)

La API no abre la cámara. La app configura un lector compatible con Code 128; obtiene el texto escaneado y llama a la nueva ruta con su token. Después usa producto.id en el flujo de cálculo/guardado existente.

En el modelo ProductoAPI agregar:

```swift
let codigoBarras: String?
```

En el actor PoshAPI del paquete de integración agregar:

```swift
func productoPorCodigoBarras(_ codigoLeido: String) async throws -> ProductoAPI {
    // El contrato acepta únicamente estos caracteres; evita incorporar barras a la URL.
    let permitidos = CharacterSet(charactersIn:
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-")
    guard !codigoLeido.isEmpty, codigoLeido.count <= 64,
          codigoLeido.unicodeScalars.allSatisfy({ permitidos.contains($0) }) else {
        throw FalloAPI.servidor(400, "Código escaneado no válido")
    }
    let respuesta = try await datos("productos/codigo-barras/\(codigoLeido)")
    return try decodificar(respuesta, como: ProductoAPI.self)
}
```

El servicio y los modelos actualizados están también en integracion/Swift del proyecto. No hace falta pegar el método dos veces si copias esos archivos actualizados.

Ejemplo dentro de una función async throws, después de iniciar sesión:

```swift
let producto = try await PoshAPI.shared.productoPorCodigoBarras("POSH-7070")
let captura = CalculoSolicitud(
    productoID: producto.id,
    tipoCaptura: "CAJAS",
    cantidad: 2,
    fechaDescongelacion: FechaDispositivoAPI.texto()
)
let resultado = try await PoshAPI.shared.calcular(captura)
// resultado.totalEtiquetas == 50
```

Para un evento de cámara real, sustituye POSH-7070 por el texto leído. Evita procesar el mismo código repetidamente mientras el lector lo sigue viendo. Esta entrega no crea una pantalla ni un lector de cámara de SwiftUI.

## 7. Comprobaciones realizadas

La migración se ejecutó en una base MySQL 8 temporal creada con el esquema anterior, y se repitió sin duplicar columna/índice. Quedaron 14 productos con sus códigos y cantidades completos.

Se comprobó la creación desde cero del esquema/catálogo actualizado. Pasaron 12 pruebas Java, incluida la integración HTTP: código automático, búsqueda autenticada, desconocido/inactivo, duplicados, conservación del código en PUT, edición del código y ceros iniciales, además del flujo anterior de etiquetas y caducidades.

TiDB real y Render no se modificaron ni se comprobaron con esta nueva versión. Los ejemplos Swift requieren compilación en Xcode; no se han compilado con el SDK iOS en este entorno Windows.
