import Foundation
import Security

enum TokenKeychain {
    private static let servicio = "PoshControl.API"
    private static let cuenta = "token-sesion"

    private static var consulta: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: servicio,
         kSecAttrAccount as String: cuenta]
    }

    static func cargar() -> String? {
        var query = consulta
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var resultado: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &resultado) == errSecSuccess,
              let datos = resultado as? Data else { return nil }
        return String(data: datos, encoding: .utf8)
    }

    static func guardar(_ token: String) throws {
        let datos = Data(token.utf8)
        var estado = SecItemUpdate(
            consulta as CFDictionary,
            [kSecValueData as String: datos] as CFDictionary
        )
        if estado == errSecItemNotFound {
            var nuevo = consulta
            nuevo[kSecValueData as String] = datos
            nuevo[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            estado = SecItemAdd(nuevo as CFDictionary, nil)
        }
        guard estado == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(estado))
        }
    }

    static func borrar() { SecItemDelete(consulta as CFDictionary) }
}
