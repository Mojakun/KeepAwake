import ServiceManagement

public enum LoginItem {
    public enum Status { case enabled, requiresApproval, disabled }

    public static var status: Status {
        switch SMAppService.mainApp.status {
        case .enabled: return .enabled
        case .requiresApproval: return .requiresApproval
        default: return .disabled
        }
    }

    /// Unregisters while waiting for approval
    /// - Returns: true if registered but approval is required (opens System Settings)
    @discardableResult
    public static func toggle() throws -> Bool {
        let service = SMAppService.mainApp
        switch status {
        case .enabled, .requiresApproval:
            try service.unregister()
            return false
        case .disabled:
            try service.register()
            guard service.status == .requiresApproval else { return false }
            SMAppService.openSystemSettingsLoginItems()
            return true
        }
    }
}
