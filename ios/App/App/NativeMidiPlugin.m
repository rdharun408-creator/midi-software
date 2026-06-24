#import <Capacitor/Capacitor.h>

CAP_PLUGIN(NativeMidiPlugin, "NativeMidi",
           CAP_PLUGIN_METHOD(initialize, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(getDevices, CAPPluginReturnPromise);
           CAP_PLUGIN_METHOD(sendMidi, CAPPluginReturnPromise);
)
