import Foundation
import Capacitor
import CoreMIDI

@objc(NativeMidiPlugin)
public class NativeMidiPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "NativeMidiPlugin"
    public let jsName = "NativeMidi"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "initialize", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getDevices", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "sendMidi", returnType: CAPPluginReturnPromise)
    ]

    private var midiClient = MIDIClientRef()
    private var outputPort = MIDIPortRef()
    private var inputPort = MIDIPortRef()

    @objc func initialize(_ call: CAPPluginCall) {
        var status = MIDIClientCreateWithBlock("PSR Companion Midi Client" as CFString, &midiClient) { [weak self] notification in
            self?.notifyDeviceChanges()
        }
        
        if status == noErr {
            status = MIDIInputPortCreateWithBlock(midiClient, "Midi Input Port" as CFString, &inputPort) { [weak self] packetList, _ in
                self?.handleIncomingMidi(packetList)
            }
            status = MIDIOutputPortCreate(midiClient, "Midi Output Port" as CFString, &outputPort)
        }
        
        if status == noErr {
            call.resolve(["status": "initialized"])
        } else {
            call.reject("Failed to initialize CoreMIDI, status: \(status)")
        }
    }

    @objc func getDevices(_ call: CAPPluginCall) {
        var inputs: [[String: Any]] = []
        var outputs: [[String: Any]] = []
        
        let sourceCount = MIDIGetNumberOfSources()
        for i in 0..<sourceCount {
            let src = MIDIGetSource(i)
            var name: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(src, kMIDIPropertyName, &name)
            let deviceName = (name?.takeRetainedValue() as String?) ?? "MIDI Source \(i)"
            inputs.append([
                "id": "native-in-\(i)",
                "name": deviceName,
                "type": "input"
            ])
        }
        
        let destCount = MIDIGetNumberOfDestinations()
        for i in 0..<destCount {
            let dest = MIDIGetDestination(i)
            var name: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(dest, kMIDIPropertyName, &name)
            let deviceName = (name?.takeRetainedValue() as String?) ?? "MIDI Destination \(i)"
            outputs.append([
                "id": "native-out-\(i)",
                "name": deviceName,
                "type": "output"
            ])
        }
        
        call.resolve([
            "inputs": inputs,
            "outputs": outputs
        ])
    }

    @objc func sendMidi(_ call: CAPPluginCall) {
        guard let bytesArray = call.getArray("bytes", Int.self) else {
            call.reject("Bytes array is required")
            return
        }
        guard let destIdStr = call.getString("deviceId"),
              let index = Int(destIdStr.replacingOccurrences(of: "native-out-", with: "")) else {
            call.reject("Valid deviceId is required")
            return
        }
        
        let destCount = MIDIGetNumberOfDestinations()
        guard index >= 0 && index < destCount else {
            call.reject("Destination device not found")
            return
        }
        
        let dest = MIDIGetDestination(index)
        let bytes = bytesArray.map { UInt8($0) }
        
        var packetList = MIDIPacketList()
        let packet = MIDIPacketListInit(&packetList)
        let newPacket = MIDIPacketListAdd(&packetList, 1024, packet, 0, bytes.count, bytes)
        
        if newPacket != nil {
            let status = MIDISend(outputPort, dest, &packetList)
            if status == noErr {
                call.resolve()
            } else {
                call.reject("Failed to send MIDI: \(status)")
            }
        } else {
            call.reject("Failed to create MIDI packet")
        }
    }
    
    private func notifyDeviceChanges() {
        notifyListeners("devicesChanged", data: [:])
    }
    
    private func handleIncomingMidi(_ packetList: UnsafePointer<MIDIPacketList>) {
        let packets = packetList.pointee
        var packet = packets.packet
        for _ in 0..<packets.numPackets {
            let bytes = Mirror(reflecting: packet.data).children.prefix(Int(packet.length)).compactMap { $0.value as? UInt8 }
            notifyListeners("midiMessage", data: [
                "bytes": bytes,
                "timestamp": packet.timeStamp
            ])
            packet = MIDIPacketNext(&packet).pointee
        }
    }
}
