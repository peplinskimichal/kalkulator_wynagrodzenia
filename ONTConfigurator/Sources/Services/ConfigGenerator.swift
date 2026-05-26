import Foundation

// MARK: - Configuration Generator

/// Generates ONT device configuration commands based on input parameters.
struct ConfigGenerator {

    /// Input parameters for generating a configuration.
    struct Input {
        let mode: ConfigMode
        let macAddress: String
        let route: Route
        let ontId: String
        let vlans: VlanConfig
    }

    /// Validation errors that can occur before generating config.
    enum ValidationError: LocalizedError {
        case emptyMac
        case invalidMac(String)
        case emptyOntId
        case invalidOntId(String)
        case routeNotFound(String)

        var errorDescription: String? {
            switch self {
            case .emptyMac:
                return "Podaj adres MAC urządzenia."
            case .invalidMac(let mac):
                return "Nieprawidłowy adres MAC: \(mac). Oczekiwany format: AA:BB:CC:DD:EE:FF"
            case .emptyOntId:
                return "Podaj numer ONT ID."
            case .invalidOntId(let id):
                return "ONT ID musi być liczbą całkowitą (podano: \(id))."
            case .routeNotFound(let route):
                return "Trasa \"\(route)\" nie istnieje w bazie danych."
            }
        }
    }

    /// Validates input and returns a normalized Input or throws a ValidationError.
    static func validate(
        mac: String,
        ontId: String,
        route: Route,
        mode: ConfigMode
    ) throws -> Input {
        // MAC validation
        let trimmedMac = mac.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedMac.isEmpty else {
            throw ValidationError.emptyMac
        }
        guard let normalizedMac = MacAddressValidator.normalize(trimmedMac) else {
            throw ValidationError.invalidMac(trimmedMac)
        }

        // ONT ID validation
        let trimmedOntId = ontId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedOntId.isEmpty else {
            throw ValidationError.emptyOntId
        }
        guard Int(trimmedOntId) != nil else {
            throw ValidationError.invalidOntId(trimmedOntId)
        }

        // Route validation
        guard let vlans = VlanDatabase.shared.config(for: route) else {
            throw ValidationError.routeNotFound(route.key)
        }

        return Input(
            mode: mode,
            macAddress: normalizedMac,
            route: route,
            ontId: trimmedOntId,
            vlans: vlans
        )
    }

    /// Generates the full ONT configuration string.
    static func generate(from input: Input) -> String {
        switch input.mode {
        case .tagged:
            return generateTagged(input: input)
        case .untagged:
            return generateUntagged(input: input)
        }
    }

    // MARK: - Private

    private static func generateTagged(input: Input) -> String {
        let r = input.route.numericId
        let id = input.ontId
        let ru = input.route.underscoreId
        let mac = input.macAddress
        let v = input.vlans

        return """
        destroy onu \(r).\(id) force
        CREATE ONU=gci_onu\(id)_\(ru) ONUID=\(id) INTERFACE=\(r) MACADDRESS=\(mac) TYPE=TK3713
        disable interface \(r).\(id) force

        ADD VLAN=\(v.net) INTERFACE=ETH:[\(r).\(id)] FRAME=tagged
        ADD VLAN=\(v.tel) INTERFACE=ETH:[\(r).\(id)] FRAME=tagged
        ADD VLAN=\(v.etv) INTERFACE=ETH:[\(r).\(id)] FRAME=tagged

        ADD CLASSIFIER=mc_traffic_0 INTERFACE=ETH:\(r).\(id) PRECEDENCE=51
        ADD CLASSIFIER=mc_traffic_01 INTERFACE=ETH:\(r).\(id) PRECEDENCE=52
        ADD CLASSIFIER=mc_traffic_1 INTERFACE=ETH:\(r).\(id) PRECEDENCE=136

        ADD QOSPOLICY=data_limit        INTERFACE=ONU:[\(r).\(id)] BIDIRECTIONAL VLAN=\(v.net)
        ADD QOSPOLICY=voip_uni_limit    INTERFACE=ONU:[\(r).\(id)] BIDIRECTIONAL VLAN=\(v.tel)
        ADD QOSPOLICY=evio_limit        INTERFACE=ONU:[\(r).\(id)] BIDIRECTIONAL VLAN=\(v.etv)

        SET INTERFACE=ONU:[\(r).\(id)] ONU AUTONEGOTIATION=On SPEED=Autonegotiate DUPLEX=Autonegotiate FLOWCONTROL=Off
        SET INTERFACE=ETH:[\(r).\(id)]/ONU:[\(r).\(id)] COUNTER ON

        delete vlan 1 interface \(r).\(id)
        enable interface \(r).\(id)
        show interface \(r).\(id)
        """
    }

    private static func generateUntagged(input: Input) -> String {
        let r = input.route.numericId
        let id = input.ontId
        let ru = input.route.underscoreId
        let mac = input.macAddress
        let v = input.vlans

        return """
        destroy onu \(r).\(id) force
        CREATE ONU=gci_onu\(id)_\(ru) ONUID=\(id) INTERFACE=\(r) MACADDRESS=\(mac) TYPE=TK3713
        disable interface \(r).\(id) force

        ADD VLAN=\(v.net) INTERFACE=ETH:[\(r).\(id)] FRAME=untagged

        ADD CLASSIFIER=mc_traffic_0 INTERFACE=ETH:\(r).\(id) PRECEDENCE=51
        ADD CLASSIFIER=mc_traffic_01 INTERFACE=ETH:\(r).\(id) PRECEDENCE=52
        ADD CLASSIFIER=mc_traffic_1 INTERFACE=ETH:\(r).\(id) PRECEDENCE=136

        ADD QOSPOLICY=data_limit INTERFACE=ONU:[\(r).\(id)] BIDIRECTIONAL VLAN=\(v.net)

        SET INTERFACE=ONU:[\(r).\(id)] ONU AUTONEGOTIATION=On SPEED=Autonegotiate DUPLEX=Autonegotiate FLOWCONTROL=Off
        SET INTERFACE=ETH:[\(r).\(id)]/ONU:[\(r).\(id)] COUNTER ON

        delete vlan 1 interface \(r).\(id)
        enable interface \(r).\(id)
        show interface \(r).\(id)
        """
    }
}
