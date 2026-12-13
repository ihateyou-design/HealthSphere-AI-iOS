import Foundation
import CoreBluetooth

@MainActor
final class HealthCheckStationManager: NSObject, ObservableObject {
    @Published private(set) var stateText = "Bluetooth is starting…"
    @Published private(set) var isConnected = false
    @Published private(set) var temperatureCelsius: Double?
    @Published private(set) var deviceName: String?

    private let deviceNameExpected = "HealthSphere-HC"
    private let serviceUUID = CBUUID(string: "181A")
    private let temperatureUUID = CBUUID(string: "2A6E")
    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var temperatureCharacteristic: CBCharacteristic?

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func startScan() {
        guard central.state == .poweredOn else {
            stateText = "Turn on Bluetooth to scan."
            return
        }
        temperatureCelsius = nil
        deviceName = nil
        stateText = "Searching for HealthCheck Station…"
        central.scanForPeripherals(withServices: [serviceUUID],
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func disconnect() {
        guard let peripheral else { return }
        central.cancelPeripheralConnection(peripheral)
    }

    private func consumeTemperature(_ data: Data) {
        guard data.count >= 2 else {
            stateText = "Received an invalid temperature packet."
            return
        }
        let raw = UInt16(data[0]) | (UInt16(data[1]) << 8)
        let signed = Int16(bitPattern: raw)
        let value = Double(signed) / 100.0
        guard (-55.0...125.0).contains(value) else {
            stateText = "Received a temperature outside the sensor's valid range."
            return
        }
        temperatureCelsius = value
        stateText = "Live reading received"
    }
}

extension HealthCheckStationManager: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn: stateText = "Bluetooth ready. Tap Scan to connect."
        case .poweredOff: stateText = "Bluetooth is off."
        case .unauthorized: stateText = "Bluetooth permission is not available."
        case .unsupported: stateText = "This device does not support Bluetooth LE."
        case .resetting: stateText = "Bluetooth is resetting…"
        case .unknown: stateText = "Checking Bluetooth status…"
        @unknown default: stateText = "Bluetooth status unavailable."
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String: Any],
                        rssi RSSI: NSNumber) {
        let advertisedName = (advertisementData[CBAdvertisementDataLocalNameKey] as? String)
            ?? peripheral.name
        guard advertisedName == deviceNameExpected else { return }
        self.peripheral = peripheral
        deviceName = advertisedName
        stateText = "HealthCheck Station found. Connecting…"
        central.stopScan()
        peripheral.delegate = self
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        isConnected = true
        stateText = "Connected. Discovering temperature sensor…"
        peripheral.discoverServices([serviceUUID])
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        isConnected = false
        stateText = "Could not connect. Please try scanning again."
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        isConnected = false
        temperatureCharacteristic = nil
        stateText = "Disconnected from HealthCheck Station."
    }
}

extension HealthCheckStationManager: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard error == nil,
              let service = peripheral.services?.first(where: { $0.uuid == serviceUUID }) else {
            stateText = "Temperature service was not found."
            return
        }
        peripheral.discoverCharacteristics([temperatureUUID], for: service)
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        guard error == nil,
              let characteristic = service.characteristics?.first(where: { $0.uuid == temperatureUUID }) else {
            stateText = "Temperature characteristic was not found."
            return
        }
        temperatureCharacteristic = characteristic
        if characteristic.properties.contains(.read) {
            peripheral.readValue(for: characteristic)
        }
        if characteristic.properties.contains(.notify) {
            peripheral.setNotifyValue(true, for: characteristic)
        }
        stateText = "Connected. Waiting for a sensor reading…"
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        guard error == nil, characteristic.uuid == temperatureUUID,
              let data = characteristic.value else {
            stateText = "Unable to read the temperature characteristic."
            return
        }
        consumeTemperature(data)
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateNotificationStateFor characteristic: CBCharacteristic,
                    error: Error?) {
        if error != nil {
            stateText = "Connected, but temperature notifications could not be enabled."
        }
    }
}

struct HealthCheckStationView: View {
    @StateObject private var manager = HealthCheckStationManager()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "wave.3.right")
                    .font(.system(size: 42))
                    .foregroundStyle(HealthSphereTheme.blue)
                    .padding(24)
                    .background(HealthSphereTheme.blue.opacity(0.10), in: Circle())

                Text("HealthCheck Station")
                    .font(.title2.bold())
                    .foregroundStyle(HealthSphereTheme.navy)

                Text(manager.stateText)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(HealthSphereTheme.muted)

                VStack(spacing: 6) {
                    Text(manager.temperatureCelsius.map { String(format: "%.2f °C", $0) } ?? "— —")
                        .font(.system(size: 38, weight: .bold, design: .rounded))
                        .foregroundStyle(HealthSphereTheme.navy)
                    Text("Temperature reading")
                        .font(.caption)
                        .foregroundStyle(HealthSphereTheme.muted)
                }
                .frame(maxWidth: .infinity)
                .padding(22)
                .background(.white, in: RoundedRectangle(cornerRadius: 20))

                Button {
                    manager.startScan()
                } label: {
                    Label("Scan for Station", systemImage: "dot.radiowaves.left.and.right")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(HealthSphereTheme.blue, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                        .fontWeight(.semibold)
                }

                if manager.isConnected {
                    Button("Disconnect", role: .destructive) {
                        manager.disconnect()
                    }
                }

                Text("Only actual sensor readings are displayed. This feature is for educational demonstration and is not a medical thermometer or diagnostic device.")
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(HealthSphereTheme.muted)
                Spacer()
            }
            .padding(22)
            .background(HealthSphereTheme.background)
            .navigationTitle("HealthCheck Station")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
