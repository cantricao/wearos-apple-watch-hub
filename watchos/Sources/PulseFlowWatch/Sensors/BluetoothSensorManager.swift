import Foundation
import CoreBluetooth
import PulseFlowCore

/// Active CoreBluetooth Heart Rate service scanner (UUID 0x180D) ported from Apple's
/// background BLE sample without deprecated ClockKit reloads.
final class BluetoothSensorManager: NSObject, CBCentralManagerDelegate {
    private static let heartRateServiceUUID = CBUUID(string: "180D")
    private var centralManager: CBCentralManager?
    var onStateChange: ((BleSensorState) -> Void)?

    func toggleScan(currentlyScanning: Bool) {
        if currentlyScanning {
            centralManager?.stopScan()
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "BLE scan stopped"))
            return
        }

        if centralManager == nil {
            centralManager = CBCentralManager(delegate: self, queue: nil)
        }

        guard let central = centralManager else { return }
        if central.state == .poweredOn {
            central.scanForPeripherals(withServices: [Self.heartRateServiceUUID])
            onStateChange?(BleSensorState(isScanning: true, statusMessage: "Scanning HR sensors…"))
        } else {
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "Bluetooth unavailable (Simulator)"))
        }
    }

    func stopScan() {
        centralManager?.stopScan()
    }

    // MARK: - CBCentralManagerDelegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "Bluetooth ready"))
        case .poweredOff:
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "Bluetooth is turned off"))
        case .unauthorized:
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "Bluetooth permission needed"))
        default:
            onStateChange?(BleSensorState(isScanning: false, statusMessage: "Bluetooth unavailable (Simulator)"))
        }
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        central.stopScan()
        let name = peripheral.name ?? "BLE Heart Sensor"
        onStateChange?(
            BleSensorState(
                isScanning: false,
                connectedDeviceName: name,
                statusMessage: "Found \(name)"
            )
        )
    }
}
