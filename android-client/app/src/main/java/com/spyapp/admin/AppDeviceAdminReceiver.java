package com.spyapp.admin;

import android.app.admin.DeviceAdminReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

/**
 * Device Admin Receiver
 * Prevents uninstallation and provides elevated privileges
 */
public class AppDeviceAdminReceiver extends DeviceAdminReceiver {
    
    private static final String TAG = "DeviceAdminReceiver";
    
    @Override
    public void onEnabled(Context context, Intent intent) {
        super.onEnabled(context, intent);
        Log.d(TAG, "Device admin enabled");
    }
    
    @Override
    public void onDisabled(Context context, Intent intent) {
        super.onDisabled(context, intent);
        Log.d(TAG, "Device admin disabled");
    }
    
    @Override
    public void onPasswordChanged(Context context, Intent intent) {
        Log.d(TAG, "Device password changed");
    }
}
