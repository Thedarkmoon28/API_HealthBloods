import Foundation

// Las fechas quedan como String para respetar exactamente el contrato del servidor:
// yyyy-MM-dd para fechas, ISO-8601 UTC para marcas de tiempo.
struct UsuarioAPI: Codable, Identifiable, Sendable {
    let id: String
    let nombre: String
    let correo: String
    let rol: String
    let activo: Bool
    let fechaCreacion: String?
    let fechaActualizacion: String?
    var esAdministrador: Bool { rol == "ADMINISTRADOR" }
}

struct ProductoAPI: Codable, Identifiable, Sendable {
    let id: String
    let item: String
    let nombre: String
    let marca: String
    let codigoBarras: String?
    let diasTrasDescongelar: Int
    let articulosPorCaja: Int?
    let articulosPorNivel: Int?
    let activo: Bool
    let fechaActualizacion: String?
}

struct RevisionAPI: Codable, Identifiable, Sendable {
    let id: String
    let registroEtiquetadoID: String
    let usuarioID: String
    let usuarioNombre: String?
    let fechaRevision: String
    let resultado: String
    let observaciones: String?
}

struct RegistroAPI: Codable, Identifiable, Sendable {
    let id: String
    let usuarioID: String
    let usuarioNombre: String?
    let productoID: String
    let item: String
    let nombre: String
    let fechaRegistro: String
    let fechaDescongelacion: String
    let diasAplicados: Int
    let fechaCaducidad: String
    let tipoCaptura: String
    let cantidadIngresada: Int
    let articulosPorUnidadAplicados: Int
    let totalEtiquetas: Int64
    let revisiones: [RevisionAPI]?
    let diasRestantes: Int?
    let estadoCaducidad: String?
    let ultimaRevision: String?
    let cerrado: Bool?
}

struct CalculoAPI: Codable, Sendable {
    let productoID: String
    let item: String
    let nombre: String
    let fechaDescongelacion: String
    let diasAplicados: Int
    let fechaCaducidad: String
    let tipoCaptura: String
    let cantidadIngresada: Int
    let articulosPorUnidadAplicados: Int
    let totalEtiquetas: Int64
}

// Algunas propiedades son opcionales porque PUT /favoritos devuelve un resumen.
struct FavoritoAPI: Codable, Identifiable, Sendable {
    let id: String
    let usuarioID: String?
    let productoID: String
    let fechaAgregado: String
    let item: String?
    let nombre: String?
    let marca: String?
    let diasTrasDescongelar: Int?
    let activo: Bool?
}

struct LoginAPI: Codable, Sendable {
    let token: String
    let tokenType: String
    let expiresIn: Int
    let usuario: UsuarioAPI
}

struct CaducidadesAPI: Codable, Sendable {
    let fechaReferencia: String
    let registros: [RegistroAPI]
}

struct MensajeAPI: Codable, Sendable { let mensaje: String }
struct ErrorServidorAPI: Decodable, Sendable { let error: String }

struct LoginSolicitud: Encodable, Sendable {
    let correo: String
    let password: String
}
struct UsuarioSolicitud: Encodable, Sendable {
    let nombre: String
    let correo: String
    let rol: String
    let password: String?  // Obligatorio al crear; opcional al actualizar.
    let activo: Bool?     // Obligatorio al actualizar; al crear siempre queda activo.
}
struct ProductoSolicitud: Encodable, Sendable {
    let item: String
    let nombre: String
    let marca: String
    var codigoBarras: String? = nil
    let diasTrasDescongelar: Int
    let articulosPorCaja: Int
    let articulosPorNivel: Int
    let activo: Bool
}
struct CalculoSolicitud: Encodable, Sendable {
    let productoID: String
    let tipoCaptura: String
    let cantidad: Int
    let fechaDescongelacion: String
}
struct RegistroSolicitud: Encodable, Sendable {
    let id: String
    let productoID: String
    let tipoCaptura: String
    let cantidad: Int
    let fechaDescongelacion: String
}
struct RevisionSolicitud: Encodable, Sendable {
    let resultado: String
    let observaciones: String?
}
struct PasswordSolicitud: Encodable, Sendable {
    let passwordActual: String
    let password: String
}

enum FechaDispositivoAPI {
    static func texto(_ fecha: Date = Date()) -> String {
        let formato = DateFormatter()
        formato.locale = Locale(identifier: "en_US_POSIX")
        formato.calendar = Calendar(identifier: .gregorian)
        formato.timeZone = .current
        formato.dateFormat = "yyyy-MM-dd"
        return formato.string(from: fecha)
    }
}
