import Foundation

enum FalloAPI: LocalizedError {
    case sinSesion
    case respuestaInvalida
    case servidor(Int, String)

    var errorDescription: String? {
        switch self {
        case .sinSesion: return "Inicia sesión para continuar."
        case .respuestaInvalida: return "La respuesta del servidor no es válida."
        case .servidor(let codigo, let mensaje): return "\(mensaje) (HTTP \(codigo))"
        }
    }
}

// Copiar junto con ModelosAPI.swift y TokenKeychain.swift en el mismo target iOS.
actor PoshAPI {
    static let shared = PoshAPI()
    private let baseURL = URL(string: "https://api-healthbloods.onrender.com/api/posh")!
    private var token: String? = TokenKeychain.cargar()

    private func codificar<T: Encodable>(_ valor: T) throws -> Data {
        try JSONEncoder().encode(valor)
    }

    private func datos(
        _ ruta: String,
        metodo: String = "GET",
        query: [URLQueryItem] = [],
        cuerpo: Data? = nil,
        requiereSesion: Bool = true
    ) async throws -> Data {
        let url = baseURL.appendingPathComponent(ruta)
        guard var componentes = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            throw FalloAPI.respuestaInvalida
        }
        if !query.isEmpty { componentes.queryItems = query }
        guard let finalURL = componentes.url else { throw FalloAPI.respuestaInvalida }
        var solicitud = URLRequest(url: finalURL)
        solicitud.httpMethod = metodo
        solicitud.timeoutInterval = 90 // Render puede tardar al despertar.
        solicitud.setValue("application/json", forHTTPHeaderField: "Accept")
        if let cuerpo {
            solicitud.httpBody = cuerpo
            solicitud.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if requiereSesion {
            guard let token else { throw FalloAPI.sinSesion }
            solicitud.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (datos, respuesta) = try await URLSession.shared.data(for: solicitud)
        guard let http = respuesta as? HTTPURLResponse else { throw FalloAPI.respuestaInvalida }
        guard (200..<300).contains(http.statusCode) else {
            if http.statusCode == 401 && requiereSesion {
                token = nil
                TokenKeychain.borrar()
            }
            let detalle = try? JSONDecoder().decode(ErrorServidorAPI.self, from: datos)
            throw FalloAPI.servidor(http.statusCode, detalle?.error ?? "No se pudo completar la operación.")
        }
        return datos
    }

    private func decodificar<T: Decodable>(_ datos: Data, como tipo: T.Type) throws -> T {
        try JSONDecoder().decode(tipo, from: datos)
    }

    func iniciarSesion(correo: String, password: String) async throws -> UsuarioAPI {
        let cuerpo = try codificar(LoginSolicitud(correo: correo, password: password))
        let respuesta = try await datos("auth/login", metodo: "POST", cuerpo: cuerpo, requiereSesion: false)
        let sesion = try decodificar(respuesta, como: LoginAPI.self)
        try TokenKeychain.guardar(sesion.token)
        token = sesion.token
        return sesion.usuario
    }

    func perfil() async throws -> UsuarioAPI {
        let respuesta = try await datos("auth/me")
        return try decodificar(respuesta, como: UsuarioAPI.self)
    }

    func cerrarSesion() async throws {
        // Borra la sesión local incluso si falla la red; informa el error al llamador.
        defer { token = nil; TokenKeychain.borrar() }
        _ = try await datos("auth/logout", metodo: "POST")
    }

    func cambiarPassword(actual: String, nueva: String) async throws {
        let cuerpo = try codificar(PasswordSolicitud(passwordActual: actual, password: nueva))
        _ = try await datos("auth/password", metodo: "PUT", cuerpo: cuerpo)
        token = nil
        TokenKeychain.borrar()
    }

    func productos(busqueda: String = "", incluirInactivos: Bool = false) async throws -> [ProductoAPI] {
        let respuesta = try await datos("productos", query: [
            URLQueryItem(name: "q", value: busqueda),
            URLQueryItem(name: "incluirInactivos", value: String(incluirInactivos))
        ])
        return try decodificar(respuesta, como: [ProductoAPI].self)
    }

    func producto(id: String) async throws -> ProductoAPI {
        let respuesta = try await datos("productos/\(id)")
        return try decodificar(respuesta, como: ProductoAPI.self)
    }

    func productoPorCodigoBarras(_ codigoLeido: String) async throws -> ProductoAPI {
        let permitidos = CharacterSet(charactersIn:
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-")
        guard !codigoLeido.isEmpty, codigoLeido.count <= 64,
              codigoLeido.unicodeScalars.allSatisfy({ permitidos.contains($0) }) else {
            throw FalloAPI.servidor(400, "Código escaneado no válido")
        }
        let respuesta = try await datos("productos/codigo-barras/\(codigoLeido)")
        return try decodificar(respuesta, como: ProductoAPI.self)
    }

    func crearProducto(_ producto: ProductoSolicitud) async throws -> ProductoAPI {
        let cuerpo = try codificar(producto)
        let respuesta = try await datos("productos", metodo: "POST", cuerpo: cuerpo)
        return try decodificar(respuesta, como: ProductoAPI.self)
    }

    func actualizarProducto(id: String, datos producto: ProductoSolicitud) async throws -> ProductoAPI {
        let cuerpo = try codificar(producto)
        let respuesta = try await datos("productos/\(id)", metodo: "PUT", cuerpo: cuerpo)
        return try decodificar(respuesta, como: ProductoAPI.self)
    }

    func desactivarProducto(id: String) async throws {
        _ = try await datos("productos/\(id)", metodo: "DELETE")
    }

    func calcular(_ solicitud: CalculoSolicitud) async throws -> CalculoAPI {
        let cuerpo = try codificar(solicitud)
        let respuesta = try await datos("calculos", metodo: "POST", cuerpo: cuerpo)
        return try decodificar(respuesta, como: CalculoAPI.self)
    }

    func guardarRegistro(_ solicitud: RegistroSolicitud) async throws -> RegistroAPI {
        let cuerpo = try codificar(solicitud)
        let respuesta = try await datos("registros", metodo: "POST", cuerpo: cuerpo)
        return try decodificar(respuesta, como: RegistroAPI.self)
    }

    func registros(busqueda: String = "", desde: String? = nil, hasta: String? = nil) async throws -> [RegistroAPI] {
        var filtros = [URLQueryItem(name: "q", value: busqueda)]
        if let desde { filtros.append(URLQueryItem(name: "desde", value: desde)) }
        if let hasta { filtros.append(URLQueryItem(name: "hasta", value: hasta)) }
        let respuesta = try await datos("registros", query: filtros)
        return try decodificar(respuesta, como: [RegistroAPI].self)
    }

    func registro(id: String) async throws -> RegistroAPI {
        let respuesta = try await datos("registros/\(id)")
        return try decodificar(respuesta, como: RegistroAPI.self)
    }

    func favoritos() async throws -> [FavoritoAPI] {
        let respuesta = try await datos("favoritos")
        return try decodificar(respuesta, como: [FavoritoAPI].self)
    }

    func agregarFavorito(productoID: String) async throws -> FavoritoAPI {
        let respuesta = try await datos("favoritos/\(productoID)", metodo: "PUT")
        return try decodificar(respuesta, como: FavoritoAPI.self)
    }

    func quitarFavorito(productoID: String) async throws {
        // DELETE devuelve 204 sin JSON; no intentar decodificarlo.
        _ = try await datos("favoritos/\(productoID)", metodo: "DELETE")
    }

    func caducidades(estado: String = "ACTIVOS", fecha: String? = nil) async throws -> CaducidadesAPI {
        var filtros = [URLQueryItem(name: "estado", value: estado)]
        if let fecha { filtros.append(URLQueryItem(name: "fecha", value: fecha)) }
        let respuesta = try await datos("caducidades", query: filtros)
        return try decodificar(respuesta, como: CaducidadesAPI.self)
    }

    func registrarRevision(registroID: String, resultado: String, observaciones: String? = nil) async throws -> RevisionAPI {
        let cuerpo = try codificar(RevisionSolicitud(resultado: resultado, observaciones: observaciones))
        let respuesta = try await datos("registros/\(registroID)/revisiones", metodo: "POST", cuerpo: cuerpo)
        return try decodificar(respuesta, como: RevisionAPI.self)
    }

    func usuarios() async throws -> [UsuarioAPI] {
        let respuesta = try await datos("usuarios")
        return try decodificar(respuesta, como: [UsuarioAPI].self)
    }

    func crearUsuario(_ solicitud: UsuarioSolicitud) async throws -> UsuarioAPI {
        let cuerpo = try codificar(solicitud)
        let respuesta = try await datos("usuarios", metodo: "POST", cuerpo: cuerpo)
        return try decodificar(respuesta, como: UsuarioAPI.self)
    }

    func actualizarUsuario(id: String, datos solicitud: UsuarioSolicitud) async throws -> UsuarioAPI {
        let cuerpo = try codificar(solicitud)
        let respuesta = try await datos("usuarios/\(id)", metodo: "PUT", cuerpo: cuerpo)
        let usuario = try decodificar(respuesta, como: UsuarioAPI.self)
        // Si se editó el propio perfil, el servidor invalidó también esta sesión.
        return usuario
    }
}
