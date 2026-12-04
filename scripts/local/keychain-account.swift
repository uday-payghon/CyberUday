// Local development only. Caller captures stdout privately; never run to logs.
import Foundation
import Security

let args = CommandLine.arguments
guard args.count == 3, args[1].hasPrefix("CyberUday.R7C.local."),
      ["team.analyst@cyberuday.test", "team.lead@cyberuday.test", "cell.reviewer@cyberuday.test"].contains(args[2]) else { exit(2) }
let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: args[1], kSecAttrAccount as String: args[2]]
var lookup = query
lookup[kSecReturnData as String] = true
lookup[kSecMatchLimit as String] = kSecMatchLimitOne
var result: CFTypeRef?
let status = SecItemCopyMatching(lookup as CFDictionary, &result)
var data: Data
if status == errSecSuccess, let stored = result as? Data, stored.count >= 32 {
    data = stored
} else if status == errSecItemNotFound {
    var bytes = [UInt8](repeating: 0, count: 32)
    guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else { exit(3) }
    let password = Data(bytes).base64EncodedString().replacingOccurrences(of: "+", with: "-")
        .replacingOccurrences(of: "/", with: "_").replacingOccurrences(of: "=", with: "")
    data = Data(password.utf8)
    var add = query
    add[kSecValueData as String] = data
    add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
    guard SecItemAdd(add as CFDictionary, nil) == errSecSuccess else { exit(4) }
} else { exit(5) }
FileHandle.standardOutput.write(data)
