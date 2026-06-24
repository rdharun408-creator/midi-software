package com.psr.i500companion;

import android.os.Bundle;
import android.webkit.PermissionRequest;
import com.getcapacitor.BridgeActivity;
import com.getcapacitor.BridgeWebChromeClient;

public class MainActivity extends BridgeActivity {
    @Override
    public void onStart() {
        super.onStart();
        if (this.bridge != null && this.bridge.getWebView() != null) {
            this.bridge.getWebView().setWebChromeClient(new BridgeWebChromeClient(this.bridge) {
                @Override
                public void onPermissionRequest(final PermissionRequest request) {
                    boolean hasMidiSysex = false;
                    if (request.getResources() != null) {
                        for (String resource : request.getResources()) {
                            if (PermissionRequest.RESOURCE_MIDI_SYSEX.equals(resource)) {
                                hasMidiSysex = true;
                                break;
                            }
                        }
                    }
                    if (hasMidiSysex) {
                        request.grant(new String[]{PermissionRequest.RESOURCE_MIDI_SYSEX});
                    } else {
                        super.onPermissionRequest(request);
                    }
                }
            });
        }
    }
}
