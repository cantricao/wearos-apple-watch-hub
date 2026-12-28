import Foundation
import CoreBluetooth
import PulseFlowCore

/// Battery-conscious CoreBluetooth Heart Rate service scanner (UUID 0x180D).
/// Automatically stops scanning after 20 seconds so the Bluetooth radio never
/// drains Apple Watch battery if the user forgets to stop scanning.
final class BluetoothSensorManager: NSObject, CBCentralManagerDelegate {
    private static let heartRateServiceUUID = CBUUID(string: "180D")
    private static let scanTimeoutSeconds: TimeInterval = 20

    private var centralManager: CBCentralManager?
    private var timeoutWorkItem: DispatchWorkItem?
    var onStateChange: ((BleSensorState) -> Void)?

    func toggleScan(currentlyScanning: Bool) {
        if currentlyScanning {
            stopScan()
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "BLE scan stopped"))
            return
        }

        if centralManager == nil {
            centralManager = CBCentralManager(delegate: self, queue: nil)
        }

        guard let central = centralManager else { return }
        if central.state == .poweredOn {
            central.scanForPeripherals(withServices: [Self.heartRateServiceUUID])
            scheduleTimeout()
            onStateChange?(BleSensorState(isScanning = true, statusMessage = "Scanning HR sensors (20s)…"))
        } else {
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "Bluetooth unavailable (Simulator)"))
        }
    }

    func stopScan() {
        timeoutWorkItem?.cancel()
        timeoutWorkItem = nil
        centralManager?.stopScan()
    }

    private func scheduleTimeout() {
        timeoutWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.centralManager?.stopScan()
            self.timeoutWorkItem = nil
            self.onStateChange?(
                BleSensorState(isScanning = false, statusMessage = "BLE scan timed out (20s)")
            )
        }
        timeoutWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.scanTimeoutSeconds, execute: workItem)
    }

    // MARK: - CBCentralManagerDelegate

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "Bluetooth ready"))
        case .poweredOff:
            stopScan()
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "Bluetooth is turned off"))
        case .unauthorized:
            stopScan()
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "Bluetooth permission needed"))
        default:
            stopScan()
            onStateChange?(BleSensorState(isScanning = false, statusMessage = "Bluetooth unavailable (Simulator)"))
        }
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        stopScan()
        let name = peripheral.name ?? "BLE Heart Sensor"
        onStateChange?(
            BleSensorState(
                isScanning = false,
                connectedDeviceName = name,
                statusMessage = "Found \(name)"
            )
        )
    }
}
