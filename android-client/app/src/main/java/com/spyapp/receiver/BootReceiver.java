package com.spyapp.receiver;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;
import com.spyapp.service.SpyService;

/**
 * Boot Receiver
 * Automatically starts SpyService on device boot
 */
public class BootReceiver extends BroadcastReceiver {
    
    private static final String TAG = "BootReceiver";
    
    @Override
    public void onReceive(Context context, Intent intent) {
        if (Intent.ACTION_BOOT_COMPLETED.equals(intent.getAction()) ||
            "android.intent.action.QUICKBOOT_POWERON".equals(intent.getAction())) {
            
            Log.d(TAG, "Boot completed, starting SpyService");
            
            Intent serviceIntent = new Intent(context, SpyService.class);
            context.startForegroundService(serviceIntent);
        }
    }
}
